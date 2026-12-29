#!/usr/bin/env python3
"""Interactive SQL*Plus recording walkthrough for the four WIA2001 statements."""
import os
from pathlib import Path
import re
import secrets
import subprocess
import sys
import tempfile
import time

here = Path(__file__).resolve().parent
project = here.parent
workspace = project.parent.parent
podman = workspace / "work/podman-install/bin/podman"
env = os.environ.copy()
for key, folder in [("CONFIG", "config"), ("DATA", "data"), ("CACHE", "cache")]:
    env["XDG_" + key + "_HOME"] = str(workspace / "work/podman-rebuild" / folder)
socket = Path(tempfile.gettempdir()) / "podman/bh-rebuild-api.sock"
guest = [str(podman), "--url", "unix://" + str(socket)]
container = "best-holiday-oracle"
execute = guest + ["exec", "-i", container]
plus = execute + ["sqlplus", "-s", "-L"]
suffix = secrets.token_hex(5).upper()
owner = "BH26_DEMO_" + suffix
password = "G" + secrets.token_hex(16) + "a1"
remote = "/tmp/bh-video-" + suffix + ".sql"

def call(args, sql="", check=True):
    p = subprocess.run(args, input=sql, text=True, capture_output=True, env=env, timeout=120)
    if check and p.returncode:
        raise RuntimeError((p.stdout + p.stderr).replace(password, "[hidden]")[-500:])
    return p

def ready():
    if call(guest + ["info", "--format", "{{.Host.Os}}"], check=False).returncode:
        print("Starting the Oracle VM ...", flush=True)
        call([str(podman), "machine", "start", "bh-rebuild"])
    if call(guest + ["inspect", "-f", "{{.State.Running}}", container]).stdout.strip() != "true":
        call(guest + ["start", container])
    for _ in range(45):
        if not call(guest + ["exec", container, "healthcheck.sh"], check=False).returncode:
            return
        time.sleep(2)
    raise RuntimeError("Oracle did not become ready.")

def admin(sql):
    return call(plus + ["/ as sysdba"], "whenever sqlerror exit failure rollback\n"
                "alter session set container=FREEPDB1;\n" + sql + "\nexit\n")

def script():
    ddl = next(project.glob("member-4*/01_Scripts/01_*.sql")).read_text()
    seed = next(project.glob("member-1*/01_Scripts/03_*.sql")).read_text()
    before, rest = ddl.split("-- M4-C10 |", 1)
    _, after = rest.split("-- M4-C11 |", 1)
    demo = (here / "Demo.sql").read_text()
    statements = re.findall(r"^(?:CREATE TABLE|UPDATE|SELECT) [\s\S]*?;(?=\s*$)", demo, re.M)
    assert len(statements) == 4 and statements[0].startswith("CREATE TABLE booking ")
    titles = ["Create the BOOKING table", "Update departure 1004",
              "Confirmed payments per package", "Departures above the average price"]
    hints = ["Primary key: booking_id. Foreign keys link the customer and departure.",
             "Only departure 1004 changes. The WHERE clause limits the update.",
             "The joins follow packages, departures, bookings and payments.",
             "The inner query calculates the average. The outer query filters prices."]
    checks = [
        "prompt BOOKING now exists. Its status defaults to PENDING.",
        "select departure_id, package_price from departure where departure_id=1004;",
        "prompt China leads with MYR 5,688 from four confirmed payments.",
        "prompt The new average is MYR 4,004.67. Japan and South Korea are above it."
    ]
    out = [
        "whenever sqlerror exit failure rollback", "whenever oserror exit failure rollback",
        "set define off", "set echo off", "set verify off", "set feedback off",
        "set sqlblanklines on", "set pagesize 80", "set linesize 125", "set trimout on",
        "set tab off", "set heading on", "set autocommit off",
        "alter session set nls_date_format='YYYY-MM-DD';",
        "alter session set nls_numeric_characters='.,';",
        "column package_name format a32", "column departure_date format a12",
        "column package_price format 999,990.00", "column gross_receipts format 999,990.00",
        "column confirmed_payments format 9990", "column departure_id format 9990",
        "column package_id format 9990",
        "begin if user <> '" + owner + "' or sys_context('USERENV','CON_NAME') <> 'FREEPDB1' then raise_application_error(-20001,'Unexpected account'); end if; end;", "/",
        before, "clear screen", "prompt BEST HOLIDAY SDN BHD   |   WIA2001   |   GROUP 4",
        "prompt Oracle AI Database 26ai Free   |   SQL*Plus   |   FREEPDB1",
        "prompt", "prompt Four live statements in a disposable demonstration schema.",
        "prompt Press Return to show a statement, then Return again to execute it.",
        "pause Press Return to start the demonstration."
    ]
    for n, sql in enumerate(statements):
        if n == 1:
            out += ["set feedback off", after, seed, "set feedback off"]
        out += ["clear screen", "prompt BEST HOLIDAY   |   SQL*Plus   |   " + str(n+1) + "/4   " + titles[n],
                "prompt", "prompt " + hints[n], "prompt"]
        if n == 1:
            out += ["prompt Before the update", "select departure_id, package_price from departure where departure_id=1004;", "prompt"]
        out += ["prompt " + line for line in sql.splitlines()]
        out += ["prompt", "pause Press Return to execute statement " + str(n+1) + ".",
                "set feedback on", sql, "set feedback off", "prompt"]
        if n == 1:
            out += ["prompt After the update"]
        out += [checks[n], "prompt", "pause Press Return for the next statement." if n < 3 else
                "pause End of demonstration. Press Return to close the demo and clean up."]
    return "\n".join(out + ["rollback;", "exit success rollback", ""])

def main():
    print("Preparing SQL*Plus and the isolated Best Holiday demo ...", flush=True)
    ready()
    body = script()
    admin(f'create user {owner} identified by "{password}" quota 100M on users;\n'
          f'grant create session, create table, create sequence to {owner};')
    try:
        call(execute + ["sh", "-c", "umask 077; set -C; cat > " + remote], body)
        p = subprocess.Popen(plus + ["/nolog"], stdin=subprocess.PIPE, env=env, text=True)
        try:
            p.stdin.write('whenever sqlerror exit failure rollback\nset echo off\n'
                          f'connect {owner}/"{password}"@//localhost:1521/FREEPDB1\n@{remote}\n')
            p.stdin.flush()
            for _ in range(9):
                if p.poll() is not None: break
                if not sys.stdin.readline(): break
                p.stdin.write("\n")
                p.stdin.flush()
            p.stdin.close()
            if p.wait(timeout=45) != 0:
                raise RuntimeError("SQL*Plus stopped before the demo finished.")
        finally:
            if p.poll() is None:
                p.terminate()
                p.wait(timeout=5)
    finally:
        call(execute + ["rm", "-f", remote], check=False)
        admin(f"drop user {owner} cascade;")
    print("Demo schema removed. You can run the same file again for another take.")

if __name__ == "__main__":
    try:
        main()
    except (KeyboardInterrupt, BrokenPipeError):
        print("Demo stopped.")
    except Exception as exc:
        print("Demo error:", str(exc).replace(password, "[hidden]"))
        sys.exit(1)
