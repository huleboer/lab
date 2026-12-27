#!/usr/bin/env python3
"""make-video.py - turn a course module into a video: slides with a narrator.

  docs/courses/ai/make-video.py docs/courses/ai/16b-operations.md out.mp4
  docs/courses/ai/make-video.py docs/courses/ai/16b-operations.md out.mp4 --slides-only   # look at the slides first

Needs npx (Node), Chrome or Chromium, edge-tts and ffmpeg. The voice is AI_VOICE, as in make-audio.sh. Slides and speech are kept in
~/.cache/ai-course-video/MODULE: run it again after a stop, and it goes on where it was. The text goes to Microsoft's speech service.
"""
import os, re, shutil, subprocess, sys, time
from pathlib import Path
if len(sys.argv)<3: sys.exit(__doc__)
only='--slides-only' in sys.argv
for c in ['npx']+([] if only else ['edge-tts','ffmpeg']):
    if not shutil.which(c): sys.exit(f'{c} is required (edge-tts: uv tool install edge-tts)')
AUDIO=Path(__file__).resolve().parent/'make-audio.sh'
src=Path(sys.argv[1]); out=Path(sys.argv[2]).resolve()
d=Path(os.environ.get('XDG_CACHE_HOME') or Path.home()/'.cache')/'ai-course-video'/src.stem; d.mkdir(parents=True,exist_ok=True)
for p in [*d.glob('slides*'),*d.glob('*.ts')]: p.unlink()   # speech is kept, and reused if the text is the same
voice=os.environ.get('AI_VOICE','en-US-GuyNeural')
secs=[]; cur=[]; code=False
for l in src.read_text().splitlines():
    if re.match(r'\s*((\d+\.|[-*])\s+)?```',l): code=not code
    if not code and re.match(r'#{1,3} ',l) and cur: secs.append(cur); cur=[]
    cur.append(l)
secs.append(cur)
# long sections: split between blocks (blank lines outside code), repeat the heading
def blocks(ls):
    b=[];c=[];code=False
    for l in ls:
        if re.match(r'\s*((\d+\.|[-*])\s+)?```',l): code=not code
        top=re.match(r'(\d+\.|[-*]) ',l)
        if not code and (not l.strip() or top) and c: b.append(c); c=[]
        if l.strip() or code: c.append(l)
    if c: b.append(c)
    return b
def split(b):   # tables: at most 6 rows on a slide
    if b[0].lstrip().startswith('|') and len(b)>8:
        return [b[:2]+b[i:i+6] for i in range(2,len(b),6)]
    return [b]
def weight(b): return sum(max(1,-(-len(re.sub(r'\]\([^)]*\)','',l))//95))*(1.5 if l.lstrip().startswith('|') else 1) for l in b)+.5
slides=[]
for s in secs:
    head,body=s[0],[p for b in blocks(s[1:]) for p in split(b)]
    cur=[];n=0
    for b in body:
        w=weight(b)
        if cur and n+w>12.5: slides.append((head,cur)); cur=[];n=0
        cur.append(b); n+=w
    if cur or not body: slides.append((head,cur))
md=['---\nmarp: true\npaginate: true\nstyle: |\n  section { font-size: 23px; padding: 45px 60px; justify-content: flex-start; }\n  h1 { font-size: 52px; margin-top: 180px; } h2, h3 { font-size: 36px; }\n  table { font-size: 20px; } pre { font-size: 17px; }\n---\n']
def render(b):
    txt=[]
    for i,x in enumerate(b):
        lst=bool(re.match(r'(\d+\.|[-*]) ',x[0])); prev=i and bool(re.match(r'(\d+\.|[-*]) ',b[i-1][0]))
        txt.append(('' if lst and prev else '\n')+'\n'.join(x))
    return '\n'.join(txt)
md.append('\n---\n'.join(h+'\n'+render(b)+'\n' for h,b in slides))
(d/'slides.md').write_text('\n'.join(md))
subprocess.run(['npx','-y','@marp-team/marp-cli','slides.md','--images','png','--image-scale','1.5'],cwd=d,check=True,stdin=subprocess.DEVNULL,capture_output=True)
png=sorted(d.glob('slides.*.png')); assert len(png)==len(slides),(len(png),len(slides))
print(len(slides),'slides',flush=True)
if only: print(d); sys.exit()
def secs_of(f):
    m=re.search(r'Duration: (\d+):(\d+):([\d.]+)',subprocess.run(['ffmpeg','-i',f],capture_output=True,text=True).stderr)
    return int(m[1])*3600+int(m[2])*60+float(m[3])
prev=None; parts=[]
for i,(h,b) in enumerate(slides,1):
    t=d/f'{i:03}.md'; t.write_text(('' if h==prev else h+'.\n\n')+render(b)+'\n'); prev=h
    say=subprocess.run([AUDIO,'--text',t],capture_output=True,text=True,check=True).stdout or 'Next.'
    tx=d/f'{i:03}.txt'; mp=d/f'{i:03}.mp3'
    if not (tx.exists() and tx.read_text()==say and mp.exists() and mp.stat().st_size>1000):
        mp.unlink(missing_ok=True); tx.write_text(say)
        for a in range(12):
            r=subprocess.run(['edge-tts','--voice',voice,'--file',tx,'--write-media',d/'part.mp3'],capture_output=True)
            if r.returncode==0 and (d/'part.mp3').stat().st_size>1000: (d/'part.mp3').rename(mp); break
            time.sleep(15*(a+1))
        else: sys.exit(f'no speech for slide {i}')
        time.sleep(2)
    seg=d/f'{i:03}.ts'
    subprocess.run(['ffmpeg','-v','error','-y','-loop','1','-framerate','10','-i',png[i-1],'-i',d/f'{i:03}.mp3','-af','apad','-t',f'{secs_of(mp)+0.7:.2f}','-c:v','libx264','-tune','stillimage','-crf','22','-pix_fmt','yuv420p','-c:a','aac','-b:a','96k','-ar','44100',seg],check=True)
    parts.append(seg)
(d/'list.txt').write_text(''.join(f"file '{p}'\n" for p in parts))
subprocess.run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i',d/'list.txt','-c','copy','-movflags','+faststart',out],check=True)
print(out,out.stat().st_size//1024,'KB')
