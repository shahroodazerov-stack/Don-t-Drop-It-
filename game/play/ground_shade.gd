## Soft contact where the toys meet the meadow, even without a shadow map.
## Stamp the footprints once into a single-channel mask. The quilt shader
## reads it on the actual slopes, so there are no extra planes to sort.
extends RefCounted
const Library:=preload("res://inspection/library.gd")
const LIMIT:=1024.
var corner:Vector2
var extent:Vector2i
var pixels:float
var mask:=PackedByteArray()
var layers:Array[ShaderMaterial]=[]

func _init(plan:Rect2) -> void:
    var field:=plan.grow(48.)
    pixels=minf(3.32,LIMIT/maxf(field.size.x,field.size.y))
    corner=field.position
    extent=Vector2i((field.size*pixels).ceil())
    mask.resize(extent.x*extent.y)

func props(id:int,entry:Dictionary,places:Array) -> void:
    var size:=Library.vector(entry.size)
    var root:=Library.vector(entry.minimum)+size*.5
    root.y=.0
    var radii:=Vector2(size.x,size.z)
    var strength:=.0
    if (id>=730 and id<=758) or id in [840,843]:
        radii=(radii*.26+Vector2.ONE*.71).min(Vector2.ONE*2.61)
        if id==745:radii.x+=1.8 # a stand of three birches
        else:root=Vector3.ZERO
        strength=.76
    elif id>=760 and id<=799 and id!=771:
        radii=radii*.65+Vector2.ONE*.24
        strength=.52 if id>=775 else .68
    elif id>=800 and id<=854 and maxf(size.x,size.z)<8.:
        radii=radii*.68+Vector2.ONE*.09
        strength=.78
    elif (id>=899 and id<=919) or id in [926,927,930]:
        radii=radii*.67+Vector2.ONE*.25
        strength=.66
    elif id in [680,681,682,683,684,686]:
        radii=radii*.64+Vector2.ONE*.34
        strength=.5
    else:return
    for place:Transform3D in places:
        oval(place*root,place.basis,radii,strength)

func oval(at:Vector3,pose:Basis,radii:Vector2,strength:float) -> void:
    # Express the rotated footprint in texels.
    var center:=(Vector2(at.x,at.z)-corner)*pixels-Vector2.ONE*.5
    var x:=Vector2(pose.x.x,pose.x.z)*radii.x*pixels
    var z:=Vector2(pose.z.x,pose.z.z)*radii.y*pixels
    var det:=x.cross(z)
    if absf(det)<.43:return
    # The ellipse narrows and drifts sideways with each scan line.
    # Complete the square so the inner loop visits only covered texels.
    var depth_sq:=x.y*x.y+z.y*z.y
    var depth:=sqrt(depth_sq)
    var slope:=(x.x*x.y+z.x*z.y)/depth_sq
    var width_sq:=det*det/depth_sq
    var falloff:=1./width_sq
    var opacity:=strength*255.
    var top:=maxi(0,ceili(center.y-depth))
    var bottom:=mini(extent.y,ceili(center.y+depth))
    for row in range(top,bottom):
        var y:=row-center.y
        var weight:=1.-y*y/depth_sq
        if weight<=.0:continue
        var middle:=center.x+slope*y
        var span:=sqrt(width_sq*weight)
        var lo:=maxi(0,ceili(middle-span))
        var hi:=mini(extent.x,ceili(middle+span))
        var start:=row*extent.x
        var dx:=lo-middle
        for i in range(start+lo,start+hi):
            var value:=weight-dx*dx*falloff
            mask[i]=maxi(mask[i],roundi(opacity*value*value))
            dx+=1.

func apply(soil:ShaderMaterial) -> void:
    var image:=Image.create_from_data(extent.x,extent.y,false,Image.FORMAT_R8,mask)
    mask.clear()
    image.generate_mipmaps()
    var uv:=Vector4(corner.x,corner.y,pixels/extent.x,pixels/extent.y)
    var texture:=ImageTexture.create_from_image(image)
    layers.append(soil)
    for surface in layers:
        surface.set_shader_parameter("field_uv",uv)
        surface.set_shader_parameter("imprints",texture)
    layers.clear()
