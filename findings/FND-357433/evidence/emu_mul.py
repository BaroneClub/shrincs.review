import subprocess, re, collections, os, json
BASE=os.path.dirname(os.path.abspath(__file__))
SRC=os.path.expanduser('~/.hermes/cache/scratch/w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258')
LIB=os.path.expanduser('~/Applications/msp430-gcc/msp430-gcc-9.3.1.11_linux64/msp430-elf/lib/msp430-sim.ld')
subprocess.run(['clang-18','--target=msp430','-O1','-fno-addrsig','-c','-I',SRC+'/p521/src','-I',SRC+'/src','-isystem','shim','sc_main_mul.c','-o','sc_main_mul.o'],check=True)
out={}
for O in ['-O1','-O2','-O3','-Os','-Oz']:
    subprocess.run(['clang-18','--target=msp430',O,'-g','-fno-addrsig','-c','-I',SRC+'/p521/src','-I',SRC+'/src','-isystem','shim','sc_clang_mul.c','-o','sc_mul_g.o'],check=True)
    subprocess.run(['msp430-elf-gcc','-mmcu=msp430','-mcpu=msp430','-mhwmult=none','-Os','-T',LIB,'sc_main_mul.o','sc_mul_g.o','-o','sc_mul.elf'],check=True,capture_output=True)
    nm=subprocess.run(['msp430-elf-nm','-n','sc_mul.elf'],capture_output=True,text=True).stdout
    starts={x.split()[2]:int(x.split()[0],16) for x in nm.split('\n') if len(x.split())>=3 and re.match(r'^[0-9a-f]{8}$',x.split()[0])}
    wm=starts['w_marker']
    nms=subprocess.run(['msp430-elf-nm','-n','-S','sc_mul.elf'],capture_output=True,text=True).stdout
    sz=[int(x.split()[1],16) for x in nms.split('\n') if len(x.split())>=4 and x.split()[3]=='w_mul'][0]
    tr='sc_mul_tr.txt'
    if os.path.exists(tr): os.remove(tr)
    subprocess.run(['msp430-elf-run','--trace=on','--trace-branch=on','--trace-memory=on','--trace-file',tr,'sc_mul.elf'],timeout=180,capture_output=True)
    rx_branch=re.compile(r'^branch:\s+0x([0-9a-f]+).*?-(J\w+): pc 0x([0-9a-f]+)\s*(?:->|to)\s*0x([0-9a-f]+) sr 0x[0-9a-f]+, (taken|not taken)')
    rx_mark=re.compile(r'^memory:\s+0x[0-9a-f]+ .*-PUT: \[0x%x\]\.(?:8|16) <- (0x[0-9a-f]+)'%wm)
    seg=None; stats=collections.defaultdict(collections.Counter); ops={}
    for line in open(tr):
        m=rx_mark.match(line)
        if m:
            v=int(m.group(1),16); seg=v if 1<=v<=8 else None; continue
        if seg is None: continue
        b=rx_branch.match(line)
        if not b: continue
        pc=int(b.group(1),16); op=b.group(2)
        if starts['w_mul']<=pc<starts['w_mul']+sz and op!='JMP':
            stats[pc][b.group(5)]+=1; ops[pc]=op
    rows=[]
    for pc in sorted(stats):
        T=stats[pc].get('taken',0); N=stats[pc].get('not taken',0)
        ln=subprocess.run(['llvm-addr2line-18','-e','sc_mul.elf','0x%x'%pc],capture_output=True,text=True).stdout.strip().split('/')[-1]
        rows.append({'pc':hex(pc),'op':ops[pc],'taken':T,'not_taken':N,'varying':T>0 and N>0,'line':ln})
    out[O]={'cond_addrs':len(stats),'varying':sum(1 for r in rows if r['varying']),'rows':rows}
    print(O,[(r['line'],r['op'],r['taken'],r['not_taken']) for r in rows])
json.dump(out,open('w1870_mul_emu.json','w'),indent=1)
