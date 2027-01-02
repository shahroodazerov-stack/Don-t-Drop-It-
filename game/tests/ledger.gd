## Follow each recommendation with a locked map and with a complete one.
## Press the actual garage and ticket controls. Old cards keep their goals.
## godot --headless --path game -s res://tests/ledger.gd -- --qa
extends "res://tests/interface.gd"
const Missions:=preload("res://play/missions.gd")
const Profile:=preload("res://play/profile.gd")
const Book:=preload("res://play/ledger.gd")
var sheets:=0

func inspect(profile:Profile,old:bool)->void:
    var book:=Book.new()
    var m:=profile.missions
    m.old_card=old
    var count:=4 if old else Missions.PAGES.size()
    for rank in count:
        m.rank=rank
        m.got.assign([0,0,0])
        m.marks.clear()
        var rows:=m.current()
        expect(book.open(profile,game.board)==0,"Open at first goal")
        var previous:=[]
        for page in book.SHEETS:
            book.page=page
            var here:=[]
            for row in book.ROWS:
                var id:=book.order(row)
                if not expect(game.board.all.has(id),"Goal has a job"):continue
                var job:Dictionary=game.board.all[id]
                expect(profile.available(job),"Locked job "+str(id))
                expect(book.accepts(m,rows[row][0],job),"Can earn "+rows[row][0])
                expect(id not in here,"Two recommendations for "+str(id))
                if not old:expect(id not in previous,"Same ticket twice "+str(id))
                here.append(id)
            previous.append_array(here)
            sheets+=1
        for row in rows:
            if row[0] not in Missions.STAMPS:continue
            var first:=game.board.all[book.order(rows.find(row))] as Dictionary
            var token:=m.postmark(first)
            expect(token==row[0],"First stamp for "+row[0])
            m.count(token)
            expect(not m.postmark(first),"No double counting")
            var loaded:=Missions.new()
            loaded.restore(m.saved())
            expect(loaded.saved()==m.saved() and not loaded.postmark(first),"Keep marks after reopening")
            book.open(profile,game.board)
            for id in book.places[rows.find(row)]:
                var job:Dictionary=game.board.all[id]
                expect(m.stamp_for(row[0],job) not in m.marks,"Use a new "+row[0])
        for i in 3:m.count(rows[i][0],rows[i][2])
        expect(m.cleared(),"All three goals achievable")
        var pay:=m.promotion_pay()
        expect(m.promote()==pay and not m.old_card and not m.marks,"Pay the printed fee")
        m.old_card=old

func migrate()->void:
    var m:=Missions.new()
    m.restore({"rank":4,"got":[114,3,1]})
    expect(m.old_card and m.got==[114,3,1] and m.current()[1][0]=="saves","Retain progress")
    var before:=m.current()
    m.restore(m.saved())
    expect(before==m.current(),"Saving an unfinished card")
    for goal in before:m.count(goal[0],goal[2])
    m.promote()
    expect(m.current()[0][0]=="watch" and m.rank==5,"Switch on promotion")
    m=Missions.new()
    m.rank=1
    m.count("combo",4)
    m.count("combo",2)
    expect(m.got[0]==4 and not m.done(0),"Only an unbroken chain counts")
    expect(m.count("combo",6)!="" and m.count("combo",7)=="","Pay once")
    var old:=Profile.new(game.depot,"")
    old.scores[0]={"stars":2,"runs":1}
    for complete in 2:
        inspect(old,false)
        inspect(old,true)
        for job in game.board.all.values():old.scores[job.key]={"stars":3,"runs":4}

func run()->void:
    args=OS.get_cmdline_user_args()
    if not "--qa" in args:quit(2);return
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    game.touch_mode=true
    for i in 35:
        await draw()
        if game.view!="splash":break
    if not game.qa or game.profile.path!="":quit(3);return
    migrate()
    game.profile.scores[0]={"stars":2,"time":36.,"tip":200,"runs":1,"best":1.,"stamps":2}
    game.profile.missions.got.assign([80,0,1])
    game.profile.selected=1
    game.order_id=1
    game.home()
    advance(.85)
    await draw()
    tap("ledger")
    await draw()
    expect(game.view=="ledger" and "offer.0" not in game.ui.buttons,"Cashed goals are stamped")
    sheet()
    var original:=game.profile.selected
    var garage:=game.profile.build.duplicate()
    for i in 3:
        var id:=game.ledger.order(1)
        expect(game.board.all[id].twist in ["round","local"],"Pickup or basket")
        tap("offer.1")
        advance(.75)
        await draw()
        expect(game.view=="ticket" and game.current_order.key==id,"Right ticket")
        expect(game.profile.selected==original and game.profile.build==garage,"Keep the next delivery and the truck")
        tap("back")
        await draw()
        expect(game.view=="ledger" and game.ledger.order(1)==id,"Back to the same leaf")
        tap("shuffle_goals")
        await draw()
        expect(game.ledger.order(1)!=id,"Another matching job")
    tap("offer.1")
    advance(.6)
    await draw()
    tap("drive")
    advance(1.)
    var j:=game.journey
    if game.view=="loading":j.skip()
    game.pilot=Hand.new("sharp",2)
    for i in 1200:
        game._process(.1)
        if j.phase!=Journey.DRIVING:break
    if expect(j.phase==Journey.PARK,"Cross the finish line"):
        expect(j.stats.errand.good>=2,"At least two throws")
        expect(j.earnings.goal_bonus==2*Missions.FEE and j.earnings.rank_bonus==200,"One fee per goal plus promotion")
        expect(game.profile.missions.rank==1,"New book")
    game.pilot=null
    game.mix.stop_all()
    game.free()
    for n in 4:await process_frame
    print("Ledger ",sheets," pages, ",checks," checks, ",errors," issues")
    quit(int(errors>0))
