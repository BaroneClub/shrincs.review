import { mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { DatabaseSync } from "node:sqlite";
import { expect, it } from "vitest";
import { getCredentials } from "../host/src/aws.ts";
import { invalidateRestoredAuth } from "../host/src/hostctl.ts";

it("expires restored sessions, including pending sign-ins, and preserves prior revocations and application state", () => {
  const dir = mkdtempSync(join(tmpdir(), "offline-restore-"));
  const path = join(dir, "snapshot.sqlite");
  try {
    const original = new DatabaseSync(path);
    original.exec(`PRAGMA journal_mode=WAL;
      CREATE TABLE sessions(id INTEGER PRIMARY KEY, revoked_at TEXT);
      INSERT INTO sessions VALUES (1,NULL),(2,'earlier');
      CREATE TABLE device_flows(id INTEGER); INSERT INTO device_flows VALUES (1);
      CREATE TABLE meta(key TEXT PRIMARY KEY,value TEXT);
      INSERT INTO meta VALUES('oauth-state:pending','state'),('schema_version','50');`);
    original.close();
    invalidateRestoredAuth(path);
    invalidateRestoredAuth(path);
    const restored = new DatabaseSync(path, { readOnly: true });
    try {
      expect(restored.prepare("SELECT COUNT(*) AS n FROM sessions WHERE revoked_at IS NULL").get()?.n).toBe(0);
      expect(restored.prepare("SELECT revoked_at FROM sessions WHERE id=2").get()?.revoked_at).toBe("earlier");
      expect(restored.prepare("SELECT COUNT(*) AS n FROM device_flows").get()?.n).toBe(0);
      expect(restored.prepare("SELECT key,value FROM meta").all()).toEqual([{ key: "schema_version", value: "50" }]);
    } finally { restored.close(); }
  } finally { rmSync(dir, { recursive: true, force: true }); }
});

it("reads the current workload session on each lookup and fails closed on expiry", async () => {
  const dir = mkdtempSync(join(tmpdir(), "workload-session-"));
  const path = join(dir, "session.json");
  try {
    const read = () => getCredentials(async () => { throw new Error("unexpected metadata lookup"); }, { SHRINCS_CREDENTIAL_FILE: path });
    const publish = (id: string, expires: number) => writeFileSync(path, JSON.stringify({ AccessKeyId: id, SecretAccessKey: "local",
      SessionToken: "temporary", Expiration: new Date(expires).toISOString() }));
    for (const id of ["first", "renewed"]) {
      publish(id, Date.now() + 3600_000);
      expect((await read()).accessKeyId).toBe(id);
    }
    publish("expired", 0);
    await expect(read()).rejects.toThrow("expired workload credentials");
  } finally { rmSync(dir, { recursive: true, force: true }); }
});
