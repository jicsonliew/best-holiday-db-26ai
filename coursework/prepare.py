"""Prepare the report appendix and demo from the checked group scripts."""
from pathlib import Path
import csv
import re
import json
import io
root=Path(__file__).resolve().parents[1]
here=Path(__file__).resolve().parent
members={n:next(root.glob(f'member-{n}-*')) for n in range(1,5)}
def handoff(n):
    return next(root.glob(f'member-*/01_Scripts/{n:02d}_*.sql')).read_text()
runner=(root/'run_group.sql').read_text()
appendix=re.sub(r'^@@(.*)$', lambda m:(root/m[1]).read_text().rstrip(), runner, flags=re.M)
(here/'Appendix-B.sql').write_text(appendix)
parts=[
    ('M4-C10',re.search(r'CREATE TABLE booking \(.*?\n\);',handoff(1),re.S)[0]),
    ('U-02',re.search(r'^UPDATE departure .*?;',handoff(4),re.M)[0]),
    ('M3-A02',re.search(r'^-- M3-A02 .*?;\n',handoff(5),re.M|re.S)[0].strip()),
    ('M2-N05',re.search(r'^-- M2-N05 .*?;\n',handoff(6),re.M|re.S)[0].strip())
]
demo='-- Select one statement at a time. See the demonstration guide before running.\n'
for key,sql in parts:
    demo+='\n-- '+key+'\n'+sql+'\n'
(here/'Demo.sql').write_text(demo)
results=(root/'tests/coursework/oracle-results.txt').read_text()
def result(key):
    return results.split('['+key+']\n')[1].split('\n[')[0].strip()
def records(key):
    return list(csv.reader(io.StringIO(result(key).split('rows selected.')[0])))
bookings={int(b):int(d) for b,c,d in re.findall(r'INSERT INTO booking \(.*?VALUES\s*\((\d+), (\d+), (\d+),',handoff(3),re.S)}
departures={int(d):int(p) for d,p in re.findall(r'INSERT INTO departure \(.*?VALUES\s*\((\d+), (\d+),',handoff(3),re.S)}
assert len(bookings)==11 and len(departures)==6
payments=records('T-J06')[1:]
assert len({row[1] for row in payments if len(row)>1})==13
sales={p:[] for p in departures.values()}
for row in payments:
    if row and row[-1]=='CONFIRMED':
        sales[departures[bookings[int(row[0])]]].append(int(row[4]))
check=['# Manual cross-check of package receipts','','Each confirmed payment is counted once using its booking and departure. Pending and void receipts are excluded.','',
       '| Package | Confirmed payments | Addition (MYR) | Oracle total (MYR) |','|---|---:|---|---:|']
for row in records('T-A02')[1:]:
    if len(row)<2: continue
    package,name,count,total=row
    amounts=sales[int(package)]
    assert len(amounts)==int(count) and sum(amounts)==int(total)
    check.append(f'| {name} | {count} | {" + ".join(map(str,amounts)) or "No confirmed payments"} | {int(total):,} |')
check.extend(['','The 10 confirmed payments total MYR 15,064. The 13 payment rows include two pending receipts and one void receipt.','',
              'The customer count report includes 10 customers and 11 bookings. Customers 1000 and 1001 have two bookings each. Customer 1008 has none. The traveller report has 13 rows because booking 1001 has three passengers.',''])
assert sum(map(sum,sales.values()))==15064
(here/'Receipt-check.md').write_text('\n'.join(check))
text=['# Query results for report sections 8.3 and 8.4','','These results use the original 113-row dataset before the changes in script 04. Each result links to the SQL and the captured Oracle output.','']
for n in (2,3):
    text.append('## '+('8.3 Search and nested queries' if n==2 else '8.4 Joins and aggregates'))
    for key,desc,sql_id,goal in json.loads((root/f'tests/coursework/m{5-n}.json').read_text()):
        if '-E' in key or key=='T-A02-NULL':continue
        pic=members[n]/f'02_Screenshots/M{n}/{sql_id}.png'
        statement=re.search(r'^-- '+sql_id+r' \|[^\n]+\n([\s\S]*?;)',handoff(6 if n==2 else 5),re.M)[1]
        fence=chr(96)*3
        text.extend(['',f'### {sql_id} · {desc}','',''+fence+'sql',statement,fence,'',f'{goal} [Oracle result](../{pic.relative_to(root)})',''])
(here/'Query-results.md').write_text('\n'.join(text))
