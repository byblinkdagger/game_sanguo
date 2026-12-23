"""24px general weapon icons in roster order."""
from PIL import Image, ImageDraw
for i,accent in enumerate('7ce5cc 6def9c ff805e 77ddff b4acff bf91ea ffce61 ef7051 e7f6ff fa5e56 ff92bf 75beff b09bff ffca6c ff692a ffc954 72cafe 74ebc8'.split()):
 im=Image.new('RGBA',(24,24));d=ImageDraw.Draw(im)
 gold='#ffc35a';light='#fff5dc';a='#'+accent;wood='#af6546'
 def line(coords,c,w=1):d.line(coords,c,w)
 if i==10:
  for x in [2,9]:
   d.ellipse((x,5,x+12,17),outline=a,width=2);line((x+3,5,x+9,5),light);line((x+4,17,x+8,17),gold,2)
 elif i==8:
  line((3,21,15,9),gold,2)
  for x,y in [(5,3),(10,1),(15,1),(19,4),(22,9),(21,14)]:
   line((9,15,x,y),light,3);line((9,15,x,y), '#8cb6c8')
 elif i==12:
  for x in range(4,21,3):line((x,4,x,19),gold,2)
  for y in [7,16]:line((3,y,21,y),wood,2)
  for x in range(4,21,3):line((x,10,x,13),a)
 elif i==15:
  line((4,4,13,4,20,11,20,20),gold,2);line((4,4,20,20),light)
  line((3,21,21,3),a,2);line((16,3,21,3,21,8),light,2)
 elif i in [0,4,7,13]:
  for k in ([-3,3] if i==0 else [0]):
   line((2+k,20,10+k,12),wood,2)
   line((8+k,14,20+k,2),a,3 if i!=7 else 5)
   line((9+k,14,21+k,2),light)
   line((5+k,11,11+k,17),gold,2)
   if i==13:line((9,11,11,13,14,11),gold)
 else:
  line((2,22,19,5),wood,2);line((7,16,16,7),gold)
  if i in [1,5,11]:
   d.polygon([(11,11),(11,7),(22,1),(21,8),(15,14)],a)
   line((22,2,21,8,15,14),light,2)
   if i==11:line((16,7,9,4,10,9),gold,2)
  elif i==14:
   line((9,15,21,3),a,4)
   for x in range(10,22,3):line((x-1,23-x,x+2,26-x),gold,2)
  else:
   d.polygon([(13,9),(16,5),(22,2),(19,8),(15,11)],a)
   line((14,10,22,2),light)
   if i in [9,17,6]:line((10,5,11,11,17,14,21,13),a,2)
   if i in [2,16]:line((14,10,9,9,13,13,10,16),a,2)
   if i==3:line((14,10,10,5,7,8),a,2)
  line((11,10,15,14),gold,2)
 im.save(f'assets/arm{i}.png')
