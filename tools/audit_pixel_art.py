"""Rebuild the review pass from byte-exact backups. Requires Pillow and NumPy."""
from pathlib import Path
from collections import defaultdict
import csv
import json
import shutil
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
BACK = ROOT / "assets/art_originals"
OUT = ROOT / "docs/pixel_review"
OUT.mkdir(exist_ok=True)
(OUT / ".gdignore").touch()
files = sorted(p for folder in ("maps", "sprites", "tilesets") for p in (ROOT/"assets"/folder).glob("*.png"))
variant = ROOT/"assets/sprites/daffodil_resident.png"
if variant not in files:
    files.append(variant)

def original(p):
    return BACK / p.relative_to(ROOT/"assets")

def family(p):
    return p.parent.name

samples = defaultdict(list)
for p in files:
    src = original(p)
    src.parent.mkdir(parents=True, exist_ok=True)
    if not src.exists():
        shutil.copyfile(p if p != variant else original(ROOT/"assets/sprites/golden_indus_residents.png"), src)
    im = np.asarray(Image.open(src).convert("RGBA"))
    visible = im[im[:,:,3] >= 128,:3]
    samples[family(p)].append(visible[::max(1,len(visible)//16000)])

def palette(colors, count):
    pixels = np.concatenate(colors)
    quant = Image.fromarray(pixels.reshape(-1,1,3)).quantize(count)
    return quant.getpalette()[:count*3]

def palette_image(colors):
    pal = Image.new("P",(1,1))
    pal.putpalette(colors + colors[:3]*((768-len(colors))//3))
    return pal

palettes = {key:palette_image(palette(colors,192 if key=="maps" else 128)) for key,colors in samples.items()}
cast = {"tingen_residents_v2","blackthorn_cast","dockside_residents","daffodil_resident"}

def detect(a):
    # Compare boundary contrast by phase along both axes. Ignore flat/transparent spans.
    profiles = []
    for axis in (0,1):
        d = np.abs(np.diff(a.astype(np.int16),axis=axis)).max(axis=2)
        profiles.append(np.minimum(d,64).mean(axis=1-axis))
    for k in range(8,1,-1):
        phases = [[v[i::k].mean() for i in range(k)] for v in profiles]
        if all(max(v)>2.8*(sum(v)-max(v))/(k-1)+0.5 and max(v)>1.4*sorted(v)[-2] for v in phases):
            return k,[(int(np.argmax(v))+1)%k for v in phases],"detected"
    k = 2 if max(a.shape[:2]) >= 850 else 1
    return k,[0,0],"estimated" if k>1 else "native"

def dominant(values,k,phase):
    if k==1:
        return values
    h,w = values.shape
    top,left = [(-v)%k for v in phase]
    padded = np.pad(values,((top,(-h-top)%k),(left,(-w-left)%k)),mode="edge")
    cells = padded.reshape(padded.shape[0]//k,k,-1,k).transpose(0,2,1,3)
    center = cells[:,:,k//2,k//2]
    best = center.copy()
    count = (cells==center[:,:,None,None]).sum(axis=(2,3))
    for i in range(k):
        for j in range(k):
            v = cells[:,:,i,j]
            n = (cells==v[:,:,None,None]).sum(axis=(2,3))
            best = np.where(n>count,v,best)
            count = np.maximum(n,count)
    return best.repeat(k,0).repeat(k,1)[top:top+h,left:left+w]

rows = []
thumbs = []
residents = []

def remove_edge_blends(idx, lut, k, phase):
    # Examine logical texels. An AA fringe lies between two repeated, contrasting tones.
    top,left = [(-v)%k for v in phase]
    h,w = idx.shape
    padded = np.pad(idx,((top,(-h-top)%k),(left,(-w-left)%k)),mode="edge")
    cell = padded[::k,::k].copy()
    border = np.pad(cell,1,mode="edge")
    north,south = border[:-2,1:-1],border[2:,1:-1]
    west,east = border[1:-1,:-2],border[1:-1,2:]
    colors = lut[:,:3].astype(np.float32)
    center = colors[cell]
    result = cell.copy()
    for first,second,other,opposite in [(west,east,north,south),(north,south,west,east)]:
        gradient = colors[second]-colors[first]
        delta = center-colors[first]
        contrast = (gradient**2).sum(axis=2)
        ratio = (delta*gradient).sum(axis=2)/np.maximum(contrast,1)
        residual = ((delta-ratio[:,:,None]*gradient)**2).sum(axis=2)
        repeated = ((other==first)&(opposite==second))|((other==second)&(opposite==first))
        blend = repeated & (first<256) & (second<256) & (cell<256) & (contrast>1800)
        blend &= (ratio>0.12)&(ratio<0.88)&(residual<65)
        result[blend] = np.where(ratio<0.5,first,second)[blend]
    return result.repeat(k,0).repeat(k,1)[top:top+h,left:left+w]

def clean_texture(p, before):
    a = np.array(before)
    k,phase,method = detect(a)
    rgb = Image.fromarray(a[:,:,:3])
    pal = palettes[family(p)]
    idx = np.asarray(rgb.quantize(palette=pal,dither=Image.Dither.NONE)).astype(np.uint16)
    idx[a[:,:,3]<128] = 256
    idx = dominant(idx,k,phase)
    lut = np.zeros((257,4),np.uint8)
    lut[:256,:3] = np.array(pal.getpalette()).reshape(-1,3)
    lut[:256,3] = 255
    idx = remove_edge_blends(idx,lut,k,phase)
    after = Image.fromarray(lut[idx])
    after.save(p)
    return after, k, phase, method, int(np.unique(idx[idx<256]).size)

for p in files:
    before = Image.open(original(p)).convert("RGBA")
    if p.stem in cast:
        # These sheets are original replacement drawings on a native grid.
        after = Image.open(p).convert("RGBA")
        colors = sum(1 for _, color in after.getcolors(after.width * after.height) if color[3])
        k, phase, method = 1, [0, 0], "redrawn"
    else:
        after, k, phase, method, colors = clean_texture(p, before)
    rows.append([p.relative_to(ROOT).as_posix(),before.width,before.height,k,*phase,method,colors])
    def detail(im,size):
        if max(im.size)>600:
            x,y = im.width//2,im.height//2
            im = im.crop((x-60,y-38,x+60,y+38))
        else:
            im = im.crop((0,0,min(im.width,120),min(im.height,76)))
        im.thumbnail(size,Image.Resampling.NEAREST)
        return im
    thumbs.append((p.stem,detail(before,(120,76)),detail(after,(120,76))))
    if p.stem in cast or p.stem=="golden_indus_residents":
        residents.append((p.stem,before,after))

with (OUT/"audit.csv").open("w",newline="") as f:
    writer = csv.writer(f)
    writer.writerow(["asset","width","height","cell_px","phase_y","phase_x","grid_basis","opaque_indices"])
    writer.writerows(rows)
paths = [p.relative_to(ROOT).as_posix() for p in files]
(ROOT/"data/pixel_art_files.json").write_text(json.dumps(paths,indent=2)+"\n")
sheet = Image.new("RGB",(1056,((len(thumbs)+3)//4)*104+28),"#302c30")
draw = ImageDraw.Draw(sheet)
draw.text((8,5),"Original / cleaned   |   center detail or sprite sample",fill="white")
for i,(name,left,right) in enumerate(thumbs):
    x,y=(i%4)*264+6,(i//4)*104+28
    draw.text((x,y),name,fill="white")
    for j,im in enumerate((left,right)):
        sheet.paste(im,(x+j*126,y+16),im)
sheet.save(OUT/"all_art.png")
sheet = Image.new("RGB",(880, len(residents)*155),"#514943")
draw = ImageDraw.Draw(sheet)
for i,(name,b,a) in enumerate(residents):
    y=i*155
    draw.text((8,y+3),name+"     original / cleaned",fill="white")
    row=46 if name=="daffodil_resident" else 0
    for j,im in enumerate((b,a)):
        cut=im.crop((0,row,144,row+46)).resize((432,138),Image.Resampling.NEAREST)
        sheet.paste(cut,(j*440,y+17),cut)
sheet.save(OUT/"residents.png")
print("Audited",len(files),"textures")
