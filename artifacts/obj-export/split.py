from pathlib import Path
import json,re,shutil
p=Path(__file__).parent
out=p.parents[1]/'assets/blender/arsenal'
items=json.loads((p/'selection.json').read_text('utf8'))
mats={}
for line in (p/'arsenal.mtl').read_text('utf8').splitlines():
 if line.startswith('newmtl '): mat=line.split()[1];mats[mat]=[]
 if mats:mats[mat].append(line)
paths=[]
for it in items:
 folder=('attachments/'+it['slot'] if 'slot' in it else 'weapons/'+it['category'].lower().replace(' ','_'))
 path=out/folder/(it['id']+'.obj')
 path.parent.mkdir(parents=True,exist_ok=True)
 paths.append(path)
 it.update(file=path.relative_to(out).as_posix(),groups=0,vertices=0,faces=0)
 path.write_text('mtllib '+path.with_suffix('.mtl').name+'\n')
 path.with_suffix('.mtl').write_text('')
total=[0]*3
f=None
for line in (p/'arsenal.obj').open():
 if line.startswith('g '):
  if f:f.close()
  match=re.match(r'(?i)g CG(\d+)X(\d+)X(.*)',line)
  i=int(match[1])-1
  it=items[i]
  delta=total[0]-it['vertices']
  assert total[0]==total[1]==total[2],total
  f=paths[i].open('a',newline='\n')
  it['groups']+=1
  line='o '+match[2]+'_'+match[3]+'\n'
 elif line.startswith('v '):total[0]+=1;it['vertices']+=1
 elif line.startswith('vt '):total[1]+=1
 elif line.startswith('vn '):total[2]+=1
 elif line.startswith('usemtl '):
  with paths[i].with_suffix('.mtl').open('a') as m:
   for s in mats[line.split()[1]]:
    if 'map_' in s:
     tex=Path(s.split()[-1]).name
     shutil.copyfile(p/tex,paths[i].parent/tex)
     s=s.rsplit(' ',1)[0]+' '+tex
    print(s,file=m)
 elif line.startswith('f '):
  it['faces']+=1
  vals=[int(x)-delta for x in line[2:].replace('/',' ').split()]
  assert len(vals)==9 and min(vals)>0 and max(vals)<=it['vertices'],line
  line='f %d/%d/%d %d/%d/%d %d/%d/%d\n'%tuple(vals)
 else:continue
 f.write(line)
f.close()
print(total,sum(t['faces'] for t in items))
print([(t['id'],t['groups'],t['parts']) for t in items if t['groups']!=t['parts'] or not t['faces']])
(out/'index.json').write_text(json.dumps(items,indent=2,ensure_ascii=False),encoding='utf8')
