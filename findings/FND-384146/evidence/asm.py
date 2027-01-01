import re
w={'p521_scalar_set_b66_seckey':('scalar_impl.h',230),'secp521r1_ec_seckey_tweak_add_helper':('p521_impl.h',664),'secp521r1_ec_seckey_tweak_mul':('p521_impl.h',720),'secp521r1_adaptor_extract':('main_impl.h',309)}
for m in('i586','i686'):
  for f,(fl,ln) in w.items():
    T=open('out/INT64.%s.Oz.s'%m).read().split('\n');files={}
    for l in T:
        x=re.match(r'\s*\.file\s+(\d+)\s+(?:"[^"]*"\s+)?"([^"]+)"',l)
        if x: files[x[1]]=x[2].split('/')[-1]
    on=False;loc=None;out=[];hit=[]
    for l in T:
        if l.startswith(f+':'): on=True
        elif on and re.match(r'^\.Lfunc_end',l): break
        x=re.match(r'\s*\.loc\s+(\d+)\s+(\d+)',l)
        if x: loc=(files.get(x[1]),int(x[2]))
        if on and (re.match(r'\s+[a-z]',l) and not re.match(r'\s+\.',l) or re.match(r'^\.LBB',l)):
            out.append((loc,l.split('#')[0].rstrip()))
            if loc==(fl,ln): hit.append(len(out)-1)
    print('=== clang 18.1.3 -march=%s -Oz  %s  (instructions attributed to %s:%d marked *)'%(m,f,fl,ln))
    a,b=max(0,hit[0]-3),min(len(out),hit[-1]+4)
    for i in range(a,b): print('%s %-18s %s'%('*' if i in hit else ' ', '%s:%s'%(out[i][0] or ('',0)),out[i][1]))
