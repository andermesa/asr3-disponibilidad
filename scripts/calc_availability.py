import sys, csv, itertools, statistics
def parse_jtl(path):
    rows=[]
    with open(path, newline='') as f:
        reader=csv.DictReader(f)
        for r in reader:
            try:
                ts=int(r.get('timeStamp','0')); code=int(r.get('responseCode','0'))
                success=r.get('success','false').lower()=='true'
                rows.append((ts, code, success))
            except: pass
    rows.sort(key=lambda x:x[0])
    return rows
def availability(rows):
    total=len(rows); errors=sum(1 for _,c,s in rows if not s or c<200 or c>=300)
    avail=100.0*(1-errors/total) if total else 0.0
    bursts=[]
    for ok, grp in itertools.groupby(rows, key=lambda x: (x[2] and 200<=x[1]<300)):
        if not ok:
            g=list(grp); bursts.append((g[0][0], g[-1][0]))
    if bursts:
        durations=[(e-s)/1000.0 for s,e in bursts]
        mttr=statistics.mean(durations)
        total_secs=(rows[-1][0]-rows[0][0])/1000.0
        mtbf=total_secs/len(bursts) if bursts else total_secs
    else:
        mttr=0.0; mtbf=(rows[-1][0]-rows[0][0])/1000.0 if rows else 0.0
    return {'total':total,'errors':errors,'availability_percent':round(avail,4),
            'fail_bursts':len(bursts),'mtbf_seconds':round(mtbf,2),'mttr_seconds':round(mttr,2)}
if __name__=='__main__':
    if len(sys.argv)<2: print('Usage: python calc_availability.py <results.jtl>'); sys.exit(1)
    rows=parse_jtl(sys.argv[1]); m=availability(rows)
    print('\n=== Disponibilidad (JTL) ==='); [print(f'{k}: {v}') for k,v in m.items()]
