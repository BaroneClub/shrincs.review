import re, traceback
text=open('/src/bip-waystone.md').read()
lines=text.split('\n')
blocks=[]; i=0
while i<len(lines):
    if lines[i].strip()=='```python':
        j=i+1
        while lines[j].strip()!='```': j+=1
        blocks.append((i+2, '\n'.join(lines[i+1:j]))); i=j
    i+=1
print('python blocks start lines:',[b[0] for b in blocks])
ns={}
for start,src in blocks:
    exec(compile('\n'*(start-1)+src,'bip-waystone.md','exec'),ns)
print('import hashlib anywhere:', 'import hashlib' in text)
for call in ["ns['tagged_hash']('TapLeaf', b'')",
             "ns['p2mr_output_script']((0xc2, bytes([0x51])))"]:
    try:
        r=eval(call); print('OK', call, r.hex())
    except Exception as e:
        tb=traceback.extract_tb(e.__traceback__)[-1]
        print('ERR', call, type(e).__name__, e, 'at', tb.filename, 'line', tb.lineno)
import hashlib
ns['hashlib']=hashlib
try:
    print('with hashlib:', ns['p2mr_output_script']((0xc2, bytes([0x51]))).hex())
except Exception as e:
    tb=traceback.extract_tb(e.__traceback__)[-1]; print('ERR with hashlib', type(e).__name__, e, 'line', tb.lineno)
