import re

target = 'booking_id IN (1001, 1008)'
checks = [
 ('U-01','Customer 1006 phone','customer',"customer_id=1006","phone_number",'012-7788990','012-1234567',1),
 ('U-02','Departure 1004 price (MYR)','departure','departure_id=1004','package_price','2388','2588',1),
 ('U-03','Room surcharges (MYR)','room_type','1=1',"room_type_name||'='||extra_charge",'Double=0, Single=600, Triple=150, Twin=0','Double=0, Single=650, Triple=200, Twin=0',2),
 ('U-04','Pending bookings before December and December control','booking','booking_id IN (1002,1006,1008)',"booking_id||'='||booking_status",'1002=PENDING, 1006=PENDING, 1008=PENDING','1002=CONFIRMED, 1006=CONFIRMED, 1008=PENDING',2),
 ('U-05','Insurance 1003 verification','insurance','insurance_id=1003','insurance_verified','N','Y',1),
 ('U-06','Price audit entry (INSERT)','audit_log',"table_name='DEPARTURE' AND record_id='1004' AND column_name='PACKAGE_PRICE'","staff_id||' '||action_type||' '||dbms_lob.substr(old_value,20)||' to '||dbms_lob.substr(new_value,20)",'none','1000 UPDATE 2388 to 2588',1),
 ('D-01','Departure audit rows and other audit rows','audit_log','1=1',"table_name||'='||record_id",'BOOKING=1000, CANCELLATION=1000, DEPARTURE=1000, DEPARTURE=1004','BOOKING=1000, CANCELLATION=1000',2),
 ('D-02','Referenced customer 1001','customer','customer_id=1001','customer_id','1001','1001',0)]
for i,(table,condition,count) in enumerate([
 ('insurance_family_member',f'insurance_id IN (SELECT insurance_id FROM insurance WHERE {target})',2),
 ('insurance',target,2),('booking_passenger',target,4),('payment',target,2),
 ('instalment_plan',target,1),('invoice',target,1),('booking','customer_id=1001',2),('customer','customer_id=1001',1)
],1):
    checks.append((f'D-03.{i}',f'Delete {table} rows',table,condition,'count(*)',str(count),'0',count))

def probe(c):
    _,_,table,condition,expr,*_=c
    value = 'count(*)' if expr=='count(*)' else f"nvl(listagg({expr}, ', ') within group (order by {expr}), 'none')"
    return f"select {value} from {table} where {condition};"

def snapshot():
    return '\n'.join(probe(c) for c in checks[8:])+'\n'+probe(checks[6])+'\n'+probe(checks[3])

def build(dml):
    actions = re.findall(r'^\s*((?:UPDATE|DELETE FROM|INSERT INTO)\s+[^;]+);',dml,re.M|re.I)
    block = re.search(r'^BEGIN\n.*?^END;\n/',dml[dml.index('-- D-03 +'):],re.M|re.S).group()
    assert len(actions)==16 and all(q in block for q in actions[8:])
    script = []
    for i,c in enumerate(checks[:8]):
        script.extend(['prompt [['+c[0]+']]',probe(c)])
        if i==7:
            script.extend(['whenever sqlerror continue none',actions[i]+';','whenever sqlerror exit failure rollback'])
        else:
            script.append('begin\n'+actions[i]+";\ndbms_output.put_line('Rows: '||sql%rowcount);\nend;\n/")
        script.extend([probe(c),'commit;'])
    script.extend(['prompt [[PRE]]',snapshot(),'prompt [[TRACE]]'])
    traced = block
    for c,q in zip(checks[8:],actions[8:]):
        _,_,table,condition,*_=c
        trace = f"""dbms_output.put_line('[[{c[0]}]]');
    dbms_output.put_line('Rows: '||sql%rowcount);
    select count(*) into remaining from {table} where {condition};
    dbms_output.put_line(remaining);"""
        traced=traced.replace(q+';',q+';\n    '+trace)
    script.extend(['declare remaining number;\n'+traced,'prompt [[D-04]]',snapshot(),
                   'prompt [[REPLAY]]',block,snapshot(),'prompt [[END]]','commit;'])
    return actions, '\n'.join(script)+'\n'
