## Iron filings trace two broken lines to the poles of the horseshoe.
## Pressing the horn sends a wave of sparks the other way.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const Y:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const PAPER:=Color(.59,1.,.98,.21)
const SIGNAL:=Color(.994,.48,.218,.267)
const SEGMENTS:=22
const O:=Vector3.ZERO
const INK:=Color("241b30")
const CARD:=Color(.99,.96,.816,.47)
var filings:MultiMesh
var stamp:Array[MeshInstance3D]=[]

## The bicycle has a warning diamond. The teal spanner fits inside a
## circle. Both have a dark rim so they read against snow, sand and grass.
func _stamp(bike:bool) -> MeshInstance3D:
    var t:=Tin.new()
    var fill:=Color("c22428") if bike else Color("087b72")
    if bike:
        for i in 3:
            var size:=1.216-i*.09
            t.block(Z*.045*i,Vector3(size,size,.069),[INK,CARD,fill][i],Basis(Z,PI*.25))
        var bar:=Z*.16-Y*.135
        var front:=bar+X*.298
        var rear:=bar-X*.298
        for wheel in [front,rear]:t.ring(wheel,.173,.044,.05,CARD,14)
        var stem:=bar+X*.194+Y*.247
        var seat:=bar-X*.11+Y*.248
        t.rod(rear,seat,.024,CARD)
        t.rod(rear,bar,.024,CARD)
        t.rod(stem,seat,.024,CARD)
        t.rod(stem,bar,.024,CARD)
        t.rod(front,stem+Y*.084,.025,CARD)
        t.rod(stem+Y*.084,stem+Y*.084+X*.121,.03,CARD)
        t.rod(bar,seat+Y*.078,.025,CARD)
        t.rod(seat+Y*.078-X*.078,seat+Y*.078+X*.078,.037,CARD)
    else:
        for i in 3:
            t.rod(Z*(.044*i-.07),Z*.044*i,.655-.053*i,[INK,CARD,fill][i],24)
        t.pose=Transform3D(Basis(Z,-.64),Z*.15)
        t.ring(-Y*.304,.113,.064,.061,CARD,12)
        t.block(O,Vector3(.134,.55,.059),CARD)
        t.cut(PackedVector2Array([Vector2(-.09,.11),Vector2(-.199,.219),Vector2(-.16,.373),
            Vector2(-.102,.421),Vector2(-.1,.25),Vector2(.1,.25),Vector2(.102,.421),
            Vector2(.16,.373),Vector2(.199,.219),Vector2(.09,.11)]),O,1.,.058,CARD,CARD)
        t.pose=Transform3D.IDENTITY
    var tip:=-Y*(.932 if bike else .767)
    var arrow:=PackedVector2Array([Vector2(-.217,.07),Vector2(.217,.07),Vector2(.0,-.166)])
    t.cut(arrow,tip,1.,.066,INK,INK)
    t.cut(arrow,tip+Z*.043,.771,.036,Tin.HONEY,INK)
    var sign0:=t.fit(self,"Bicycle" if bike else "Spanner")
    sign0.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return sign0
var arcs:Array[MeshInstance3D]=[]

func build()->void:
    name="MagneticField"
    for bike in [false,true]:
        stamp.append(_stamp(bike))
        stamp[-1].hide()
    var t:=Tin.new()
    t.rod(-Z*.074,Z*.071,.045,PAPER,5,.029)
    t.bulb(Z*.068,.048,Tin.LIGHT)
    var packet:=MultiMeshInstance3D.new()
    packet.name="Iron"
    filings=MultiMesh.new()
    filings.transform_format=MultiMesh.TRANSFORM_3D
    filings.instance_count=SEGMENTS*2
    filings.mesh=t.mesh()
    packet.multimesh=filings
    packet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(packet)
    for n in 3:
        t=Tin.new()
        for side:float in [-1.,1.]:
            for k in 9:
                var a:=Basis(Z,(k-4.5)*.186)
                var b:=Basis(Z,(k-3.5)*.186)
                t.rod(a.x*side,b.x*side,.036,SIGNAL,6)
        var arc:=t.fit(self,"Repel")
        arc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        arcs.append(arc)

func tick(d,rig,clock:float)->void:
    if not is_instance_valid(rig.cargo):
        hide()
        return
    show()
    var q=d.twist.errand
    var pulse:float=q.pulse
    var magnet:Transform3D=rig.cargo.global_transform
    var center:=magnet*(Y*1.52)
    for i in 3:
        var u:=(2.35-pulse)*1.452-i*.19
        arcs[i].visible=u>=.0 and u<1.
        if arcs[i].visible:
            var radius:=maxf(.047,u*(2.-u)*3.22)
            arcs[i].transform=Transform3D(magnet.basis.scaled_local(Vector3(radius,radius*.511,radius)),
                center-Y*u*.396)
    var item:Dictionary=q.scrap()
    for sign0 in stamp:sign0.hide()
    if not item.is_empty() and item.s-d.s<29.:
        var bike:bool=item.type=="iron"
        var badge:=stamp[int(bike)]
        var ahead:float=item.s-d.s
        var fade:=smoothstep(-1.,3.,ahead)*(1.-smoothstep(24.,29.,ahead))
        var scale0:=lerpf(.676,1.272,smoothstep(3.,22.,ahead))*fade
        badge.visible=scale0>.07
        var face:Vector3=-d.route.tangent(item.s)
        var anchor:Vector3=d.route.at(item.s,item.x)+Y*((1.563 if bike else 1.079)+.881*scale0+.074*sin(clock*6.))
        badge.transform=Transform3D(Basis.looking_at(face,Y,true).scaled(Vector3.ONE*scale0),anchor)
    if item.is_empty() or item.s-d.s>21.:
        filings.visible_instance_count=0
        return
    filings.visible_instance_count=SEGMENTS*2
    var pull:bool=item.type=="tool" or not q.repel()
    var gap:float=item.s-d.s
    var pos:Vector3=d.route.at(item.s,item.x)
    pos+=Y*(.366 if item.type=="iron" else .245)
    var size:float=clampf(1.-smoothstep(11.,21.,gap),.0,1.)
    var velocity:=clock*(1.85 if pull else -2.6)
    for i in 2:
        var sign0:=1. if i==1 else -1.
        var pole:=magnet*Vector3(.482*sign0,1.678,.0)
        var hump:=Y*(2.184+.078*absf(gap))+magnet.basis.x*.682*sign0
        for k in SEGMENTS:
            var f:=fposmod(float(k)/SEGMENTS+velocity*.396,1.)
            var p:=pos.lerp(pole,f)+hump*(4.*f*(1.-f)*.421)
            var tangent:=pole-pos+hump*(1.-2.*f)*1.684
            if tangent.length_squared()<.01:tangent=Y
            var orientation:=Basis(Quaternion(Z,tangent.normalized()))
            var s:=maxf(.008,(.762+.338*sin(k*1.22))*size)
            var factor:=Vector3(s,s,s*(1.38 if not k%3 else .76))
            filings.set_instance_transform(i*SEGMENTS+k,Transform3D(orientation.scaled_local(factor),p))
