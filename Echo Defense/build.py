"""Build the self-contained Roblox Studio place and embed its ForgeGUI cover art."""
import base64
import math
import random
from pathlib import Path
import xml.etree.ElementTree as ET

from PIL import Image, ImageEnhance, ImageOps

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
rng = random.Random(1357)
doc = ET.Element("roblox", version="4")


def prop(item, kind, name, value):
    node = ET.SubElement(item.find("Properties"), kind, name=name)
    node.text = str(value)
    return node


def item(parent, kind, name):
    node = ET.SubElement(parent, "Item", {"class": kind})
    ET.SubElement(node, "Properties")
    prop(node, "string", "Name", name)
    return node


def fields(node, **values):
    for name, value in values.items():
        ET.SubElement(node, name).text = str(value)


def vector(node, name, xyz):
    fields(prop(node, "Vector3", name, ""), **dict(zip("XYZ", xyz)))


def frame(node, name, xyz, yaw=0, tilt=0, camera=False):
    c, s, a, b = math.cos(yaw), math.sin(yaw), math.cos(tilt), math.sin(tilt)
    matrix = [c, -s*b, s*a, 0, a, b, -s, -c*b, c*a] if camera else [c*a,-c*b,s,b,a,0,-s*a,s*b,c]
    values = dict(zip("XYZ", xyz))
    values.update({f"R{i//3}{i%3}": round(v, 7) for i, v in enumerate(matrix)})
    fields(prop(node, "CoordinateFrame", name, ""), **values)


def color_prop(node, name, color):
    fields(prop(node, "Color3", name, ""), **{k:int(color[i:i+2],16)/255 for k,i in zip("RGB",(0,2,4))})


def stone(parent, name, xyz, size, color, material=816, yaw=0, tilt=0, klass="Part"):
    obj = item(parent, klass, name)
    frame(obj, "CFrame", xyz, yaw, tilt)
    vector(obj, "size", size)
    prop(obj, "Color3uint8", "Color3uint8", int("ff"+color, 16))
    prop(obj, "token", "Material", material)
    prop(obj, "bool", "Anchored", "true")
    prop(obj, "token", "TopSurface", 0)
    prop(obj, "token", "BottomSurface", 0)
    return obj


world = item(doc, "Workspace", "Workspace")
prop(world, "bool", "StreamingEnabled", "false")
camera = item(world, "Camera", "Camera")
camera.set("referent", "Camera1")
prop(world, "Ref", "CurrentCamera", "Camera1")
frame(camera, "CFrame", (0, 89, 58), tilt=math.atan2(89,58), camera=True)
frame(camera, "Focus", (0,0,0))
arena = item(world, "Model", "Ossuary Causeway")
terrain = item(arena, "Folder", "Floating ruins")
path = [(-53,12),(-31,12),(-21,5),(-8,5),(0,-9),(12,-12),(20,-8),(26,1),(51,1)]
pads = [(-35,3),(-23,16),(-16,-4),(-5,15),(4,1),(5,-21),(19,-19),(19,5),(32,-8),(39,10)]
nodes = item(arena, "Folder", "Route")
for i,(x,z) in enumerate(path,1):
    n=stone(nodes,str(i),(x,1,z),(.1,.1,.1),"FFFFFF")
    prop(n,"float","Transparency",1)
    prop(n,"bool","CanCollide","false")

# Overlapping basalt columns form the two outcrops and their central island.
for gx in range(-9,10):
    for gz in range(-5,6):
        x,z=gx*5.9,gz*5.0+(gx%2)*2.2
        d=min(((x-cx)/rx)**2+((z-cz)/rz)**2 for cx,cz,rx,rz in
              [(0,-2,39,27),(-49,12,12,12),(46,2,15,14),(-30,8,15,15)])
        if d>1+rng.uniform(-.08,.08): continue
        top=rng.uniform(-2.7,-1.4)
        depth=rng.uniform(6,14)+(1-min(1,d))*6
        angle=rng.uniform(-.15,.15)
        stone(terrain,"Basalt",(x,top-depth/2,z),(6.9,depth,6.1),rng.choice(["30354C","3D4057","424759","434757","373B50"]),yaw=angle)
        stone(terrain,"Stone cap",(x,top-.18,z),(7,.48,6.2),rng.choice(["576171","566776","50616B","535E70"]),yaw=angle)

