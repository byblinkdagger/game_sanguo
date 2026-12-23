"""Original 48-pixel side-view riding sprites, four stride phases."""
from PIL import Image, ImageDraw
for m,c in enumerate(['','be7c3c','eee3c9','494761','c54332']):
 if not m:continue
 for phase,stride in enumerate([0,4,0,-4]):
  im=Image.new('RGBA',(48,36));d=ImageDraw.Draw(im)
  def rect(x,y,w,h,color):d.rectangle((x,y,x+w-1,y+h-1),'#'+color)
  def shape(points,color):d.polygon(points,'#'+color)
  ink='20182a';gold='ffcf61'
  for i,x in enumerate([13,17,29,33]):
   dx=stride if i%2==0 else -stride
   foot=32 if dx>=0 else 30
   for shift,col in [(0,ink),(1,c if i%2 else '69404b')]:
    shape([(x+shift,18),(x+4-shift,18),(x+3+dx-shift,foot),(x+dx+shift,foot)],col)
   rect(x+dx,foot,5,2,ink)
  shape([(15,13),(6,12),(0,21),(8,19),(4,26),(12,22)],ink)
  shape([(10,14),(29,12),(32,4),(36,1),(38,5),(41,2),(41,7),(47,12),(46,17),(37,15),(35,24),(27,26),(11,24),(8,19)],ink)
  shape([(11,15),(29,14),(35,6),(40,7),(45,12),(45,15),(37,13),(33,22),(26,24),(12,22),(10,19)],c)
  rect(39,9,2,2,ink);rect(42,12,1,4,gold);rect(36,12,7,1,'912d3d')
  rect(15,14,14,7,ink);rect(16,14,12,6,'982743');rect(16,19,12,1,gold)
  rect(21,15,2,4,gold);rect(30,15,6,1,gold)
  im.save(f'assets/ride{m}_{phase}.png')
