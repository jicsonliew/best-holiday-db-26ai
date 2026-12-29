"""Regenerate SQL Workshop scripts from the six coursework handoffs."""
from pathlib import Path
import re
folder = Path(__file__).resolve().parent
root = folder.parent

def source(number):
    path = next(root.glob(f'member-*/01_Scripts/{number:02}_*.sql'))
    text = path.read_text()
    text = re.sub(r'^(?:WHENEVER|SET) .*\n', '', text, flags=re.M)
    return re.sub(r'^--.*\n', '', text, flags=re.M).strip()

def script(name, text):
    (folder / name).write_text(text.strip()+'\n')

ddl = source(1)
seed = source(3)
for value in re.findall(r"'[^']*&[^']*'",seed):
    seed = seed.replace(value, value.replace('&', "' || CHR(38) || '"))
tables = re.findall(r'CREATE TABLE (\w+)',ddl)
assert len(tables)==20 and seed.count('INSERT INTO ')==113
guards = ', '.join("'"+name.upper()+"'" for name in tables)
# Keep the empty-schema check and DDL together so a failed check stops the build.
statements = re.findall(r'CREATE TABLE .*?;',ddl,re.S)
script('01_create.sql',"""DECLARE
    existing_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO existing_count FROM user_tables
    WHERE table_name IN ("""+guards+""");
    IF existing_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20001,'Best Holiday tables already exist. Use a clean schema.');
    END IF;
"""+'\n'.join("    EXECUTE IMMEDIATE q'~"+s[:-1]+"~';" for s in statements)+"""
END;
/""")
inserts,adjust = seed.split('COMMIT;')
inserts = inserts.split("SELECT 'department' AS table_name")[0]
script('03_seed.sql',"""DECLARE
    existing_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO existing_count FROM department;
    IF existing_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20002,'Use a fresh empty Best Holiday schema.');
    END IF;
"""+inserts+"""
    COMMIT;
EXCEPTION WHEN OTHERS THEN
    ROLLBACK;
    RAISE;
END;
/""")
script('03b_identity.sql',adjust)
script('04_changes.sql',source(4))
script('05_joins.sql',source(5))
script('06_search.sql',source(6))
script('verify.sql',"""SELECT table_name, COUNT(*) AS columns_per_table
FROM user_tab_columns
WHERE table_name IN ("""+guards+""")
GROUP BY table_name ORDER BY table_name;

SELECT constraint_type, COUNT(*) AS total
FROM user_constraints
WHERE table_name IN ("""+guards+""")
AND constraint_type IN ('P','R','U') AND status='ENABLED' AND validated='VALIDATED'
GROUP BY constraint_type ORDER BY constraint_type;

SELECT SUM(n) AS total_rows FROM (
"""+'\nUNION ALL\n'.join(f'SELECT COUNT(*) n FROM {t}' for t in tables)+"""
);
SELECT booking_id, customer_id, departure_id, booking_status FROM booking ORDER BY booking_id;
""")