road=item(arena,"Folder","Processional way")
for (x,z),(xx,zz) in zip(path,path[1:]):
    dx,dz=xx-x,zz-z
    length=math.hypot(dx,dz)
    angle=math.atan2(dx,dz)
    count=math.ceil(length/4)
    stone(road,"Bridge foundation",((x+xx)/2,-.65,(z+zz)/2),(7.7,2.3,length+1.4),"474454",yaw=angle)
    for j in range(count):
        t=(j+.5)/count
        stone(road,"Pilgrim slab",(x+t*dx,.47,z+t*dz),(6.7,.45,length/count-.07),rng.choice(["BBA78C","C7B296","BCA990","C1AC95"]),512,yaw=angle)
    for side in (-1,1):
        stone(road,"Bronze edge",((x+xx)/2+side*3.5*dz/length,.56,(z+zz)/2-side*3.5*dx/length),(.2,.38,length),"A88665",1088,yaw=angle)
    # Worn flagstones and paired chevrons mark the direction of travel.
    for j in range(count):
        t=(j+.5)/count
        shift=(-1 if j%2 else 1)*.8
        stone(road,"Flagstone joint",(x+t*dx+shift*dz/length,.702,z+t*dz-shift*dx/length),(.055,.025,length/count-.14),"988E83",512,yaw=angle)
    if length>12:
        for side in (-1,1):
            stone(road,"Wayfinding brass",((x+xx)/2+side*.39*dz/length,.713,(z+zz)/2-side*.39*dx/length),(.18,.04,1.25),"85694D",1088,yaw=angle-side*.66)

mounts=item(arena,"Folder","Mounts")
for i,(x,z) in enumerate(pads,1):
    stone(terrain,"Mount footing",(x,-.9,z),(6.6,3.1,6.6),"424359")
    stone(terrain,"Brass lip",(x,.71,z),(6.4,.22,6.4),"BA9466",1088)
    stone(mounts,str(i),(x,.98,z),(5.95,.38,5.95),"5B6671")
    for sign in (-1,1):
        stone(terrain,"Ward inlay",(x+sign*2.37,1.19,z),(.12,.06,4.8),"8CDAD1",288)

def crystal(x,y,z,scale,color):
    for offset,height,lean in [(-.42,1.7,.34),(0,2.7,-.12),(.53,1.25,-.42)]:
        stone(terrain,"Aether shard",(x+offset*scale,y+height*scale/2,z),(.47*scale,height*scale,.53*scale),color,288,.6,lean)

for x,z in [(-53,12),(51,1)]:
    accent="E98E62" if x<0 else "B58AFF"
    for offset in (-4.5,4.5):
        stone(terrain,"Gate plinth",(x,0,z+offset),(4.4,2.1,4.4),"484251")
        stone(terrain,"Gate pier",(x,4,z+offset),(2.7,7,2.8),"4D465B",tilt=offset*.025)
        stone(terrain,"Gate rune",(x+.04,4,z+offset+1.42),(.42,4.9,.18),accent,288)
    stone(terrain,"Gate lintel",(x,8,z),(3.2,1.65,11.4),"575167")
    crystal(x,8.8,z,1.35,accent)
for x,z in [(-39,17),(-28,-7),(-12,-17),(2,23),(14,-24),(31,10),(45,-6),(-49,4)]:
    stone(terrain,"Lantern plinth",(x,-.3,z),(2.05,2.5,2.05),"454755")
    stone(terrain,"Lantern stem",(x,2,z),(.47,2.7,.47),"725646",1088)
    stone(terrain,"Lantern",(x,3.47,z),(1.1,1.35,1.1),"FFCC78",288)
    stone(terrain,"Lantern hood",(x,4.24,z),(1.6,.3,1.6),"805F47",1088)
for x,z in [(-27,-13),(-18,21),(11,19),(28,-16),(-44,20),(44,13)]:
    crystal(x,-1.4,z,1.6,"72DAD9")

# A luminous spring and the broken arcade give the centre a visible landmark.
def disc(parent,name,x,y,z,width,depth,height,color,material):
    obj=stone(parent,name,(x,y,z),(height,depth,width),color,material,tilt=math.pi/2)
    prop(obj,"token","shape",2)
    return obj

for x,z,w,d in [(-11,-15,14,8),(-17,-13,8,5.4),(-7,-16,7,5)]:
    disc(terrain,"Spring rim",x,-.72,z,w+1.1,d+1,.68,"477278",816)
    disc(terrain,"Moonjade spring",x,-.32,z,w,d,.26,"398B91",272)
