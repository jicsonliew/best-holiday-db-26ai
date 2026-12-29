"""Run from the repository root with SQL*Plus and a fresh BH26_GROUP_TEST schema."""
import json
import os
import re
import shlex
import subprocess
from pathlib import Path
import dml
import expected
import report
import getpass
import sys

root = Path(__file__).resolve().parents[2]
here = Path(__file__).resolve().parent
members = {n: next(root.glob(f'member-{n}-*')) for n in range(1,5)}
def source(n, number):
    return next((members[n]/'01_Scripts').glob(f'{number:02}_*.sql')).read_text()

ddl, teardown, seed, changes = source(4,1), source(4,2), source(1,3), source(1,4)
tables = re.findall(r'^CREATE TABLE (\w+)',ddl,re.M)
assert len(tables)==20
counts = ' union all '.join(f"select '{t}' as table_name, count(*) n from {t}" for t in tables)
schema = """select count(*) from user_tables;
select count(*) from user_tab_columns where table_name in (select table_name from user_tables);
select count(*) from user_constraints where constraint_type='P';
select count(*) from user_constraints where constraint_type='U';
select count(*) from user_constraints where constraint_type='R';
select count(*) from user_constraints where status<>'ENABLED' or validated<>'VALIDATED';"""
setup = """whenever sqlerror exit failure rollback
whenever oserror exit failure rollback
set autocommit off
set define off sqlblanklines on echo off verify off feedback off heading off pagesize 0 linesize 240 trimout on serveroutput on size unlimited
alter session set nls_numeric_characters = '.,';
alter session set nls_date_format = 'YYYY-MM-DD HH24:MI:SS';
begin
 if user <> 'BH26_GROUP_TEST' or sys_context('USERENV','CON_NAME') <> 'FREEPDB1'
 or sys_context('USERENV','CURRENT_SCHEMA') <> user then raise_application_error(-20001,'Use the disposable schema'); end if;
end;
/
prompt [[VERSION]]
select banner_full from v$version;
select user||' / '||sys_context('USERENV','CON_NAME') from dual;
"""
def mark(key, sql):
    return f'\nprompt [[{key}]]\n{sql}\n'

def run(script,password):
    cmd=shlex.split(os.getenv('BH_SQLPLUS','sqlplus -s -L'))
    p=subprocess.run(cmd+['/nolog'],input='whenever sqlerror exit failure\nconnect BH26_GROUP_TEST/"'+password+'"@//localhost:1521/FREEPDB1\n'+setup+script+'\nexit success rollback\n',capture_output=True,text=True)
    raw=p.stdout.replace(password,'[redacted]')
    if p.returncode or 'SP2-' in raw or 'Error starting' in raw:
        raise RuntimeError((p.returncode,p.stderr.replace(password,'***')[-400:],raw[-650:]))
    result={k: v.strip() for k,v in re.findall(r'\[\[([^\]]+)\]\]([\s\S]*?)(?=\[\[|\Z)',raw)}
    assert '26ai Free' in result['VERSION']
    return result

alter_probe = """select count(*) as column_count, max(char_length) as max_chars
from user_tab_columns
where table_name='CUSTOMER' and column_name='DEMO_CONTACT_NOTE';"""

def build():
    script=mark('EMPTY','select count(*) from user_objects;')+ddl+mark('CREATE',schema)
    for name in tables:
        script+=mark('DESC-'+name,'set linesize 98\ndescribe '+name+'\nset linesize 240')
    col=alter_probe
    for line in teardown.splitlines():
        script+=line+'\n'
        if line.startswith('ALTER TABLE'):
            script+=mark('ALTER'+line.split()[3],col)
    script+=mark('DROPPED','select count(*) from user_tables;')+ddl+mark('REBUILT',schema)
    script+=mark('SEED','set feedback on\n'+seed+'\nset feedback off')
    script+=mark('COUNTS',counts+';')
    return script

def queries():
    script='\nset markup csv on quote on\nset heading on feedback on\n'
    lookup={}
    for i,number in [(2,5),(3,6)]:
        sql=source(5-i,number)+'\n'+(members[i]/'03_Cross_Testing/Edge_Cases.sql').read_text()
        ids=json.loads((here/f'm{i}.json').read_text())
        for test, label, key, expected in ids:
            statement=re.search(r'^-- '+re.escape(key)+r' \|[^\n]+\n([\s\S]*?;)',sql,re.M).group(1)
            lookup[test]=(i,label,key,expected,statement)
            script+=mark(test,statement)
    return lookup,script+'\nset markup csv off\nset heading off feedback off pagesize 0\n'


def edge_cases():
    script=(members[1]/'03_Cross_Testing/Edge_Cases.sql').read_text()
    return re.sub(r'^-- (M1-X\d+) \|',r'prompt [[\1]]\n-- \1 |',script,flags=re.M)

def integration():
    # Execute all six final handoffs, including the uninstrumented Member 1 script.
    sql=teardown+ddl+seed+mark('04','set markup csv on quote on\nset feedback on heading on\n'+changes)
    sql+=mark('05',source(3,5))+mark('06',source(2,6))
    return sql+'\nset markup csv off\nset feedback off heading off pagesize 0\n'+mark('FINAL',dml.snapshot())+mark('FINAL_COUNTS',counts+';')

def main():
    password=getpass.getpass('Disposable schema password: ') if sys.stdin.isatty() else input()
    lookup,sql=queries()
    actions,trace=dml.build(changes)
    standalone=(root/'run_group.sql').read_text()
    expanded=re.sub(r'^@@(.+)$',lambda m:(root/m[1]).read_text(),standalone,flags=re.M)
    final=run(mark('GROUP',expanded),password)
    assert 'Group scripts complete' in final['GROUP'] and 'ORA-02292' in final['GROUP']
    reset='drop view vw_unpaid_bookings;\ndrop view vw_departure_seats;\n'+teardown
    r=run(reset+build()+edge_cases()+sql+trace+integration(),password)
    r['GROUP']=final['GROUP']
    for test in lookup:
        expected.verify(test,r[test])
    assert r['EMPTY']==r['DROPPED']=='0'
    assert r['CREATE'].split()==r['REBUILT'].split()==['20','115','20','15','22','0']
    assert [r['ALTER'+a].split() for a in ['ADD','MODIFY','DROP']]==[['1','20'],['1','40'],['0']]
    assert r['SEED'].count('1 row created.')==113
    assert sum(int(line.split()[-1]) for line in r['COUNTS'].splitlines())==113
    assert r['PRE']==r['D-04']==r['REPLAY']==r['FINAL']
    assert r['04'].count('ORA-02292')==1
    assert sum(int(line.split()[-1]) for line in r['FINAL_COUNTS'].splitlines())==112
    print('Schema, seed, 38 query checks and integration passed')
    report.publish(members,r,lookup,actions,tables,schema,col_sql=alter_probe,teardown=teardown)

if __name__=='__main__':
    main()
