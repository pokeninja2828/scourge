extends RefCounted

const CLASSES = ["Warrior","Ranger","Mage"]
const PEOPLE = ["Human","Orc","Elf"]
const BASIC = ["Shortsword","Yew bow","Ash staff"]
const OTHER = ["Greatsword","Crossbow","Sun totem"]
const TITLES = ["Keen","Rugged","Swift","Shoddy","Vicious","Balanced"]
const SLOTS = ["Weapon","Head","Chest","Legs","Accessory","Crown","Mantle","Belt"]
const ORNAMENTS=["Sunspire crown","Moonwing mantle","Ember sash"]
const ARTS=["Rift Hunt","Rime Cage","Blood Tithe","Thunder Chase"]
const TELLS=["Sidestep the fault line.","Leave the circle before it freezes.","Dodge the draining pulse.","Keep moving through the echoes."]

func signature(h:Dictionary)->int:
	if not h.has("art_id"):h.art_id=absi(h.id)%ARTS.size()
	return h.art_id

func accessory(depth:int,index:int)->Dictionary:
	var it:=item(depth,1,true)
	it.slot=5+index
	it.name=ORNAMENTS[index]
	it.base=0
	it.title=""
	return it

# Slot 4 retains the original save format. Slots 5–7 are purely cosmetic.
const RELICS={
	"Hermes Boots":"1.5× walking and sprint speed. Leaves a golden trail.",
	"Skeleton Head":"Immune to silence. Take 30% less spell damage.",
	"Star Cloak":"1.5× natural mana regeneration.",
	"Briar Heart":"Double natural health regeneration.",
	"Gale Feather":"1.5× stamina recovery while resting or walking.",
	"Delver’s Seal":"Take half damage from mechanical traps."
}

func relic(depth:int,key:String)->Dictionary:
	assert(key in RELICS)
	var it:=item(depth,4,true)
	it.name=key
	it.title=""
	return it

func wears(key:String)->bool:
	for it in d.gear:
		if it.slot==4 and it.name==key:return true
	return false

func pace()->float:
	return 1.5 if wears("Hermes Boots") else 1.

func recovery(resource:int)->float:
	if resource==0:return 2. if wears("Briar Heart") else 1.
	return 1.5 if wears("Star Cloak" if resource==1 else "Gale Feather") else 1.

static func reward(roll:float)->String:
	if roll<.01:return "cosmetic"
	if roll<.03:return "crystal"
	if roll<.045:return "relic"
	if roll<.10:return "gear"
	if roll<.18:return "supply"
	return ""

const ELEMS = ["Fire","Frost","Lightning","Light","Darkness","Heavy","Lightweight"]
const PERKS = {
	"Windrunner":"+12% sprint speed",
	"Vigor":"+15 maximum health","Fury":"+10% damage","Stride":"+6% movement speed",
	"Kinship":"+18% companion health","Clarity":"+0.65 mana per second","Breath":"+0.95 stamina per second",
	"Foresight":"+1 explored map radius","Renewal":"+0.22 life per second"
}
const SKILLS = {
	"Mercy Hit":["Right click to spare a creature at 1 HP","Binding"],
	"Wayfinder":["G to warp to the stairs on a cleared floor","Pack"],
	"Fortitude":["+8 life",""],"Mending":["+0.12 life per second","Fortitude"],
	"Pack":["+5 inventory slots",""],"Vault":["+5 stash slots","Pack"],
	"Binding":["+5% domination chance",""],"Bond":["+3 companion damage","Binding"],
	"Alchemy":["+8% crafting success",""],"Discipline":["+2 class damage",""],
	"Mastery":["+3% critical chance","Discipline"]
}
const MOB = ["Shard brute","Dune stalker","Rime wolf","Briar elder","Crypt knight"]
const HOUSES = ["Bank","Merchant","Farm","Library","Tavern"]
const TRAITS = ["Tempered","Razor edge","Brittle","Restless"]
const TASKS = ["Slay creatures","Descend floors","Bind creatures","Slay bosses"]
const PERSONALITY = ["Brave","Mad","Coward","Cunning"]
const COLORS = {"Fire":"ff793f","Frost":"88e7ff","Lightning":"dcc3ff","Light":"ffdf87","Darkness":"c286ff","Heavy":"fca374","Lightweight":"b2ffd9","":"ffe4ac"}
var d: Dictionary

