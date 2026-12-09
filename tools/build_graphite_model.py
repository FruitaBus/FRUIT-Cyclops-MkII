#!/usr/bin/env python3
"""Build an optional physical-mesh/graphite variant of the v0.1.1 SDZ.
Uses only Python stdlib. Source bytes are verified as exact Git blobs.
No writes to the installed game; output is a new SDZ next to this script.
"""
import argparse, hashlib, math, struct, urllib.request, zipfile
from pathlib import Path

BASE = 'https://raw.githubusercontent.com/ZeroK-RTS/Zero-K/master/'
MODEL = ('Objects3d/corgol_512.s3o','be41523b158f68d70f221c2287d913abd56f31d0')
TEXTURE = ('unittextures/corgol1_512.dds','69c1e25d6799442c27efb8316895d0d88c9f31cf')
SCALE = 1.12
AUX = {'turret2','sleeve2','gun2','firepoint2'}

def gitsha(b):
    return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()

def get_asset(spec, local):
    name,sha=spec
    if local:
        raw=Path(local).read_bytes()
    else:
        print('Fetching',name,flush=True)
        with urllib.request.urlopen(BASE+name,timeout=60) as f:
            raw=f.read(2_000_000)
    if gitsha(raw)!=sha:
        raise ValueError(f'Original asset hash mismatch: {name}. Supply the exact verified source file; refusing to guess.')
    return raw

def edit_model(raw):
    b=bytearray(raw)
    if b[:12]!=b'Spring unit\0' or len(b)<52:
        raise ValueError('Not an S3O model')
    def i(o): return struct.unpack_from('<i',b,o)[0]
    def f(o): return struct.unpack_from('<f',b,o)[0]
    def pi(o,v): struct.pack_into('<i',b,o,v)
    def pf(o,v): struct.pack_into('<f',b,o,v)
    def name(o): return bytes(b[o:b.index(0,o)]).decode('ascii')
    if name(i(44))!='corgol1_512.dds' or name(i(48))!='corgol2_512.dds':
        raise ValueError('Unexpected donor texture names')
    seen=set();names=set()
    def walk(o,parent_scale):
        if o in seen or o<52 or o+52>len(raw): raise ValueError('Invalid piece offset')
        seen.add(o);n=name(i(o));names.add(n)
        nc,co,nv,vo,vt,prim,ni,io=struct.unpack_from('<8i',b,o+4)
        if nc<0 or nv<0 or ni<0 or (nv and (vo<52 or vo+32*nv>len(raw))) or (ni and (io<52 or io+4*ni>len(raw))) or (nc and (co<52 or co+4*nc>len(raw))):
            raise ValueError('Invalid piece data')
        # Local pivots scale with parents. Mesh vertices scale with this piece.
        own=parent_scale*(SCALE if n=='body' else 1.035 if n=='turret1' else 1.025 if n=='sleeve1' else 1)
        for off in (40,44,48): pf(o+off,f(o+off)*parent_scale)
        if n in AUX:
            # Retain the named empty nodes for the stock Lua script, remove all draw geometry.
            pi(o+12,0);pi(o+28,0)
        else:
            for j in range(nv):
                for k in (0,4,8):
                    off=vo+32*j+k;pf(off,f(off)*own)
        for j in range(nc): walk(i(co+4*j),own)
    walk(i(36),1)
    required={'base','body','turret1','sleeve1','barrel1','firepoint1',*AUX}
    if not required<=names: raise ValueError('Missing required Cyclops pieces')
    # Header dimensions/midpoint scaled conservatively by the hull scale.
    for o in (16,20,24,28,32): pf(o,f(o)*SCALE)
    # Original normal/reflectivity texture remains in the base game.
    pi(44,len(b));b.extend(b'fruit_mkii_graphite.dds\0')
    return bytes(b),len(names)

