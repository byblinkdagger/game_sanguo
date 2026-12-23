"""Pixel backgrounds for river battles and mountain passes."""
from PIL import Image,ImageDraw
import random, math
random.seed(184)
R=random.randint
for river in [True,False]:
 im=Image.new('RGB',(400,130));d=ImageDraw.Draw(im)
 def box(x,y,w,h,c):d.rectangle((x,y,x+w-1,y+h-1),'#'+c)
 def poly(points,c):d.polygon(points,'#'+c)
 colors=['382956','57365d','9b4956','d86042','ffa34f','ffd27e'] if river else ['334775','456195','567299','7294b0','8babbf','c2d9dc']
 for y,c in enumerate(colors):box(0,14*y,400,14,c)
 d.ellipse((267,17,301,51),'#ffe7a3' if river else '#e9ffff')
 for _ in range(36):box(R(0,380),R(13,54),R(4,53),1,colors[4])
 for i,c in enumerate(['75425c','452e4d'] if river else ['aec9dc','607997','344567']):
  for x in range(400):
   y=int((56 if river else 40)+i*13+math.sin(x/23+i)*10+math.cos(x/8)*5+R(-1,1))
   box(x,y,1,82,c)
   if not river:box(x,y,1,R(1,4),'edf9ff')
 if river:
  box(0,67,400,63,'462f52')
  for _ in range(260):box(R(0,399),R(68,102),R(2,14),1,random.choice(['774050','cb5554','fc9756']))
  for x,y in [(24,76),(100,73),(185,78),(263,72),(363,82)]:
   box(x,y-44,2,47,'2b223a')
   for i in range(6):box(x-10-i//2,y-38+i*5,20+i,4,'c26847')
   poly([(x-34,y-4),(x+30,y-4),(x+21,y+4),(x-24,y+4)],'251f38')
   for k in range(10):
    a=x+R(-24,17);h=R(5,24)
    poly([(a,y-3),(a+10,y-h),(a+8,y-3)],'f45328');box(a+4,y-7,4,5,'ffcf54')
  for x in range(0,400,22):box(x,86,3,12,'2a172d')
  box(0,88,400,2,'23182e')
  for y in range(94,130,5):
   box(0,y,400,5,'432132');box(0,y+1,400,4,'945048');box(0,y+1,400,1,'d37b53')
   for x in range(R(0,50),400,67):box(x,y,2,5,'502339')
 else:
  for x in range(0,400,7):
   y=R(49,80)
   for j in range(3):
    a=y+j*7;w=6+j*2
    poly([(x,a),(x-w,a+15),(x+w,a+15)],'223454')
    poly([(x,a),(x-w+3,a+11),(x+1,a+8)],'a3d4e4')
  box(0,93,400,37,'8faac8')
  for _ in range(240):box(R(0,399),R(93,123),R(1,13),1,random.choice(['607a9d','d4edf9']))
  for x in [15,88,300,355]:
   box(x,47,2,48,'322940');box(x-1,45,4,3,'ffcf72')
   poly([(x+2,49),(x+24,56),(x+2,70)],'aa3948')
 for x in range(400):box(x,R(116,121),1,16,'211b34')
 im.save('assets/'+('river' if river else 'pass')+'.png')