func fresh(who: String, job: int, kind: int, hard: bool):
	d = {"version":3,"name":who,"job":job,"kind":kind,"hard":hard,"dead":false,
		"bank":0,"stash":[],"farm":[],"farm_gold":0,"town":{},"safe":[0,0,0,0],
		"sxp":0,"points":0,"skills":{},"spent":[],"history":[],"rivals":[],
		"deaths":0,"kills":0,"total":0,"reputation":0,"offers":[],"fallen":[],"quit_count":0,
		"buyback":[],"serial":0,"sound":true,"music":true,"tint":0,"returns":[],"occupied":{}}
	reset_life()
	offers()
	log_event("The gates of Stonehaven open for "+who+".")

func reset_life():
	d.merge({"xp":0,"level":1,"stats":[0,0,0],"unspent":0,"gear":[],"bag":[],"crystals":[],
		"items":[3,2,2,1,2,2],"mats":[0,0,0,0],"members":[],"perks":{},"clears":0,
		"perk_rank":0,"depths":[1,1,1,1,1],"cash":0,"quests":[],"snapshot":{},"power":0,
		"misses":[0,0,0,0,0],"burn":0.0,"slow":0.0,"pending":{},"ambush":false,"shelved":{}},true)
	d.gear.append(item(1,0,true))
	heal()

func serial() -> int:
	d.serial += 1
	return d.serial

func log_event(line: String):
	d.history.push_front(line)
	if d.history.size()>300:
		d.history.pop_back()

func item(depth: int, slot: int, basic := false, unique := 0) -> Dictionary:
	var job: int = d.job if basic or randf()<.68 else randi()%3
	var title: String = "Balanced" if basic else TITLES.pick_random()
	var secondary := not basic and randf()<.45
	var names := [OTHER[job] if secondary else BASIC[job],"Helm","Cuirass","Greaves",["Life band","Warding ring","Focus band","Haste ring"].pick_random()]
	var base: int = [19,2,3,2,6][slot] + (depth-1)*(2 if slot==0 else 1)
	var traits := []
	if not basic and randf()<.06:
		title = "Cursed"
		traits = ["Razor edge","Brittle"]
	return {"id":serial(),"name":names[slot],"title":title,"slot":slot,"job":job,
		"base":base,"depth":depth,"rank":0,"bonus":0,"speed":0,"uses":0,"elem":"",
		"unique":unique,"traits":traits,"attempts":0,"rolls":0,"history":[],"locked":false}

func name_of(it: Dictionary) -> String:
	if it.slot>=5 or it.name in RELICS:return it.name
	return it.title+" "+(it.elem+" " if it.elem else "")+it.name+(" +%d"%it.rank if it.rank else "")+("  ✦" if it.unique else "")

func equipped(slot: int) -> Dictionary:
	for it in d.gear:
		if it.slot==slot:
			return it
	return {}

func ring_count() -> int:
	var total: int = d.members.size()
	for it in d.gear:
		if it.slot==4:
			total+=1
	return total

func value(it: Dictionary) -> int:
	if it.is_empty() or it.slot>=5:return 0
	var limit: int = [19,2,3,2,6][it.slot]+(d.level-1)*(2 if it.slot==0 else 1)
	var v: int = mini(it.base,limit)+it.bonus
	return maxi(1,v+{"Shoddy":-2,"Keen":2,"Rugged":1,"Vicious":3}.get(it.title,0))

func rings(key: String) -> int:
	var n := 0
	for it in d.gear:
		if it.name==key: n+=value(it)
	return n

func perk(key: String) -> int:
	return d.perks.get(key,0)

func skill_key(key: String) -> String:
	return CLASSES[d.job]+" "+key if key in ["Discipline","Mastery"] else key

func skill(key: String) -> int:
	return d.skills.get(skill_key(key),0)

func learn(key: String) -> bool:
	if key in ["Wayfinder","Mercy Hit"] and skill(key)>0:return false
	var cost := skill(key)+1
	if d.points<cost or (SKILLS[key][1]!="" and not skill(SKILLS[key][1])): return false
	d.spent.append([skill_key(key),cost])
	d.skills[skill_key(key)] = cost
	d.points-=cost
	return true

func wealth() -> int:
	return d.cash+d.bank

func pay(amount: int) -> bool:
	if amount>wealth(): return false
	var wallet := mini(amount,d.cash)
	d.cash-=wallet
	d.bank-=amount-wallet
	return true

func capacity(stored := false) -> int:
	return 30+5*skill("Vault" if stored else "Pack")

func used() -> int:
	var n: int = d.bag.size()+d.crystals.size()
	for count in d.items: n+=ceili(count/6.0)
	return n

