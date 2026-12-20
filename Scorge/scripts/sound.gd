extends Node
# Separate music decks keep the loop clock independent of frame rate and FX load.
var track:=-1
var decks:Array[AudioStreamPlayer]=[]
var pool:Array[AudioStreamPlayer]=[]
var speaker:=AudioStreamPlayer.new()
var active:=0
var samples:={}
var foot_distance:=0.
var left:=false
var reaction_delay:=0.
var vocal_delay:=0.
var music:=true:
	set(value):
		music=value
		for deck in decks:deck.stream_paused=not music
var sound:=true:
	set(value):
		sound=value
		if not sound:
			for fx in pool:fx.stop()
			speaker.stop()

func _ready():
	for i in 2:
		var deck:=AudioStreamPlayer.new()
		deck.volume_db=-64.
		decks.append(deck)
		add_child(deck)
	for i in 12:
		var fx:=AudioStreamPlayer.new()
		pool.append(fx)
		add_child(fx)
	add_child(speaker)

func sample(id:String)->AudioStream:
	if not samples.has(id):samples[id]=load("res://audio/"+id+".wav")
	return samples[id]

func cue(id:String,level:=-12.,pitch:=1.):
	if not sound:return
	for fx in pool:
		if not fx.playing:
			fx.stream=sample(id)
			fx.volume_db=level
			fx.pitch_scale=pitch
			fx.play()
			return

func voice(data:Dictionary,action:int):
	if not sound or (action!=0 and vocal_delay>0.):return
	speaker.stream=sample("voice%d_%d"%[data.get("voice",0),action])
	speaker.pitch_scale=pow(2.,data.get("pitch",0)/12.)
	speaker.volume_db=-9. if action==0 else -15.
	speaker.play()
	vocal_delay=.55

func swing(index:int,strong:bool,combo:int,data:Dictionary):
	cue("weapon%d"%index,-9. if strong else -12.,(.81 if strong else 1.)*[1.,1.064,.94][combo])
	if strong or combo==2:voice(data,1)

func creature(kind:int,distance:float,critical:bool):
	if reaction_delay>0. or distance>12.:return
	cue(("snarl%d" if randf()<.46 else "beast%d")%kind,(-10. if critical else -13.)-distance*.88,.96+.06*sin(Time.get_ticks_msec()*.021))
	reaction_delay=.057

func walk(distance:float,surface:int):
	if distance<=0. or distance>.5:return
	foot_distance+=distance
	if foot_distance>=.89:
		foot_distance-=.89
		left=not left
		cue("step%d"%surface,-24.,.93 if left else 1.05)

func scene(index:int):
	if track==index:return
	track=index
	active=1-active
	var deck:=decks[active]
	deck.stream=load("res://audio/theme%d.ogg"%index)
	deck.stream.loop=true
	deck.volume_db=-64.
	deck.play()
	deck.stream_paused=not music
	foot_distance=0.

func _process(dt:float):
	reaction_delay=maxf(0.,reaction_delay-dt)
	vocal_delay=maxf(0.,vocal_delay-dt)
	if not music:return
	for i in 2:
		var deck:=decks[i]
		if not deck.playing:continue
		var gain:=move_toward(db_to_linear(deck.volume_db),.275 if active==i else 0.,dt*.32)
		if gain<=0.:deck.stop()
		else:deck.volume_db=linear_to_db(gain)
