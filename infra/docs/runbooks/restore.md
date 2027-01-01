# Runbook: restore (03 §2.3 A "If compromised", §2.3 G, REQ-614, REQ-1309)

**API host rebuild** (after a compromise, a lost host, or a deliberate replacement):
1. After a compromise, publish a short public incident note (C5).
2. **Before replacing after a suspected host compromise**, isolate the mutable Litestream WAL prefix so the new host's
   automatic first-boot restore cannot load attacker-modified WAL generations (the maintenance role holds
   `s3:PutObject`/`DeleteObject` on `backups/web-wal/*`): move or clear `s3://<backups>/backups/web-wal/` from the
   admin box (or boot with `SHRINCS_SKIP_RESTORE=1`), then replace the instance:
   `tofu apply -var-file=<env>.tfvars -replace=module.web_host.aws_instance.api`. The host is private and has no public
   IP. CloudFront reaches it through the VPC origin, which points at the new instance after the apply.
3. **Automatic restore (non-compromise loss/replacement).** On the new host, `host/install.sh` finds no database at
   `DB_PATH` and runs `litestream restore -if-db-not-exists -if-replica-exists` from `s3://<backups>/backups/web-wal/`
   before the API starts. If the restore fails, the install stops: the API never starts on an empty database while a
   replica exists. Check in the SSM session with `journalctl -u cloud-final | grep -i restore`.
4. **If the WAL replica may have been tampered with** (host compromise), restore from a Governance-locked snapshot
   taken **before** the compromise window. Stop the API, both timers, their active services and Litestream.
   Keep the old database and all its sidecars together in offline storage. Verify the destination has no
   database, WAL, SHM or journal. Retrieve the locked snapshot with the recovery operator's AWS profile.
   On the host run the following as `shrincs-maint` with an empty private staging directory on the database
   filesystem. Replace `$snapshot` with the uploaded archive path and `$db` with the configured DB_PATH.
   ```sh
   set -eu
   stage=$(mktemp -d "$(dirname "$db")/restore.XXXXXXXX")
   trap 'rm -rf -- "$stage"' EXIT
   zstd -d "$snapshot" -o "$stage/recovered.sqlite"
   test "$(sqlite3 "$stage/recovered.sqlite" 'PRAGMA integrity_check;')" = ok
   /opt/shrincs/current/bin/bun /opt/shrincs/current/app/hostctl.js invalidate-restored-auth "$stage/recovered.sqlite"
   chmod 0660 "$stage/recovered.sqlite"
   ln -T "$stage/recovered.sqlite" "$db"
   ```
   Restart replication, the API and both timers after successful publication.
5. If the database is lost entirely, rebuild it from the repo plus the audit-log export under `data/api/*`
   (REQ-614). Live auth tokens can't be recovered, so users sign in again.
6. After a compromise, rotate **every** secret the API host role can read (`OwnSecrets` in `modules/web-host/main.tf`):
   the sign-in App client secret (`api-host/github-client-secret`), `api-host/address-hash-key`,
   `api-host/bot-request-key`, and **all three** internal HMAC keys (`internal-hmac`, `internal-hmac-llm`, and
   `internal-hmac-mirror`, which also require warm Lambdas to pick up the rotated values). See `key-rotation.md`.
   No TLS keys live on the host: viewer TLS ends at CloudFront with ACM.
7. Exit test (phase 1): show that a replacement restores the data. Create a lease on staging, replace the host,
   and check that the lease is still there. Confirm pre-restore access and refresh credentials require a new sign-in.

**EBS restore.** DLM keeps 7 daily snapshots tagged `shrincs:backup=daily`. Mount a restored volume offline with API and replication stopped. Run the same integrity check and auth invalidation from step 4 against the recovered database before enabling either service.

**Git and Discussions.** GitHub is the record. The nightly mirror and GraphQL sync (`broker-backup`) are disabled
for now (ADR 0009). After the public flip, `git clone --mirror` needs no token.

**CloudTrail** is kept for 90 days under COMPLIANCE lock and can't be erased from inside the account. Use the account trail as the verified evidence source. ADR 0012 leaves the organization trail outside the project’s control. Record its owner and a successful retrieval before relying on an independent copy.

## Single-host identity migration

Schedule a maintenance window for the first cutover. Build and stage the new API release and the previous
infra revision. Verify the new Squid configuration allows the regional STS hostname from the API subnet.
The existing proxy and API host consume cloud-init configuration at boot. Reconcile the running proxy before
changing the instance profile. Confirm a recent immutable snapshot, its restore drill, and healthy WAL uploads.

1. Quiesce API traffic, both timers, their active services and replication. Retain an offline copy of SQLite
   with its sidecars. Apply the reviewed IAM/profile changes and boot a replacement with the new release and
   generated api.env. The ordinary loss-recovery path restores WAL and expires recovered credentials.
   To migrate the current database in place, update api.env from the new module settings while all writers are
   stopped, checkpoint with SQLite as the old database owner, and require a successful checkpoint and integrity
   check. Move the old database and replication directory out of the old layout, preserving them for rollback.
   Create the new OS identities and root-owned directories as specified in install.sh, copy the clean database
   to DB_PATH with group `shrincs-db` and mode 0660, and run the installer. Litestream starts a fresh generation.
   An in-place move of the quiesced current database preserves current sessions. Any recovery from a snapshot
   must run the auth invalidation step first.
2. Confirm the API runs as `shrincs`. Litestream, snapshot and export run as `shrincs-maint`. Inspect the
   owner, group, mode and expiry of each role file in /run/shrincs-roles without printing credentials. Verify
   renewal across an hour, an API sign-in, a completed snapshot and export, a current WAL upload, and a log
   shipper heartbeat. Both identities require writable SQLite access. Root remains trusted on this host.
3. A rollback across the identity split requires the previous infra configuration, database layout, and
   release together. Quiesce writers first and retain all post-cutover writes. Use ordinary release rollback
   only between versions supporting the split.

## Validate backup audit coverage

From the operator account in the trail home region, substitute the actual production output for the bucket.
Run these read-only checks after applying either state, including a custom backup bucket name.

```sh
set -eu
bucket=$(tofu -chdir=infra/envs/prod output -raw backups_bucket)
trail=shrincs-review-management
aws cloudtrail get-trail-status --name "$trail" | jq -e '.IsLogging == true'
aws cloudtrail get-event-selectors --trail-name "$trail" |
  jq -e --arg prefix "arn:aws:s3:::$bucket/" '
    .AdvancedEventSelectors as $s |
    any($s[]; .Name == "Management events" and any(.FieldSelectors[]; .Field == "eventCategory" and .Equals == ["Management"])) and
    any($s[]; .Name == "Backups bucket S3 data events" and any(.FieldSelectors[]; .Field == "resources.ARN" and .StartsWith == [$prefix]))'
```
If the names differ, set the bootstrap `backups_bucket_arn` override to the actual backup bucket ARN.
During the staging restore drill, confirm the corresponding S3 data event arrives in the trail bucket.