func limits() -> Array:
	var life: int = [110,140,94][d.kind]+(d.level-1)*(5 if d.kind==1 else 2)+d.stats[0]*8+skill("Fortitude")*8+perk("Vigor")*15+rings("Life band")
	for i in d.gear:
		life+=i.unique*8+int(i.traits.has("Tempered"))*6-int(i.traits.has("Brittle"))*5
	var mana: int = [65,50,100][d.kind]+(d.level-1)*(4 if d.kind==2 else 1)+d.stats[1]*8+rings("Focus band")
	var energy: int = [115,100,100][d.kind]+(d.level-1)*(4 if d.kind==0 else 1)+d.stats[2]*8
	return [maxi(10,life),mana,energy]

func heal():
	var cap := limits()
	d.hp = float(cap[0])
	d.mp = float(cap[1])
	d.sp = float(cap[2])
	d.slow = 0.0
	d.burn = 0.0

func armor() -> int:
	return value(equipped(1))+value(equipped(2))+value(equipped(3))

func damage() -> int:
	var w := equipped(0)
	var n: int = value(w)+d.power+2*(d.level-1)+skill("Discipline")*2
	if d.kind==1 and d.job==0: n+=3
	if w.name in OTHER: n+=6
	if w.elem=="Heavy": n+=5
	for it in d.gear:
		if it.traits.has("Razor edge"): n+=3
	return roundi(n*(1+perk("Fury")*.10))

func need() -> int:
	return 45+25*(d.level-1)

func threshold() -> int:
	return [1,2,4,8,16,20][mini(d.perk_rank,5)]

func gain(amount: int, permanent: int):
	d.xp+=amount
	d.sxp+=permanent
	while d.xp>=need():
		d.xp-=need()
		d.level+=1
		d.unspent+=2
		d.hp=minf(limits()[0],d.hp+15)
	while d.sxp>=40:
		d.sxp-=40
		d.points+=1

func offers():
	d.offers.clear()
	var pool := [0,1,2,3]
	pool.shuffle()
	for i in 3:
		var k: int = pool[i]
		var target: int = [6,2,1,1][k]+int((d.level+d.depths.max())/10.0)
		d.offers.append({"id":serial(),"kind":k,"target":target,"done":0,"reward":20+target*(k+1)*3+d.level*2})

func progress(k: int):
	for q in d.quests:
		if q.kind==k: q.done=mini(q.target,q.done+1)

func rivals(z: int,role: String) -> Array:
	return d.rivals.filter(func(h):return h.region==z and h.role==role)

func hunter(z: int,depth: int,who := "") -> Dictionary:
	var h := {"id":serial(),"name":who if who else ["Vrann","Yska","Mourn","Krag","Esh","Orrek"].pick_random()+" "+["Ashfang","the Hollow","Thornhide","Shardbane"].pick_random(),
		"region":z,"role":"Hunter","strength":depth,"title":PERSONALITY.pick_random(),"memory":[],"stolen":[],"resist":{},"stage":0}
	var others := rivals(z,"Hunter")
	if others.size()>=3:
		# A hunter still on the floor cannot be displaced by an off-screen duel.
		var present:Array=d.get("snapshot",{}).get("mobs",[]).map(func(e):return e.id)
		for snap in d.get("shelved",{}).values():
			for e in snap.mobs:present.append(e.id)
		others=others.filter(func(a):return not present.has(a.id))
		if not others:return {}
		others.sort_custom(func(a,b):return a.strength<b.strength)
		if others[0].strength>=depth:
			log_event(h.name+" fell in a challenge against "+others[0].name+".")
			return {}
		log_event(h.name+" defeated "+others[0].name+" in a duel.")
		h.stolen.append_array(others[0].stolen)
		if d.get("quarry",-1)==others[0].id:d.quarry=h.id
		h.memory.append("Claimed the trail of "+others[0].name+".")
		d.rivals.erase(others[0])
	var choices:=[0,1,2,3]
	for existing in rivals(z,"Hunter"):choices.erase(signature(existing))
	var last:int=d.get("last_art",-1)
	if choices.size()>1:choices.erase(last)
	h.art_id=choices.pick_random()
	d.last_art=h.art_id
	d.rivals.append(h)
	return h

func find_hunter(id: int) -> Dictionary:
	for h in d.rivals:
		if h.id==id:return h
	return {}

func promotion(h: Dictionary):
	if h.get("last","")!="victory":h.memory.append("Victory")
	h.strength+=2
	h.stage=mini(4,h.stage+1)
	if h.role!="Hunter":return
	h.stolen.append(equipped(0).duplicate(true))
	var incumbent:=ruler(h.region)
	var rulers:=[incumbent] if incumbent else []
	if rulers.is_empty(): h.role="Overlord"
	elif rivals(h.region,"Guard").size()<2 and h.strength<=rulers[0].strength:
		h.role="Guard"
	else:
		var old: Dictionary = rulers[0]
		if old.strength>=h.strength:
			old.stolen.append_array(h.stolen)
			log_event(old.name+" won a duel and claimed the stolen weapon.")
			d.rivals.erase(h)
			return
		h.stolen.append_array(old.stolen)
		vacate(old)
		d.rivals.erase(old)
		h.role="Overlord"
	log_event("%s stole your weapon and became %s."%[h.name,h.role])

