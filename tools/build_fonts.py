"""Compile Latin/Ukrainian bitmap font atlases for portable CLI builds.

Glyphs are rendered at twice their size in the game and drawn at scale WP_TXT (.5), so text stays sharp in large windows.
"""
from pathlib import Path
import json, math
from PIL import Image, ImageDraw, ImageFont
root=Path(__file__).resolve().parents[1]
for name,pixels,ttf in [('fnt_ui',36,'arial.ttf'),('fnt_heading',64,'georgiab.ttf'),('fnt_title',140,'georgiab.ttf')]:
    path=root/'fonts'/name/(name+'.yy')
    data=json.loads(path.read_text(encoding='utf-8'))
    font=ImageFont.truetype('C:/Windows/Fonts/'+ttf,pixels)
    ascent,descent=font.getmetrics();line=ascent+descent+2
    W=1960 if name=='fnt_title' else 1024
    codes=list(range(32,127))+[171,187,215]+list(range(1024,1120))+[1168,1169]+list(range(8211,8218))+[8226,8230,9647]
    if name=='fnt_title':codes=[c for c in codes if c<127 or c in(1028,1030,1031,1108,1110,1111,1168,1169,8217) or 1040<=c<1104]
    atlas=Image.new('RGBA',(W,2048));draw=ImageDraw.Draw(atlas)
    glyphs={};x=y=2
    for code in codes:
        char=chr(code);left,top,right,bottom=font.getbbox(char,anchor='ls')
        width=max(1,math.ceil(right-left));advance=round(font.getlength(char))
        if x+width+2>W:x=2;y+=line+2
        draw.text((x-left,y+ascent),char,font=font,fill=(255,255,255,255),anchor='ls')
        glyphs[str(code)]={'character':code,'h':line,'offset':left,'shift':advance,'w':width,'x':x,'y':y}
        x+=width+3
    finalheight=math.ceil((y+line+2)/4)*4
    assert finalheight<=1960,name
    atlas.crop((0,0,W,finalheight)).save(path.with_suffix('.png'))
    data.update(glyphs=glyphs,kerningPairs=[],ascender=ascent,ascenderOffset=0,lineHeight=line,size=pixels*.75,regenerateBitmap=False,canGenerateBitmap=True,applyKerning=0,styleName='Bold' if 'b.' in ttf else 'Regular')
    runs=[]
    for c in sorted(codes):
        if runs and runs[-1]['upper']==c-1:runs[-1]['upper']=c
        else:runs.append({'lower':c,'upper':c})
    data['ranges']=runs
    path.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf-8',newline='\n')
    print(name,len(glyphs),'glyphs',W,finalheight)
