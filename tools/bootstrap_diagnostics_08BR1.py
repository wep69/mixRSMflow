"""Independent numerical reference for event counts/MCSE, not an R execution."""
import math, json
from pathlib import Path
status=['ok']*60+['no_feasible_candidate']*20+['prediction_failed']*5+['nonconverged']*10+['refit_failed']*5
accepted=[s in ('ok','no_feasible_candidate','prediction_failed') for s in status]
feasible=[s=='ok' for s in status]
def rate(event,denominator):
    n=sum(denominator); k=sum(e and d for e,d in zip(event,denominator))
    return (k,n,k/n,math.sqrt((k/n)*(1-k/n)/n)) if n else (k,n,None,None)
a=rate(accepted,[True]*100); b=rate(feasible,accepted); c=rate(feasible,[True]*100); d=rate([True],[False]);
checks=[a[:2]==(85,100),b[:2]==(60,85),c[:2]==(60,100),a[2]==.85,math.isclose(b[2],12/17),math.isclose(c[3],math.sqrt(.24/100)),d==(0,0,None,None),math.isclose(a[3],math.sqrt(.1275/100))]
assert all(checks)
result={'checks_passed':sum(checks),'checks_total':len(checks),'accepted':a,'feasible_given_accepted':b,'feasible_given_attempted':c,'empty_denominator':d,'R_runtime':'NOT_RUN'}
print(json.dumps(result,indent=2))