for x,z in [(-15,-14),(-10,-16.5),(-7,-14.9),(-12,-13)]:
    disc(terrain,"Reflected light",x,-.17,z,1.25,.18,.08,"90D4D2",288)
for x,z,height in [(-24,-17,5),(-19,-20,6.2),(-14,-22,3.4),(22,16,3.6),(28,14,2.5)]:
    stone(terrain,"Abbey footing",(x,-.3,z),(3.1,2.2,3.1),"525469",yaw=.24)
    stone(terrain,"Abbey shaft",(x,height/2+.7,z),(1.7,height,1.7),"626272",yaw=.24)
    stone(terrain,"Capital",(x,height+.9,z),(2.55,.65,2.55),"82786F",yaw=.24)
    stone(terrain,"Copper trim",(x,height+.52,z),(2.1,.15,2.1),"B68F67",1088,yaw=.24)
stone(terrain,"Broken arch",(-22.3,6.3,-18.3),(4.7,1.05,1.9),"6F6D79",yaw=.52,tilt=.17)
for x,z in [(-34,22),(-29,23),(-23,24),(7,-26),(12,-25),(17,-24)]:
    stone(terrain,"Low parapet",(x,.05,z),(5.2,2.8,1.5),"54566D",yaw=-.16)
    stone(terrain,"Parapet coping",(x,1.54,z),(5.45,.35,1.8),"857C79",yaw=-.16)
    stone(terrain,"Merlon",(x,2.08,z),(1.8,.82,1.52),"66667B",yaw=-.16)
for x,z in [(-46,17),(-33,-5),(-19,22),(-3,-22),(15,15),(30,-13),(40,13)]:
    for j in range(4):
        stone(terrain,"Chipped limestone",(x+rng.uniform(-2,2),-.55,z+rng.uniform(-1,1)),(rng.uniform(.55,1.8),rng.uniform(.6,1.5),rng.uniform(.6,1.6)),"78818A",816,yaw=rng.random(),tilt=rng.uniform(-.4,.4))
for i in range(55):
    x,z=rng.uniform(-145,145),rng.uniform(-120,70)
    if abs(x)<61 and abs(z)<33: continue
    stone(terrain,"Distant spire",(x,-19,z),(rng.uniform(3,9),rng.uniform(9,26),rng.uniform(4,10)),rng.choice(["393952","414259","424562"]),yaw=rng.random(),tilt=rng.uniform(-.3,.3))
stone(terrain,"Mist sea",(0,-36,0),(1400,2,1400),"454960",256)

lighting=item(doc,"Lighting","Lighting")
prop(lighting,"float","Brightness",2.1)
prop(lighting,"string","TimeOfDay","16:25:00")
color_prop(lighting,"Ambient","9393AE")
color_prop(lighting,"OutdoorAmbient","A5B3CA")
color_prop(lighting,"FogColor","777F9C")
prop(lighting,"float","FogStart",115)
prop(lighting,"float","FogEnd",310)
rs=item(doc,"ReplicatedStorage","ReplicatedStorage")
item(rs,"RemoteEvent","DefenseAction")
art=item(rs,"StringValue","ForgeCover")
cover=Image.open(ROOT/"Lyth Folder/PNG/Ossuary Causeway - ForgeGUI.png").convert("RGB")
cover=ImageOps.fit(cover,(353,292),Image.Resampling.LANCZOS)
cover=ImageEnhance.Contrast(cover.resize((180,100),Image.Resampling.LANCZOS)).enhance(1.1)
prop(art,"string","Value",base64.b64encode(cover.tobytes()).decode())
players=item(doc,"Players","Players")
prop(players,"bool","CharacterAutoLoads","false")
gui=item(doc,"StarterGui","StarterGui")
prop(gui,"token","ScreenOrientation",2)
sp=item(doc,"StarterPlayer","StarterPlayer")
sps=item(sp,"StarterPlayerScripts","StarterPlayerScripts")
ss=item(doc,"ServerScriptService","ServerScriptService")
for parent,kind,name,file in [(rs,"ModuleScript","Defenders","Defenders.luau"),(ss,"Script","CausewayDefense","Match.server.luau"),(sps,"LocalScript","Commander","Commander.client.luau")]:
    script=item(parent,kind,name)
    prop(script,"ProtectedString","Source",(HERE/file).read_text(encoding="utf8"))
ET.ElementTree(doc).write(ROOT/"Echo Defense - Ossuary Causeway.rbxlx",encoding="utf-8",xml_declaration=True)
