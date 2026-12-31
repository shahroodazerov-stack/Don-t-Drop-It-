## Local photo album. Only filenames produced by the two in-game cameras
## are indexed. PNGs are the source of truth, including ones saved before
## this album existed. One six-print page plus one enlargement fits in RAM.
extends RefCounted

const PER_PAGE:=6
const DIRECTORY:="user://postcards/"
const SIGNATURE:=0x89504e47
var directory:=DIRECTORY
var entries:Array[Dictionary]=[]
var thumbs:Dictionary[int,ImageTexture]={}
var selected:=-1
var first:=0
var full:ImageTexture
var favorites_only:=false
var marked:Dictionary={}
var total:=0

func scan(orders,library,flags:Dictionary,keep:="") -> void:
    release()
    marked=flags
    var files:Array[Dictionary]=[]
    var pattern:=RegEx.create_from_string("^(job|model)-([0-9]{4})-([0-9]{4}-[0-9]{2}-[0-9]{2})T([0-9]{2}-[0-9]{2}-[0-9]{2})(?:-([0-9]{1,9}))?(?:-s([0-9]{4}))?[.]png$")
    if DirAccess.dir_exists_absolute(directory):
        for name in DirAccess.get_files_at(directory):
            var hit:=pattern.search(name)
            if not hit:continue
            var subject:=int(hit.get_string(2))
            var model:=hit.get_string(1)=="model"
            var title:="Delivery" if not model else "Model"
            var known:bool=library.assets.has(subject) if model else orders.all.has(subject)
            if known:
                title=orders.label(subject) if model else orders.all[subject].title
            var date:=hit.get_string(3)
            var time:=hit.get_string(4).replace("-",":")
            var extra:=int(hit.get_string(5))
            var creature:=int(hit.get_string(6))
            if creature>0 and library.assets.has(creature) and not model:
                title=orders.label(creature)
            var item:={"name":name,"title":title,"date":date,"time":time,"id":subject,"known":known,
                "model":model,"wildlife":creature,"sort":date+time+"-%09d"%extra}
            files.append(item)
    total=files.size()
    files.sort_custom(func(a,b):
        return a.sort>b.sort if a.sort!=b.sort else a.name>b.name)
    if favorites_only and not files.any(func(i):return marked.get(i.name,false)==true):
        favorites_only=false
    for card in files:
        if favorites_only and marked.get(card.name,false)!=true:continue
        if keep==card.name:selected=entries.size()
        entries.append(card)
    if selected>=0:
        first=selected-selected%PER_PAGE
        full=_read(selected,false)

func release() -> void:
    entries.clear()
    first=0
    selected=-1
    full=null
    thumbs.clear()

func pages()->int:
    return ceili(entries.size()/float(PER_PAGE))

func page_step(delta:int) -> void:
    if pages()<2:return
    first=PER_PAGE*posmod(floori(first/float(PER_PAGE))+delta,pages())
    thumbs.clear()
    selected=-1
    full=null

func select(index:int) -> bool:
    if index<0 or index>=entries.size():return false
    var next:=index-index%PER_PAGE
    if first!=next:thumbs.clear()
    first=next
    selected=index
    full=_read(index,false)
    return true

func pin() -> bool:
    var key:String=entries[selected].name
    if marked.get(key,false)==true:
        marked.erase(key)
        return false
    marked[key]=true
    return true

func fill_page() -> void:
    # A full-size capture can take longer to decode than a UI frame.
    for key in range(first,mini(first+PER_PAGE,entries.size())):
        if not thumbs.has(key):
            thumbs[key]=_read(key,true)
            break

## Export the original camera file. The enlarged print must still be open.
func selected_png() -> PackedByteArray:
    if selected<0 or selected>=entries.size() or not full:return PackedByteArray()
    var source:=FileAccess.open(directory.path_join(entries[selected].name),FileAccess.READ)
    if not source or source.get_length()<33:return PackedByteArray()
    source.big_endian=true
    if source.get_32()!=SIGNATURE:return PackedByteArray()
    source.seek(0)
    return source.get_buffer(source.get_length())

func _read(index:int,preview:bool)->ImageTexture:
    var path:=directory.path_join(entries[index].name)
    var source:=FileAccess.open(path,FileAccess.READ)
    if not source:return null
    source.big_endian=true
    if source.get_length()<33 or source.get_32()!=SIGNATURE:return null
    source.seek(16)
    var w:=source.get_32()
    var h:=source.get_32()
    if w==0 or h==0 or w*h>67108864 or maxi(w,h)>16384:return null
    source.close()
    var img:=Image.new()
    if img.load(path)!=OK or img.is_empty():return null
    if preview and maxi(w,h)>528:
        var scale:=528./maxi(w,h)
        img.resize(maxi(1,roundi(w*scale)),maxi(1,roundi(h*scale)),Image.INTERPOLATE_BILINEAR)
    return ImageTexture.create_from_image(img)
