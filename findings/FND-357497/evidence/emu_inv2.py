import subprocess, re, collections, os, json, sys
BASE=os.path.dirname(os.path.abspath(__file__))
SRC=os.path.expanduser('~/.hermes/cache/scratch/w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258')
LIB=os.path.expanduser('~/Applications/msp430-gcc/msp430-gcc-9.3.1.11_linux64/msp430-elf/lib/msp430-sim.ld')
inputs=[['-DSEED=0x1234567u'],['-DSEED=0x89abcdefu'],['-DSEED=0x55aa55aau'],['-DSEED=0x0f0f0f0fu'],['-DSEED=0x11223344u'],['-DSEED=1u','-DZERO'],['-DSEED=1u','-DONE'],['-DSEED=1u','-DMAXV']]
mains=[]
for i,fl in enumerate(inputs):
    o='mi_%d.o'%i
    subprocess.run(['clang-18','--target=msp430','-O1','-fno-addrsig']+fl+['-c','-I',SRC+'/p521/src','-I',SRC+'/src','-isystem','shim','sc_main_inv1.c','-o',o],check=True)
    mains.append(o)
rx_branch=re.compile(r'^branch:\s+0x([0-9a-f]+).*?-(J\w+): pc 0x([0-9a-f]+)\s*(?:->|to)\s*0x([0-9a-f]+) sr 0x[0-9a-f]+, (taken|not taken)')
out={}
if os.path.exists('w1870_inv_emu.json'):
    try: out=json.load(open('w1870_inv_emu.json'))
    except Exception: out={}
which=sys.argv[1:] or ['-O1','-O2','-O3','-Os']
for O in which:
    subprocess.run(['clang-18','--target=msp430',O,'-g','-fno-addrsig','-c','-I',SRC+'/p521/src','-I',SRC+'/src','-isystem','shim','sc_clang_inv.c','-o','sc_inv_g.o'],check=True)
    stats=collections.defaultdict(collections.Counter); ops={}
    for mi in mains:
        subprocess.run(['msp430-elf-gcc','-mmcu=msp430','-mcpu=msp430','-mhwmult=none','-Os','-T',LIB,mi,'sc_inv_g.o','-o','inv_r.elf'],check=True,capture_output=True)
        nm=subprocess.run(['msp430-elf-nm','-n','-S','inv_r.elf'],capture_output=True,text=True).stdout
        lo=hi=None
        for x in nm.split('\n'):
            f=x.split()
            if len(f)>=4 and f[3]=='w_inv': lo=int(f[0],16); hi=lo+int(f[1],16)
        tr='inv_r_tr.txt'
        if os.path.exists(tr): os.remove(tr)
        subprocess.run(['msp430-elf-run','--trace=on','--trace-branch=on','--trace-memory=off','--trace-file',tr,'inv_r.elf'],timeout=300,capture_output=True)
        with open(tr,'r',errors='ignore') as f:
            for line in f:
                if not line.startswith('branch:'): continue
                b=rx_branch.match(line)
                if not b: continue
                pc=int(b.group(1),16)
                if lo<=pc<hi and b.group(2)!='JMP':
                    off=pc-lo
                    stats[off][b.group(5)]+=1; ops[off]=b.group(2)
        os.remove(tr)
    rows=[]
    for off in sorted(stats):
        T=stats[off].get('taken',0); N=stats[off].get('not taken',0)
        ln=subprocess.run(['llvm-addr2line-18','-e','inv_r.elf','0x%x'%(lo+off)],capture_output=True,text=True).stdout.strip().split('/')[-1]
        rows.append({'pc':hex(off),'op':ops[off],'taken':T,'not_taken':N,'varying':T>0 and N>0,'line':ln})
    out[O]={'cond_addrs':len(stats),'varying':sum(1 for r in rows if r['varying']),'rows':rows}
    print(O,'cond',len(stats),'varying',out[O]['varying'],flush=True)
    json.dump(out,open('w1870_inv_emu.json','w'),indent=1)
print('done')
