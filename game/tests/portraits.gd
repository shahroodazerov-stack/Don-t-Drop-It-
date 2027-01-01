## A receipt makes room for a card on the left. The print should put
## the delivery front and centre and leave the original view intact.
extends "res://tests/dock.gd"

const Journey:=preload("res://play/journey.gd")
var window:SubViewport

func _cycle(dock:Dock,d:Drive,rig:Rig,item:Node3D) -> void:
    slots[dock.site_id]=true
    dock.complete()
    if not dock.inbound:return
    if not window:
        window=SubViewport.new()
        root.add_child(window)
        camera.reparent(window,false)
    var j:=Journey.new()
    j.camera=camera
    j.rig=rig
    j.d=d
    j.end=dock
    j.station=view
    j.phase=Journey.PAID
    var times:=[.65]
    if dock.reception:times=[.0,.65,2.,4.,5.5,11.,25.]
    elif dock.final_pad:times=[.0,2.,5.7,8.,10.,12.,16.,20.]
    for size in [Vector2i(844,390),Vector2i(1600,900),Vector2i(1024,768)]:
        window.size=size
        for t in times:
            dock.settled(t,1.)
            view.aim(camera,dock,d,rig,1.,t,1.)
            if dock._kind=="yard" and not dock.greeters.launch:
                # Use the oriented load, rather than its much wider world box.
                var local:=item.global_transform.affine_inverse()
                var extent:=dock._size
                var cargo:=AABB(dock._base-Vector3(extent.x,0.,extent.z)*.5,extent)
                for actor in [dock.greeters.hero,dock.greeters.host]:
                    var head:Vector3=actor.global_position+Vector3.UP*1.5
                    check(cargo.intersects_segment(local*camera.global_position,local*head)==null,"A face behind the delivery")
            var before:=camera.global_transform
            var target:=camera.target
            var aperture:=camera.fov
            j.toggle_photo()
            check(camera.global_position.distance_to(before.origin)<.01,"Moving the lens can put it behind a wall")
            var bounds:=view.get_box(dock)
            if dock.final_pad:
                if t>=dock.final_pad.RETURN:
                    _visible(dock.final_pad.pilot.global_position+Vector3.UP*1.42,.04,.92)
                    _visible(dock.greeters.host.global_position+Vector3.UP*1.42,.04,.92)
                elif t>=5.7 and t<11.:
                    for y in [1.524,28.96]:
                        _visible(dock.model.to_global(Vector3(0,y+dock.final_pad.altitude(t),0)),.04,.965)
            elif dock._kind=="fitted" and dock.site_id in view.ALCOVE:
                for person in [dock.greeters.hero,dock.greeters.host]:
                    _visible(person.global_position+Vector3.UP*1.5,.04,.975)
            else:
                for k in 8:_visible(bounds.get_endpoint(k),.025,.975)
                if dock.reception:
                    for guest in dock.reception.couple:
                        _visible(guest.global_position,.04,.94)
                        _visible(guest.global_position+Vector3.UP*1.9,.04,.94)
                    for top in rig.toppers:_visible(top.to_global(Vector3.UP*2.05),.04,.94)
            camera.orbit(Vector2(.31,.14),-.2,.12)
            j.toggle_photo()
            check(_near(camera.global_transform,before) and camera.target==target and camera.fov==aperture,"Return to the receipt without a jump")
    j.free()
