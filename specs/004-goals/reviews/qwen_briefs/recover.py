import sys
task,out=sys.argv[1],sys.argv[2]
s=open('specs/004-goals/reviews/qwen_usage.log').read()
sec=s.split('### '+task+' ')[-1].split('\n### ')[0]
print('\n'.join(l for l in sec.split('\n') if ' error - ' in l))
L=sec.split('\n')
i=[k for k,l in enumerate(L) if l.startswith('+++ ')][-1]
res=[]
for l in L[i+1:]:
    if l.startswith('@@'): continue
    if l.startswith('+'): res.append(l[1:])
    else: break
open(out,'w').write('\n'.join(res)+'\n')
