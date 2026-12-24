import struct,sys
src,dst=sys.argv[1:3]; b=bytearray(open(src,'rb').read())
pe=struct.unpack_from('<I',b,0x3C)[0]; opt=pe+24; assert struct.unpack_from('<H',b,opt)[0]==0x20b
ent=opt+112+4*8; off,size=struct.unpack_from('<II',b,ent)
if off and off+size>=len(b)-8: b=b[:off]
struct.pack_into('<II',b,ent,0,0); open(dst,'wb').write(b); print('stripped',off,size,len(b))
