import sys
sys.path.insert(0,'/src/bip-schnorr-secp521r1')
import reference as r
print('optimize flag', sys.flags.optimize, '__debug__', __debug__)
n=r.n
def t(label, f):
    try:
        v=f()
        print(label,'->',(v.hex() if isinstance(v,(bytes,bytearray)) else v))
    except BaseException as e:
        print(label,'-> raises',type(e).__name__, str(e)[:60])
t('int_to_bytes(-1,66)', lambda: r.int_to_bytes(-1,66))
t('int_to_bytes(256**66,66)', lambda: r.int_to_bytes(256**66,66))
t('int_to_bytes(256**66-1,66)[:3]', lambda: r.int_to_bytes(256**66-1,66)[:3])
t('scalar_to_bytes(-1)', lambda: r.scalar_to_bytes(-1))
t('scalar_to_bytes(n)[:3]', lambda: r.scalar_to_bytes(n)[:3])
t('scalar_to_bytes(n)==scalar_to_bytes(n-?)', lambda: r.scalar_to_bytes(n)[0])
t('scalar_to_bytes(2**521)[:3]', lambda: r.scalar_to_bytes(2**521)[:3])
t('scalar_to_bytes(2**521+5)[:3]', lambda: r.scalar_to_bytes(2**521+5)[:3])
t('scalar_to_bytes(60*2**520)', lambda: r.scalar_to_bytes(60*2**520))
# does an out-of-range s equal a valid encoding of another scalar?
def same():
    s=n+7
    enc=r.scalar_to_bytes(s)
    return (enc.hex()[:4], r.scalar_from_bytes_checked(enc), s-n, (n+7)%2**521)
t('scalar_to_bytes(n+7) decode', same)
def same2():
    s=2**521+9
    enc=r.scalar_to_bytes(s)
    return (enc[0], enc==r.scalar_to_bytes(9+2**521 % (2**521)), r.scalar_from_bytes_checked(enc))
t('scalar_to_bytes(2**521+9)', same2)
def neg():
    s=-3
    enc=r.scalar_to_bytes(s)
    return (enc[0], r.scalar_from_bytes_checked(enc))
t('scalar_to_bytes(-3)', neg)
def two():
    s=2**521+9
    enc=r.scalar_to_bytes(s)
    return (enc[0], enc[1:]==r.scalar_to_bytes(9)[1:], r.scalar_from_bytes_checked(enc))
t('scalar_to_bytes(2**521+9) vs 9', two)
def tail():
    s=n+3
    return (r.scalar_to_bytes(s)[0], r.scalar_from_bytes_checked(r.scalar_to_bytes(s)))
t('scalar_to_bytes(n+3)', tail)
# sig_to_bytes path
t('sig_to_bytes(G, n)[:2]', lambda: r.sig_to_bytes(r.G, n)[:2])
