"""Draw original scenery and units at their native pixel resolution."""
from PIL import Image,ImageDraw
import random,math
random.seed(7)
R=random.randint
def box(x,y,w,h,c):
 d.rectangle((x,y,x+w-1,y+h-1),'#'+c)
def poly(points,c):d.polygon(points,'#'+c)
ink='241e35'
gold='ffc664'
for i,col in enumerate('347b99 17805c a94132 80aacc 5a428b 274c90 d64b35 af3151 54817e d49629 944452 634b85 bb2340 df6495 414aaf 4f978d 6b378a ac5e32 ce9935 bdbfe6 238e80'.split()):
 im=Image.new('RGBA',(36,36));d=ImageDraw.Draw(im)
 # Cloak, boots and scale mail
 poly([(10,18),(3,20),(0,30),(14,29)],ink)
 poly([(10,19),(4,21),(2,28),(14,27)],col)
 for x in (9,19):
  box(x,28,7,6,ink);box(x+1,31,4,1,'915042')
 box(9,18,17,12,ink);box(10,19,15,10,col)
 for x in range(11,24,4):box(x,27,2,2,gold)
 box(10,24,15,2,ink);box(16,24,4,2,gold)
 # hair, face, headdress
 box(8,7,19,13,ink);box(10,5,15,16,ink)
 box(13,11,13,7,'d98050');box(15,12,11,5,'ffcf8d')
 box(18,13,2,3,ink);box(24,13,2,3,ink);box(17,12,3,1,ink)
 if i in (0,1,2,4,8,10,11):
  box(16,18,9,3,ink);box(19,17,5,1,ink);box(18,21,5,[2,7,3,0,4,0,0,0,4,0,4,4][i],ink)
 box(8,9,19,3,col);box(10,9,14,1,gold)
 box(21,9,2,3,gold)
 if i in (1,8,9):
  box(10,4,15,5,col);box(12,3,10,2,col);box(6,10,4,5,col)
 elif i in (0,4,7):
  box(14,1,7,6,ink);box(15,2,5,4,gold);box(17,2,1,3,col)
 else:
  box(10,6,15,3,col);box(15,3,4,4,gold);box(8,1,10,3,'e63936');box(5,3,5,3,'ad263d')
 box(8,19,7,5,ink);box(9,19,5,3,gold);box(10,20,4,2,col)
 box(27,10,2,22,'69363a')
 if i in (8,15):
  for j in range(3):box(24+j*3,5+j%2*2,3,12,'fff1ce')
 elif i in (1,2,3,5,6,9,11,12,14,19,20):
  poly([(28,1),(32,10),(28,14),(25,10)],ink)
  poly([(28,3),(31,10),(28,12),(26,10)],'bcf4eb')
  if i==1:box(30,6,3,7,'bce3da')
  box(25,14,6,2,'f34532')
 else:
  box(26,5,4,16,ink);box(27,6,2,14,'e0ffff');box(24,20,8,2,gold)
 box(25,22,6,5,ink);box(26,23,4,3,'ffbc72')
 if i in (12,19):
  for k in range(8):
   box(13-k,5-k//2,2,2,'ff483b');box(21+k,5-k//2,2,2,'ff483b')
  box(23,8,3,5,gold);box(31,8,3,5,gold)
 if i in (13,15):
  box(8,1,11,5,ink);box(5,8,6,14,ink);box(8,7,4,4,'ff88ad')
 if i in (17,18):
  box(16,18,8,5,'ffedd7');box(18,22,4,3,'eee3bf')
 if i==18:
  for k in range(18):box(30+int(4*math.sin(k/17*math.pi)),6+k,2,2,gold)
 im.save(f'assets/u{i}.png')
for n,sky in enumerate([['546598','f48a70','ffd282'],['346b97','6dc4c6','ffde97'],['262149','855781','e89e89']]):
 im=Image.new('RGB',(400,130));d=ImageDraw.Draw(im)
 for y in range(85):
  a=min(y//40,1);t=min(1,y%40/40) if y<80 else 1
  box(0,y,400,1,''.join('%02x'%int(int(sky[a][j:j+2],16)*(1-t)+int(sky[a+1][j:j+2],16)*t) for j in [0,2,4]))
 d.ellipse((175,22,211,58),'#fff4bb')
 for _ in range(42):box(R(0,390),R(23,62),R(5,44),1,sky[2])
 for k,c in enumerate(['a46976','655274','39395b']):
  for x in range(400):
   y=int(55+k*13+11*math.sin(x/22+k)+5*math.sin(x/8)+R(-1,1))
   box(x,y,1,90,c)
 for x in range(0,400,6):box(x,75,4,6,'33304c')
 box(0,79,400,12,'33304c')
 for x in [30,64,277,309,362]:
  for j in range(3 if x in [64,309] else 1):
   y=68-j*12;w=21-j*3
   box(x-w+7,y,2*w-14,12,'322941')
   for a in range(x-w+9,x+w-8,5):box(a,y+3,2,4,gold)
   poly([(x-w,y-6),(x-w+6,y-4),(x,y-12),(x+w-6,y-4),(x+w,y-6),(x+w-4,y),(x-w+4,y)],'25263e')
  box(x,y-16,1,7,'25263e')
 for x in [12,90,255,340,390]:
  box(x,58,2,39,ink);box(x+2,59,13,21,'9e3038');box(x+3,60,11,2,gold);box(x+7,65,3,9,gold)
 box(0,90,400,40,'845051');box(0,93,400,19,'bd7456');box(0,112,400,18,'54364a')
 for _ in range(650):box(R(0,399),R(92,120),R(1,7),1,random.choice(['955454','d88e61','733e49']))
 for x in range(400):
  y=R(115,123);box(x,y,1,20,ink);box(x,y,1,3,'52334a')
 im.save(f'assets/field{n}.png')
for i,c in enumerate(['bf7241','ffc063','fff3d6','514260','c74b36']):
 im=Image.new('RGBA',(36,36));d=ImageDraw.Draw(im)
 poly([(2,21),(4,15),(17,14),(22,5),(26,3),(28,7),(34,12),(32,17),(26,16),(24,24),(26,32),(21,32),(18,25),(11,25),(8,32),(4,32),(6,21)],ink)
 box(6,16,16,8,c);box(18,12,6,10,c);box(21,8,6,7,c);box(25,11,7,4,c)
 box(25,9,2,2,ink);box(28,12,1,3,gold);box(11,15,7,5,'9d2d39');box(11,19,7,1,gold)
 for x in [7,21]:box(x,24,2,6,c)
 im.save(f'assets/h{i}.png')
# Moonlit watchtower
im=Image.new('RGB',(400,130));d=ImageDraw.Draw(im)
for y,c in enumerate(['191d46','252a5c','2b356c','36477f','475994','5571a2','7395bb','b9bfcc']):
 box(0,y*12,400,12,c)
for _ in range(90):box(R(0,399),R(0,64),1,1,'bfe2f4')
d.ellipse((178,26,222,70),'#fff2bc')
for x in range(400):
 y=int(70+7*math.sin(x/14)+8*math.cos(x/24)+R(-2,2))
 box(x,y,1,50,'36416a')
for x in range(0,400,16):
 box(x,74,4,20,'281f3c');box(x-1,73,6,2,'dda261')
box(0,78,400,3,'302745')
for x in [20,105,295,380]:
 box(x-8,0,16,96,'231a30');box(x-6,0,10,93,'6f2f44');box(x-6,0,2,93,'ac4950')
 for y in [15,84,90]:
  box(x-10,y,20,4,'241e35');box(x-10,y,20,1,gold)
 for k in range(5):box(x-31+5*k,k*3,62-k*10,4,'342138')
for x in [54,145,255,346]:
 box(x,0,1,34,ink);box(x-5,29,11,18,ink);box(x-7,32,15,12,'ce4735');box(x-4,32,9,12,'ff9131')
 box(x-2,32,5,12,'ffdc73');box(x,47,1,6,'da573c')
box(0,0,400,8,'1f162c');box(0,8,400,1,'e39a52')
for y in range(94,130,6):
 box(0,y,400,6,'231b31')
 for x in range(-(y%4)*12,400,44):
  box(x,y,43,5,random.choice(['4c3c54','594457','524055']));box(x,y,43,1,'8a6571')
box(0,117,400,13,ink);box(0,117,400,1,'c98c58')
im.save('assets/tower.png')
