# Own parse of the example leaf script from the question: OP_CODESEPARATOR <147-byte push> OP_CHECKSIG.
# Opcode positions follow bip-0342.mediawiki L110 (first opcode is 0; a multi-byte push counts as one opcode).
import struct
script=bytes([0xab, 0x4c, 147])+bytes([0x43])+bytes(146)+bytes([0xac])   # 0xab, OP_PUSHDATA1 147, data, 0xac
pos=0; i=0; last=None; ops=[]
while i<len(script):
    op=script[i]
    if op==0x4c: n=script[i+1]; i+=2+n
    elif 1<=op<=0x4b: i+=1+op
    else: i+=1
    ops.append((pos,hex(op)))
    if op==0xab: last=pos
    pos+=1
print('ops',ops)
print('codesep_pos at CHECKSIG, LE bytes:',struct.pack('<I',last).hex() if last is not None else 'ffffffff')
print('no codesep executed:',struct.pack('<I',0xffffffff).hex())
# byte offset of the same OP_CODESEPARATOR if counted in bytes after a 147B push first: shows opcode vs byte counting differ
s2=bytes([0x4c,147])+bytes(147)+bytes([0xab,0xac])
print('script 2: push then CODESEPARATOR: opcode position 1, byte offset',2+147)
