extends RefCounted
# Only plain values go in the save. A rival's identity survives changes of rank.
const COLORS=["ff865c","7ad7ff","ec5a89","cf9aff"]
const STYLES=["Duelist","Sentinel","Reaver","Stalker"]
const TACTICS=["Circles before closing","Braces against heavy blows","Rushes wounded prey","Flanks at range"]
const TAUNTS=[
	["Draw. I want to see your hands.","Still leading with that shoulder?"],
	["My watch ends when you fall.","You know what waits beyond this line."],
	["The stone drinks first. I take the rest.","I know the sound of your pulse."],
	["You looked behind you too late.","I counted your steps all the way here."]]
const ANSWERS=["Break my guard with a heavy swing.","Lose me behind a wall.","Move when you see the second circle."]
const READS=["Sword guard","Archer pursuit","Spell echo"]
static func prepare(h:Dictionary):
	if not h.has("meetings"):
		h.meetings=h.memory.filter(func(m):return m.begins_with("Encounter on")).size()
		h.wins=h.memory.count("Victory")
		h.escapes=h.memory.count("Escaped via stairs")
		h.retreats=0
		h.reads=[0,0,0]
		h.counter=-1
		h.origin=h.get("origin","Roaming hunter")
		h.last=h.get("last","")
		h.feud=h.get("feud","")
		h.calls=0
	if not h.has("art_id"):h.art_id=h.id%4

static func tell(h:Dictionary)->String:
	prepare(h)
	if h.counter<0:return TACTICS[h.art_id]
	return READS[h.counter]+"   •   "+["Use heavy attacks","Break line of sight","Dodge the echo"][h.counter]

const REPLIES={
	"refused":["I brought the ring back. You sent me away.","I waited by those stairs until the torches died.","You had your chance to call me home."],
	"revenant":["Did you count the bodies before you left?","I woke with your footprints in the ash.","Next time, check for a pulse."],
	"escaped":["You let me reach the stairs. See what grew back.","You were one step short. I counted.","You'll have to catch me before you can kill me."],
	"fled":["I watched you run. Which way this time?","You've already looked at the stairs twice.","Save your breath for the climb."],
	"bone":["How many bones do you have left to burn?","I smelled the ashes of those bones for days.","Rattle your pockets. Any bones left?"],
	"crystal":["No crystal between us this time.","That light took you just before my teeth closed.","Go on. Ask the stone to save you again."],
	"victory":["How many lives did the shard promise you?","I remember how quiet you went.","Your heart beats faster the second time."],
	"ring":["Bring another ring. I like the sound they make.","Still wearing the mark where your ring broke.","Hold out that hand again. I dare you."]}
const TEMPER={
	"Mad":["I hear the bells again. Hit harder!","There's a drum in your chest. Let me at it."],
	"Coward":["Keep back. I know every way out.","Don't stand between me and the stairs."],
	"Brave":["I'll meet you in the open.","Let them watch. I won't blink."],
	"Cunning":["You've left your flank open again.","I know which hand reaches for the flask."]}

static func greeting(h:Dictionary)->String:
	prepare(h)
	var n:int=h.meetings
	if h.get("betrayed",false) and h.last in ["parted",""]:return "I carried you once. I choose my own path now."
	if h.stolen:
		var item:String=h.stolen.back().name
		return ["Remember this %s? I kept it sharp.","Your %s fits me well enough.","Want your %s back? Come closer."][n%3]%item
	if REPLIES.has(h.last):return REPLIES[h.last][n%3]
	if h.feud:return ["For %s. I was there when you struck.","I swore an oath over the bones of %s."][n%2]%h.feud
	if h.counter>=0:return ANSWERS[h.counter]
	if n>=2 and TEMPER.has(h.get("title","")) and n%2==0:return TEMPER[h.title][(n/2-1)%2]
	return TAUNTS[h.art_id][int(n>0)]