def darken_dds(raw):
    b=bytearray(raw)
    if b[:4]!=b'DDS ' or b[84:88]!=b'DXT5': raise ValueError('Expected original BC3/DXT5 DDS')
    h,w=struct.unpack_from('<II',b,12);mips=struct.unpack_from('<I',b,28)[0] or 1
    if (w,h)!=(512,512) or mips!=10: raise ValueError('Unexpected DDS dimensions')
    pos=128;changed=0
    def rgb(c): return ((c>>11&31)*255/31,(c>>5&63)*255/63,(c&31)*255/31)
    def rgb565(r,g,b):
        return (round(r*31/255)<<11)|(round(g*63/255)<<5)|round(b*31/255)
    for _ in range(mips):
        for __ in range(((w+3)//4)*((h+3)//4)):
            if pos+16>len(b): raise ValueError('Truncated DDS')
            a0,a1=b[pos],b[pos+1]
            d=7 if a0>a1 else 5
            vals=[a0,a1]+[((d-j)*a0+j*a1)/d for j in range(1,d)]
            if a0<=a1: vals += [0,255]
            bits=int.from_bytes(b[pos+2:pos+8],'little')
            # Keep all team-color and mixed-alpha blocks byte-for-byte unchanged.
            if all(vals[(bits>>(3*j))&7]==0 for j in range(16)):
                c0,c1=struct.unpack_from('<HH',b,pos+8)
                colors=[rgb(c0),rgb(c1)]
                if all(max(c)-min(c)<=55 for c in colors):
                    def graphite(c):
                        return rgb565(c[0]*.78,c[1]*.81,c[2]*.84)
                    n0,n1=map(graphite,colors)
                    if (n0,n1)!=(c0,c1):
                        struct.pack_into('<HH',b,pos+8,n0,n1);changed+=1
            pos+=16
        w=max(1,w//2);h=max(1,h//2)
    if pos!=len(b) or not changed: raise ValueError('Unexpected DDS payload')
    return bytes(b),changed

def build(source,output,model,texture):
    mesh,np=edit_model(model);skin,nb=darken_dds(texture)
    with zipfile.ZipFile(source) as zin:
        files={n:zin.read(n) for n in zin.namelist() if not n.endswith('/')}
    def replace(name,old,new):
        s=files[name].decode();assert s.count(old)==1,(name,old);files[name]=s.replace(old,new,1).encode()
    replace('gamedata/unitdefs_mod.lua',"u.script='fruit_cyclops_mkii.lua'","u.script='fruit_cyclops_mkii.lua'\nu.objectname='fruit_cyclops_mkii_graphite.s3o'")
    # Permanent model already has enlarged header and collision bounds. Avoid double scaling.
    p='scripts/fruit_cyclops_mkii.lua';s=files[p].decode();start=s.index(' local scale=Spring.UnitScript');end=s.index(' return create()',start)
    s=s[:start]+" Spring.SetUnitRulesParam(unitID,'fruit_mkii_visual_scale',MODEL_SCALE,{allied=true,inlos=true})\n Spring.SetUnitRulesParam(unitID,'fruit_mkii_collision_scaled',1,{allied=true,inlos=true})\n"+s[end:];files[p]=s.encode()
    replace('modinfo.lua',"version='0.1.1'","version='0.1.1-graphite'")
    files['objects3d/fruit_cyclops_mkii_graphite.s3o']=mesh
    files['unittextures/fruit_mkii_graphite.dds']=skin
    with zipfile.ZipFile(output,'x',zipfile.ZIP_DEFLATED) as z:
        for n,b in sorted(files.items()): z.writestr(n,b)
    with zipfile.ZipFile(output) as z: assert z.testzip() is None
    print(f'Built {output}\n{np} original model nodes retained; {nb} graphite BC3 blocks edited; all alpha blocks untouched.')
    print('SHA256:',hashlib.sha256(output.read_bytes()).hexdigest())

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    root=Path(__file__).resolve().parent
    p.add_argument('--model',help='Optional exact upstream corgol_512.s3o file')
    p.add_argument('--texture',help='Optional exact upstream corgol1_512.dds file')
    p.add_argument('--source',type=Path,default=root/'fruit_cyclops_mkii_v011.sdz')
    p.add_argument('--output',type=Path,default=root/'fruit_cyclops_mkii_v011_graphite.sdz')
    a=p.parse_args()
    if a.output.exists(): p.error('Output already exists; move it or specify --output.')
    if not a.source.is_file(): p.error('Base v0.1.1 SDZ missing; extract the complete kit first.')
    build(a.source,a.output,get_asset(MODEL,a.model),get_asset(TEXTURE,a.texture))
