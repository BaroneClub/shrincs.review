import re,sys,glob
COND=re.compile(r'^(jeq|jne|jl|jge|jlt|jgt|jle|jhs|jlo|jhi|jls|jc|jnc|jz|jnz)\b')
def parse(fn, func='w1851_fe_negate'):
    lines=open(fn).read().splitlines()
    files={}
    cur=None; infn=False; out=[]
    for ln in lines:
        m=re.match(r'\s*\.file\s+(\d+)\s+"([^"]*)"(?:\s+"([^"]*)")?', ln)
        if m:
            num=int(m.group(1)); name=(m.group(3) or '') if m.group(3) else m.group(2).split('/')[-1]
            files[num]=name; continue
        m=re.match(r'^([\w.$]+):', ln)
        if m:
            if m.group(1)==func: infn=True; cur=None
            elif infn and not m.group(1).startswith('.L') and not m.group(1).startswith('LBB'):
                infn=False
            continue
        m=re.match(r'\s*\.loc\s+(\d+)\s+(\d+)', ln)
        if m: cur=(files.get(int(m.group(1)),str(m.group(1))), int(m.group(2))); continue
        if infn:
            s=ln.strip()
            if not s or s.startswith('.') or s.startswith(';') or s.startswith('#'): continue
            out.append((cur, s))
    branches=[(c,s) for c,s in out if COND.match(s.split()[0])]
    return out, branches
for fn in sys.argv[1:]:
    out,br=parse(fn)
    from collections import Counter
    c=Counter((cur if cur else ('?',0)) for cur,s in br)
    print('==',fn,'instr',len(out),'condbranches',len(br))
    for k,v in sorted(c.items()): print('   ',k[0],'L'+str(k[1]),v)
    # sample branch lines
    for cur,s in br[:3]: print('    ex:',cur,s)