func forge_rate(it: Dictionary,gem: Dictionary) -> float:
	return clampf(.95-.11*it.attempts+.075*(gem.quality-1),.08,.99)

func forge(it: Dictionary,gem: Dictionary,roll: float) -> String:
	if it.slot!=0 or not d.crystals.has(gem) or not pay(18): return "Requires a weapon, crystal and 18 gold."
	var success := roll<forge_rate(it,gem)
	it.attempts+=1
	d.crystals.erase(gem)
	if success: it.elem=gem.elem
	it.history.append(("Set " if success else "Lost ")+gem.elem)
	return "Crystal installed." if success else "Forge failed. Previous socket preserved."

func store(path: String) -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("save","record",d)
	if cfg.save(path+".tmp")!=OK: return false
	if FileAccess.file_exists(path):
		if DirAccess.rename_absolute(path,path+".bak")!=OK: return false
	return DirAccess.rename_absolute(path+".tmp",path)==OK

func valid_record(data)->bool:
	if not data is Dictionary or data.get("version",0)!=3:return false
	for key in ["name","job","kind","hard","dead","cash","level","skills","town","snapshot"]:
		if not data.has(key):return false
	if not data.job in range(3) or not data.kind in range(3):return false
	for key in ["gear","bag","rivals","members","farm","stash","items","depths","stats"]:
		if not data.get(key) is Array:return false
	if data.depths.size()!=5 or data.stats.size()!=3 or data.items.size()<6:return false
	if not data.snapshot is Dictionary:return false
	if data.snapshot and (not data.snapshot.get("mobs") is Array or not data.snapshot.get("region") in range(5)):return false
	return true

func load_slot(path: String) -> bool:
	for suffix in ["",".bak"]:
		var cfg := ConfigFile.new()
		if cfg.load(path+suffix)==OK:
			var candidate = cfg.get_value("save","record",{})
			if valid_record(candidate):
				d=candidate
				return true
	return false

func ruler(z:int)->Dictionary:
	var local:=rivals(z,"Overlord")
	if local:return local[0]
	return find_hunter(d.occupied.get(z,-1))

func vacate(h:Dictionary):
	for z in d.occupied.keys():
		if d.occupied[z]==h.id:d.occupied.erase(z)
	for guard in rivals(h.region,"Guard"):
		if rivals(h.region,"Hunter").size()<3:guard.role="Hunter"
		else:
			var successor:Dictionary=rivals(h.region,"Hunter").front()
			successor.stolen.append_array(guard.stolen)
			successor.memory.append("Drove off "+guard.name+" after the throne fell.")
			if d.get("quarry",-1)==guard.id:d.quarry=successor.id
			d.rivals.erase(guard)

func conquest():
	var candidates:Array=d.rivals.filter(func(h):return h.role=="Overlord")
	if candidates.is_empty():return
	var invader:Dictionary=candidates.pick_random()
	var zones:=[]
	for z in 5:
		if ruler(z)!=invader:zones.append(z)
	if not zones:return
	var target:int=zones.pick_random()
	var old:=ruler(target)
	if old:
		if old.strength>=invader.strength:
			log_event(old.name+" turned back "+invader.name+".")
			return
		if old.region==target:
			invader.stolen.append_array(old.stolen)
			vacate(old)
			d.rivals.erase(old)
	d.occupied[target]=invader.id
	invader.strength+=1
	log_event(invader.name+" conquered "+["the Caverns","the Desert","the Frostlands","the Forest","the Undead Settlement"][target]+".")

func promote_guard():
	for h in d.rivals.duplicate():
		if h.role!="Guard" or randf()>.12:continue
		var old:=ruler(h.region)
		if not old:continue
		h.strength+=randi_range(1,4)
		if h.strength>old.strength:
			h.stolen.append_array(old.stolen)
			h.role="Overlord"
			for z in d.occupied:
				if d.occupied[z]==old.id:d.occupied[z]=h.id
			d.rivals.erase(old)
			log_event(h.name+" overthrew "+old.name+".")
		else:
			old.stolen.append_array(h.stolen)
			log_event(h.name+" failed to unseat "+old.name+".")
			d.rivals.erase(h)
