## Set all three outcomes of every customer note in the same type as the
## receipt. No window, camera, route or save required.
extends SceneTree
const Depot:=preload("res://play/depot.gd")
const Orders:=preload("res://play/dispatch.gd")
const Library:=preload("res://inspection/library.gd")
const Rules:=preload("res://play/twist.gd")

# Use paragraph's actual wrap and measurement, without asking for a draw.
class Slip extends "res://ui/ink.gd":
    func text_at(_t:String,_p:Vector2,_sz:int,_ink:=COCOA,_align:=.5,_limit:=.0,_body:=false,_outline:=0,_stroke_ink:=COCOA) -> void:
        pass

var errors:=0

func _init() -> void:
    check_notes.call_deferred()

func check_notes() -> void:
    var page:=Slip.new()
    root.add_child(page)
    page.setup(root)
    var library:=Library.new()
    var board:=Orders.new(library,Depot.new(library))
    var spoken:={}
    var total:=0
    for job:Dictionary in board.all.values():
        var outcomes:Array=Rules.words(job,"said")
        if outcomes.size()!=4:
            issue(job,"missing star outcome")
            continue
        for stars in range(1,4):
            var note:String=outcomes[stars]
            if note.strip_edges().is_empty() or "%" in note:issue(job,"empty or unfinished reply")
            if job.key<1000 or job.key>=3000:
                if spoken.has(note):issue(job,"same reply as "+str(spoken[note]))
                spoken[note]=job.title
            var height:=page.paragraph("“"+note+"”",Vector2.ZERO,390.,23)
            if height>54.:issue(job,"more than two lines for “%s”"%note)
            total+=1
    page.free()
    print("Receipts: %d outcomes, %d distinct story and special replies, %d issues."%[total,spoken.size(),errors])
    quit(int(errors>0))

func issue(job:Dictionary,why:String) -> void:
    errors+=1
    push_error("%s — %s"%[job.title,why])
