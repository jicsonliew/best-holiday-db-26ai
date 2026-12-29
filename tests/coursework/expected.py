"""Ordered key projections for the 113-row seed. All result rows are retained."""
from csv import reader

def ids(*items):
    return [(str(i),) for i in items]

expected = {
    'T-J01': ids(*range(1000,1011)),
    'T-J02': ids(1009,1010,1003,1002,1000,1001,1006,1007,1004,1005,1008),
    'T-J03': [(str(b),str(c)) for b,c in [
        (1000,1000),(1001,1001),(1001,1002),(1001,1006),(1002,1003),
        (1003,1004),(1004,1005),(1005,1006),(1006,1007),(1007,1009),
        (1008,1001),(1009,1002),(1010,1000)]],
    'T-J04': ids(1008),
    'T-J05': [(str(i),name) for i,name in enumerate([
        'Phong Xiao Wei','Phong Xiao Wei','Phong Xiao Wei','Lau Jing Ying',
        'Joyce Wong','Joyce Wong','Tan Mei Ling','Tan Mei Ling',
        'Phong Xiao Wei','Phong Xiao Wei','Phong Xiao Wei'],1000)],
    'T-J06': [(str(b),str(i),{1003:'PENDING',1004:'VOID',1008:'PENDING'}.get(i,'CONFIRMED'))
              for i,b in enumerate([1000,1000,1001,1002,1003,1004,1005,1007,1008,1009,1009,1010,1010],1000)],
    'T-A01': [(str(i),str(n)) for i,n in zip([1000,1001,1002,1003,1004,1005,1006,1007,1009,1008],[2,2,1,1,1,1,1,1,1,0])],
    'T-A02': [('China Golden Route 7D','4','5688'),('Taiwan Leisure 6D','4','5376'),
              ('Japan Sakura Highlights 8D','2','4000'),('Korea Winter Discovery 6D','0','0'),
              ('Vietnam Heritage 5D','0','0')],
    'T-A03': [('Japan Sakura Highlights 8D','1','6888'),('Korea Winter Discovery 6D','1','4288'),
              ('China Golden Route 7D','2','3788'),('Taiwan Leisure 6D','1','2688'),
              ('Vietnam Heritage 5D','1','2388')],
    'T-A04': [('Twin','2688','6888'),('Double','2688','6888'),('Triple','4038','7038'),('Single','4888','4888')],
    'T-A05': [('1000','2')], 'T-A05-E': [],
    'M3-X01': ids(1000,1002), 'M3-X02': [('1002','Japan Sakura Highlights 8D')],
    'M3-X03': ids(1002,1000,1001), 'M3-X04': [('1000','3888'),('1002','4288')],
    'M3-X05': ids(1002,1006), 'M3-X06': [('1003','500','PENDING'),('1008','800','PENDING')],
    'M3-X07': ids(1003,1007), 'M3-X08': ids(1000,1001,1005,1006,1007,1009),
    'M3-X09': ids(1008), 'M3-X10': ids(1007), 'M3-X11': ids(1005),
    'M3-X12': [('1003','6888'),('1002','4288')],
    'M3-X13': [('1005','Double','6888'),('1008','Triple','7038'),('1004','Twin','6888')],
    'M3-X14': ids(1000), 'M3-X15': 'View created.',
    'M3-X16': [('1001','6','18'),('1005','2','20'),('1003','3','21'),('1000','1','23')],
    'M3-X17': 'View created.', 'M3-X18': ids(1002,1006,1008),
    'M3-E01': [], 'M3-E02': ids(9001,9002), 'M3-E03': ids(9001,9002),
    'M3-E04': ids(9001,9002), 'M3-E05': [('1002','0','22')], 'M3-E06': [('N',)]
}
expected["T-A02-NULL"] = [('9001', '2', '1', '500'), ('9002', '0', '0', '0')]
expected["M3-E07"] = [('9002',)]
columns = {'T-A02-NULL':(0,1,2,3),'T-J03':(0,1),'T-J05':(0,1),'T-J06':(0,1,5),'T-A01':(0,2),
           'T-A02':(1,2,3),'T-A03':(1,2,3),'T-A04':(1,2,3),'T-A05':(0,2),
           'M3-X02':(0,1),'M3-X04':(0,4),'M3-X06':(0,4,6),'M3-X12':(0,3),
           'M3-X13':(0,2,3),'M3-X16':(0,3,4),'M3-E05':(0,1,2),'M3-E06':(2,)}

def verify(key, output):
    target = expected[key]
    if isinstance(target,str):
        assert output == target, (key,output)
        return output
    if not target:
        assert output == 'no rows selected', (key,output)
        return '0 rows'
    rows = [row for row in reader(output.splitlines()) if len(row)>1]
    actual = [tuple(row[i] for i in columns.get(key,(0,))) for row in rows[1:]]
    assert actual == target, (key,actual,target)
    return '; '.join(' / '.join(row) for row in actual)
