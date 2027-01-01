#!/usr/bin/python3
"""Refresh the three fixed API-host workload roles. Run only from the root-owned systemd unit."""
import grp
import json
import os
import subprocess
import tempfile
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

DIRECTORY = Path("/run/shrincs-roles")
IMDS = "http://169.254.169.254/latest/"
WORKLOADS = (("api", "shrincs", "API_ROLE_ARN"),
             ("maintenance", "shrincs-maint", "MAINTENANCE_ROLE_ARN"),
             ("logs", "shrincs-logs", "LOGS_ROLE_ARN"))


def metadata(opener, path, token=None):
    headers = {"X-aws-ec2-metadata-token": token} if token else {"X-aws-ec2-metadata-token-ttl-seconds": "60"}
    request = urllib.request.Request(IMDS + path, method="GET" if token else "PUT", headers=headers)
    with opener.open(request, timeout=5) as response:
        return response.read().decode().strip()


def assume(region, arn, workload, machine, instance):
    body = urllib.parse.urlencode({"Action": "AssumeRole", "Version": "2011-06-15",
                                   "RoleArn": arn, "RoleSessionName": f"{workload}-{instance}",
                                   "DurationSeconds": "3600"})
    # curl's stdin config keeps the machine credential out of argv and the journal.
    config = f'user = "{machine["AccessKeyId"]}:{machine["SecretAccessKey"]}"\nheader = "x-amz-security-token: {machine["Token"]}"\n'
    reply = subprocess.run(["/usr/bin/curl", "--disable", "--fail", "--silent", "--show-error",
                            "--max-time", "25", "--config", "-", "--aws-sigv4", f"aws:amz:{region}:sts",
                            "--data", body, f"https://sts.{region}.amazonaws.com/"],
                           input=config.encode(), stdout=subprocess.PIPE, check=True)
    credentials = ET.fromstring(reply.stdout).find(".//{*}Credentials")
    result = {"Version": 1}
    for field in ("AccessKeyId", "SecretAccessKey", "SessionToken", "Expiration"):
        value = credentials.findtext("{*}" + field) if credentials is not None else None
        if not value:
            raise ValueError("incomplete STS response")
        result[field] = value
    return result


def publish(path, group, document):
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as output:
        try:
            output.write(json.dumps(document).encode())
            output.flush()
            os.fchown(output.fileno(), 0, grp.getgrnam(group).gr_gid)
            os.fchmod(output.fileno(), 0o440)
            os.replace(output.name, path)
        finally:
            Path(output.name).unlink(missing_ok=True)


def main():
    direct = urllib.request.build_opener(urllib.request.ProxyHandler({}))
    token = metadata(direct, "api/token")
    instance = metadata(direct, "meta-data/instance-id", token)
    path = "meta-data/iam/security-credentials/"
    machine = json.loads(metadata(direct, path + metadata(direct, path, token), token))
    for workload, group, variable in WORKLOADS:
        creds = assume(os.environ["AWS_REGION"], os.environ[variable], workload, machine, instance)
        if workload == "logs":
            creds["InstanceId"] = instance
        publish(DIRECTORY / (workload + ".json"), group, creds)


if __name__ == "__main__":
    main()
