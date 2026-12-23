import sys
d = open(sys.argv[1],'rb').read()
d += b'\0' * (-len(d) % 4)
w = ['%08X' % int.from_bytes(d[i:i+4],'little') for i in range(0,len(d),4)]
assert len(w) <= 256, f'{len(w)} words > 256-word instruction memory'
open(sys.argv[2],'w').write('\n'.join(w)+'\n'); print(len(w),'words ->',sys.argv[2])
