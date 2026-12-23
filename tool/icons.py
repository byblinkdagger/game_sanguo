from ctypes import CDLL,c_void_p
from pathlib import Path
r=CDLL("librsvg-2.so.2")
r.rsvg_handle_new_from_file.restype=r.rsvg_handle_get_pixbuf.restype=c_void_p
for file in Path('art').glob('*.svg'):
 h=r.rsvg_handle_new_from_file(bytes(file),None)
 p=r.rsvg_handle_get_pixbuf(c_void_p(h))
 assert r.gdk_pixbuf_save(c_void_p(p),bytes(Path('assets')/(file.stem+'.png')),b'png',None,None)
