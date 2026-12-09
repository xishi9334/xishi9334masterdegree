"""Render the known simple SVG primitives used by this package with Pillow.

This renderer is deliberately limited to the three authored diagrams, not arbitrary SVG.
It does not modify existing images. The SVG files remain the authoritative diagrams.
"""
from pathlib import Path
import math
import xml.etree.ElementTree as ET
from PIL import Image, ImageDraw, ImageFont

ROOT=Path(__file__).resolve().parent
NS='{http://www.w3.org/2000/svg}'
FONT=Path('C:/Windows/Fonts/msyh.ttc')
BOLD=Path('C:/Windows/Fonts/msyhbd.ttc')


def render(path):
    tree=ET.parse(path).getroot()
    scale=1.5
    w,h=int(tree.attrib['width']),int(tree.attrib['height'])
    im=Image.new('RGB',(round(w*scale),round(h*scale)),'white')
    draw=ImageDraw.Draw(im)
    def pt(x,y): return (round(float(x)*scale),round(float(y)*scale))
    def points(seq): return [pt(x,y) for x,y in seq]
    for el in tree:
        tag=el.tag.removeprefix(NS)
        a=el.attrib
        if tag in ('defs','style'):
            continue
        fill=a.get('fill','#163047')
        stroke=a.get('stroke')
        width=max(1,round(float(a.get('stroke-width','1'))*scale))
        if tag=='rect':
            x,y=float(a.get('x',0)),float(a.get('y',0))
            area=(*pt(x,y),*pt(x+float(a['width']),y+float(a['height'])))
            draw.rounded_rectangle(area,radius=round(float(a.get('rx',0))*scale),fill=fill,outline=stroke,width=width)
        elif tag=='circle':
            x,y,r=(float(a[k]) for k in ('cx','cy','r'))
            draw.ellipse((*pt(x-r,y-r),*pt(x+r,y+r)),fill=fill,outline=stroke,width=width)
        elif tag=='text':
            cls=a.get('class','')
            size=27 if cls=='title' else 15 if cls=='small' else 19 if cls=='label' else 17
            font=ImageFont.truetype(str(BOLD if cls in ('title','label') else FONT),round(size*scale))
            draw.text(pt(a['x'],a['y']),el.text or '',font=font,fill='#163047',anchor='ls')
        elif tag=='polyline':
            ps=[tuple(map(float,p.split(','))) for p in a['points'].split()]
            draw.line(points(ps),fill=stroke,width=width)
            if 'marker-end' in a:
                (x0,y0),(x,y)=ps[-2:]
                theta=math.atan2(y-y0,x-x0)
                length,half=12,5
                polygon=[(x,y),(x-length*math.cos(theta)+half*math.sin(theta),y-length*math.sin(theta)-half*math.cos(theta)),
                         (x-length*math.cos(theta)-half*math.sin(theta),y-length*math.sin(theta)+half*math.cos(theta))]
                draw.polygon(points(polygon),fill=stroke)
        elif tag=='path':
            # Two explicit rope paths authored in diagram 2.
            if a['d']=='M90 275 H335 A60 60 0 0 1 395 335 V580':
                draw.line(points([(90,275),(335,275)]),fill=stroke,width=width)
                draw.arc((*pt(275,275),*pt(395,395)),270,360,fill=stroke,width=width)
                draw.line(points([(395,335),(395,580)]),fill=stroke,width=width)
            elif a['d']=='M1010 215 V395 A55 55 0 0 0 1120 395 V215':
                draw.line(points([(1010,215),(1010,395)]),fill=stroke,width=width)
                draw.arc((*pt(1010,340),*pt(1120,450)),0,180,fill=stroke,width=width)
                draw.line(points([(1120,395),(1120,215)]),fill=stroke,width=width)
            else:
                raise ValueError(f'Unsupported SVG path: {a["d"]}')
        else:
            raise ValueError(f'Unsupported SVG element: {tag}')
    dest=path.with_suffix('.png')
    im.save(dest)
    print(f'{dest.name}: {im.size}')


for path in sorted(ROOT.glob('0[123]_*.svg')):
    render(path)
