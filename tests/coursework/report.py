"""Generate per-member evidence from the verified SQL*Plus output."""
import csv
import json
import re
from pathlib import Path
import dml
import expected

def publish(members, r, lookup, actions, tables, schema, col_sql, teardown):
    root=members[1].parent
    directory=Path(__file__).resolve().parent
    version=r['VERSION'].splitlines()[0]
    records={n:[] for n in members}
    views={}
    def shot(folder,key,text,cross=False):
        location=Path('03_Cross_Testing/Screenshots') if cross else Path('02_Screenshots')/f'M{n}'
        path=folder/location/f'{key}.png'
        views[str(path.relative_to(root))]=text.expandtabs()
        return str(path.relative_to(folder/'03_Cross_Testing')) if cross else str(Path('..')/path.relative_to(folder))

    def add(n,key,label,sql,goal,actual,body):
        image=shot(members[n],key,sql+'\n\n'+body,cross=True)
        records[n].append([key,label,sql,goal,actual,'Pass',image])

    for key,(n,label,sql_id,goal,statement) in lookup.items():
        actual=expected.verify(key,r[key])
        add(n,key,label,statement,goal,actual,r[key])
    for i,(code,value) in enumerate([('01400','0'),('00001','0'),('02291','0'),('02290','2388'),('1004','0')],1):
        key=f'M1-X0{i}'
        lines=r[key].splitlines()
        assert lines[-1].strip()==value
        if i<5:
            assert lines[0].startswith('ORA-'+code),lines
            goal=f'ORA-{code}, follow-up query returns {value}'
        else:
            assert lines[0].strip()==code
            goal='Generated ID 1004, zero test rows after rollback'
        path=members[1]/'03_Cross_Testing/Edge_Cases.sql'
        label,sql=re.search(r'-- '+key+r' \| (.+)\n([\s\S]*?)(?=\n-- M1-X|\Z)',path.read_text()).groups()
        add(1,key,label,sql.strip(),goal,'; '.join(line.strip() for line in lines),r[key])
    before=[line.strip() for line in r['PRE'].splitlines()]
    for i,(key,label,table,condition,expr,initial,final,count) in enumerate(dml.checks):
        lines=[line.strip() for line in r[key].splitlines() if line.strip()]
        observed=lines[0] if i<8 else before[i-8]
        assert observed==initial and lines[-1]==final,(key,observed,lines)
        if key=='D-02':
            assert 'ORA-02292' in r[key]
            goal='ORA-02292, customer 1001 retained'
            actual=observed+' → ORA-02292 → '+lines[-1]
        else:
            assert lines[-2]==f'Rows: {count}',(key,lines)
            goal=f'{initial} → {final} ({count} affected)'
            actual=f'{observed} → {lines[-1]} ({lines[-2]})'
        body='Before: '+observed+'\n'+'\n'.join(lines[1:] if i<8 else lines)
        add(4,key,label,actions[i]+';',goal,actual,body)
    assert sum(c[-1] for c in dml.checks[8:])==15
    add(4,'D-04','Rollback and unmodified block replay','ROLLBACK;',
        'Restore all eight counts and preserve committed changes',
        ', '.join(f'{c[2]}={v}' for c,v in zip(dml.checks[8:],before)),
        'Before deletion\n'+r['PRE']+'\n\nAfter rollback\n'+r['D-04']+'\n\nAfter replay\n'+r['REPLAY'])
    for n,rows in records.items():
        folder=members[n]/'03_Cross_Testing'
        file=folder/f'Member_{[0,4,3,2,1][n]}_Cross_Test_Results'
        with file.with_suffix('.csv').open('w',newline='') as f:
            writer=csv.writer(f,lineterminator='\n')
            writer.writerow(['Test ID','Action','SQL','Expected','Actual on Oracle 26ai Free','Result','Screenshot'])
            writer.writerows(rows)
        text=f'# Member {n} testing Member {[0,4,3,2,1][n]}\n\n{version} · BH26_GROUP_TEST / FREEPDB1 · {len(rows)}/{len(rows)} passed.\n\n'
        text+=f'The checks use the clean 113-row seed. The [SQL*Plus results](Oracle_Results.txt) include all returned columns. The [CSV]({file.with_suffix(".csv").name}) includes the SQL for each case. Screenshots render the captured SQL and output.\n\n'
        if n==3: text+='The three date tests include midnight on the opening day and noon on the closing day. The revised filters include both.\n\n'
        if n==4: text+='The foreign-key rejection is intentional. The eight child-first deletes remove 15 rows temporarily. The rollback restores them while retaining the earlier committed changes.\n\n'
        text+='| Test | Action | Expected | Actual | Result |\n|---|---|---|---|---|\n'
        for key,label,sql,goal,actual,result,image in rows:
            text+=f'| [{key}]({image}) | {label} | {goal} | {actual} | {result} |\n'
        file.with_suffix('.md').write_text(text)
        (folder/'Oracle_Results.txt').write_text(r['VERSION']+'\n\n'+'\n\n'.join(
            key+'\n'+sql+'\n'+r[key].expandtabs() for key,label,sql,*_ in rows)+'\n')
    n=4
    for key,label,sql,goal,actual,result,image in records[4]:
        proof=views[str((members[4]/'03_Cross_Testing'/image).relative_to(root))]
        n=1
        shot(members[1],key,proof)
    n=4
    for table in tables:
        key=table.upper()
        shot(members[4],key,'DESCRIBE '+key+'\n\n'+r['DESC-'+table])
    n=1
    snapshots=re.findall(r'(?m)^-- TABLE_(\d+)\nSELECT \* FROM (\w+);',next((members[1]/'01_Scripts').glob('04*')).read_text())
    outputs=re.split(r'(?m)^\d+ rows? selected\.$',r['04'])[-21:-1]
    assert len(snapshots)==len(outputs)==20
    counts={row.split()[0]:int(row.split()[1]) for row in r['FINAL_COUNTS'].splitlines()}
    for (num,table),data in zip(snapshots,outputs):
        assert len(list(csv.reader(data.strip().splitlines())))==counts[table]+1,table
        shot(members[1],'TABLE_'+num+'_'+table,'SELECT * FROM '+table+';\n\n'+data.strip())
    for n in (2,3):
        for key,(owner,label,sql_id,goal,statement) in lookup.items():
            if owner==5-n and '-E' not in key and key!='T-A02-NULL':
                shot(members[n],sql_id,statement+'\n\n'+r[key])
    n=4
    for statement in teardown.splitlines():
        if statement.startswith('ALTER TABLE'):
            key='ALTER'+statement.split()[3]
            values=r[key].split()
            result='Column count: '+values[0]+'    Maximum characters: '+(values[1] if len(values)>1 else 'NULL')
            shot(members[4],key,statement+'\n\n'+col_sql+'\n\n'+result)
    for key in ['CREATE','REBUILT']:
        labels=['Tables','Columns','Primary keys','Unique constraints','Foreign keys','Disabled or unvalidated constraints']
        output='\n'.join(f'{label}: {value}' for label,value in zip(labels,r[key].split()))
        shot(members[4],key,key+' · catalog verification\n\n'+schema+'\n\n'+output)
    shot(members[4],'DROPPED','After the 20 child-first DROP statements\n\nselect count(*) from user_tables;\n\nRemaining tables: '+r['DROPPED'])
    (directory/'oracle-results.txt').write_text('\n\n'.join('['+k+']\n'+v.expandtabs() for k,v in r.items())+'\n')
    (directory/'screens.json').write_text(json.dumps(views,ensure_ascii=False,indent=2)+'\n')
    print(f'{sum(map(len,records.values()))} cross-tests passed. {len(views)} evidence images queued.')