static func remember(r,h:Dictionary,kind:String,where:String):
	if not h:return
	prepare(h)
	h.last=kind
	var detail:String
	match kind:
		"met":
			h.meetings+=1
			detail="Crossed blades with "+r.d.name
		"escaped":
			h.escapes+=1
			detail="Escaped down the stairs"
		"fled","crystal","bone":
			h.retreats+=1
			detail="Lost you at the stairs" if kind=="fled" else "Watched you burn a Homeward Bone" if kind=="bone" else "Watched you extract"
		"victory":
			h.wins+=1
			detail="Killed "+r.d.name
		"ring":detail="Shattered your domination ring"
		"bound":detail="Joined your party"
		"slain":detail="Defeated by "+r.d.name
		_:detail=kind
	h.memory.append(where+"  /  "+detail)
	r.log_event(h.name+"   •   "+h.memory.back())

static func learn(h:Dictionary,job:int)->bool:
	prepare(h)
	if h.counter==job:return false
	h.reads[job]+=1
	if h.reads[job]<4:return false
	h.reads=[0,0,0]
	h.counter=job
	h.memory.append("Learned "+READS[job]+" after studying your attacks.")
	return true

static func select(r,pool:Array)->Dictionary:
	var marked=r.find_hunter(r.d.get("quarry",-1))
	if marked and pool.has(marked):return marked
	var weights:=0
	var winner:Dictionary={}
	for h in pool:
		prepare(h)
		var weight:=1+mini(4,h.wins+h.escapes+h.retreats)+int(h.feud!="")*3
		weights+=weight
		if randi_range(1,weights)<=weight:winner=h
	return winner

static func settle(r,h:Dictionary,bound:bool):
	prepare(h)
	if not r.d.has("legends"):r.d.legends=[]
	var history:Dictionary=h.duplicate(true)
	history.outcome="Bound" if bound else "Slain"
	history.stolen=[]
	r.d.legends.push_front(history)
	if r.d.legends.size()>32:r.d.legends.pop_back()
	if r.d.get("quarry",-1)==h.id:r.d.quarry=-1

static func challenge(r,z:int):
	# Resolve a regional dispute only for absent hunters. Avoid invalidating live saves.
	var away:={}
	for snap in r.d.get("shelved",{}).values()+[r.d.snapshot]:
		for e in snap.get("mobs",[]):away[e.id]=true
	var pool:Array=r.rivals(z,"Hunter").filter(func(h):return not away.has(h.id))
	if pool.size()<2:return
	pool.sort_custom(func(a,b):return a.strength>b.strength)
	var a:Dictionary=pool.front()
	var b:Dictionary=pool.back()
	if b.strength+randi_range(0,3)>a.strength:
		var swap=a
		a=b
		b=swap
	for h in [a,b]:prepare(h)
	a.strength+=1
	a.memory.append("Drove off "+b.name+" in a duel.")
	b.memory.append("Lost a challenge to "+a.name+".")
	b.enemy=a.id
	a.enemy=b.id
	r.d.dispatch=a.name+" defeated "+b.name+" and gained strength."
	r.log_event(r.d.dispatch)

static func observe(d:Dictionary,e:Dictionary,event:String):
	if not d.has("journal"):d.journal={}
	var species:int=e.look.kind
	if not d.journal.has(species):
		d.journal[species]={"look":e.look.duplicate(true),"seen":0,"slain":0,"bound":0,"peak":0}
	var card:Dictionary=d.journal[species]
	if not e.get("recorded",false):
		e.recorded=true
		card.seen+=1
		card.peak=maxi(card.peak,e.rank)
	if event!="seen":card[event]+=1

static func dispatch(r,who:Dictionary):
	if not who:return
	r.d.last_killer=who.id
	var line:String=who.name+"   /   "+who.role+"   •   "+STYLES[who.art_id]
	if who.stolen:line+="   •   Took your "+who.stolen.back().name
	r.d.dispatch=line
	who.memory.append(line)
	r.log_event(line)

static func victory_line(h:Dictionary,hard:bool)->String:
	if hard:return "Even the shard is silent."
	if h.get("betrayed",false):return "You taught me that last move."
	if h.role=="Guard":return "I bought a place at the gate with your blood."
	if h.role=="Overlord":
		if h.wins>1:return "Another mark on the throne. Shall I leave room for more?"
		return ["I’ll put your blade above my gate.","The gates are mine. Come knock.","Today a hunter. Tomorrow, every road you walk.","Your shadow wears the crown now."][h.art_id]
	return "That was my first kill worth naming."
