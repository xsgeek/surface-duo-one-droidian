#!/usr/bin/env python3
# put-in-boot-image.py <boot image> <Image.gz> <new boot image>
# Takes a boot image that already starts your Duo and changes only the kernel in it: ramdisk, device tree and command line stay.
# Writes a new file, touches no phone. It first packs the old kernel again and stops unless that gives the old image, byte for byte.
import struct,zlib,hashlib,sys,re
old=open(sys.argv[1],'rb').read(); new=open(sys.argv[2],'rb').read()
assert old[:8]==b'ANDROID!'
ks,ka,rs,ra,ss,sa,ta,pg,hv,osv=struct.unpack('<10I',old[8:48]); print('kernel',ks,'ramdisk',rs,'second',ss,'page',pg,'header v',hv)
f=lambda n:(n+pg-1)//pg*pg
assert hv==2
rdtbo,rdoff,hs,dts,dta=struct.unpack('<IQIIQ',old[1632:1660]); print('recovery dtbo',rdtbo,'header size',hs,'dtb',dts); assert rdtbo==0 and ss==0
k=old[pg:pg+ks]; o1=pg+f(ks); rd=old[o1:o1+rs]; o2=o1+f(rs); dt=old[o2:o2+dts]; print('end',o2+f(dts),'file',len(old))
def un(b):
    d=zlib.decompressobj(31); r=d.decompress(b); return r,d.unused_data
u,tail=un(k); nu,nt=un(new); assert not nt
b=lambda r:re.search(rb'Linux version [^\n\0]*',r).group(0).decode()
print('old:',len(u),b(u)); print('new:',len(nu),b(nu)); print('after old kernel:',len(tail),'bytes')
nk=new+tail
# mkbootimg id: sha1 over each part and its length
def ident(kern):
    h=hashlib.sha1()
    for p in (kern,rd,b'',b'',dt): h.update(p); h.update(struct.pack('<I',len(p)))
    return h.digest()
same=ident(k)==old[576:596]; print('id formula reproduces the old image:',same)
hd=bytearray(old[:pg]); struct.pack_into('<I',hd,8,len(nk)); 
if same: hd[576:596]=ident(nk)
pad=lambda x:x+b'\0'*(f(len(x))-len(x))
# control: the same packing with the old kernel must give the old image
c=bytes(old[:pg])+pad(k)+pad(rd)+pad(dt)
if not same or c!=old[:len(c)] or old[len(c):].strip(b'\0'): sys.exit('this image is packed in a way I do not know: nothing written')
out=bytes(hd)+pad(nk)+pad(rd)+pad(dt); open(sys.argv[3],'wb').write(out); print('written',len(out),hashlib.sha256(out).hexdigest())
print('header bytes changed:',sum(x!=y for x,y in zip(hd,old[:pg])))
