extends Node
# Original pulse/triangle voices. Cache samples and sequence them on a sixteenth-note grid.
const LEADS=[
	[0,7,12,14,15,14,7,3,5,12,10,7,3,5,7,-1],
	[0,7,12,-1,10,7,3,5,0,3,7,10,12,7,-1,3],
	[0,1,4,7,8,7,4,1,0,7,13,12,8,7,4,-1],
	[12,7,3,-1,10,5,0,-1,7,3,0,-1,2,5,7,-1],
	[0,3,7,10,12,15,14,10,5,9,12,14,10,7,3,2],
	[0,-1,7,6,0,3,6,-1,8,7,3,0,6,-1,3,0],
	[0,12,0,7,1,13,1,8,3,15,3,10,6,12,8,7]
]
const FX={"sword":[260,42,.14],"bow":[870,280,.13],"spell":[310,1100,.23],"hit":[140,48,.18],
	"alert":[210,680,.4],"gain":[540,1020,.28],"bind":[350,1480,.45],"fall":[245,38,.85],"step":[180,60,.09]}
var cache:={}
var pool:=[]
var beat:=0
var until:=0.0
var track:=-1
var music:=true
var sound:=true

func _ready():
	for i in 12:
		var p:=AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)

func play_tone(start:float,finish:float,length:float,volume:float):
	var key:=Vector3(start,finish,length)
	if not cache.has(key):
		var wave:=AudioStreamWAV.new()
		wave.format=AudioStreamWAV.FORMAT_16_BITS
		wave.mix_rate=22050
		var count:=int(length*wave.mix_rate)
		var data:=PackedByteArray()
		data.resize(count*2)
		var phase:=0.0
		for i in count:
			var f:=float(i)/count
			phase=fmod(phase+lerpf(start,finish,f)/wave.mix_rate,1.0)
			var sample:float=(absf(phase-.5)*4-1)*.72+(.22 if phase<.3 else -.22)
			data.encode_s16(i*2,int(29000*sample*minf(1,f*30)*(1-f)))
		wave.data=data
		cache[key]=wave
	for p in pool:
		if not p.playing:
			p.stream=cache[key]
			p.volume_db=volume
			p.play()
			break

func cue(id:String):
	if not sound:return
	var spec:Array=FX[id]
	play_tone(spec[0],spec[1],spec[2],-13)

func scene(index:int):
	if track!=index:
		track=index
		beat=0
		until=0.0

func _process(dt:float):
	if not music or track<0:return
	until-=dt
	if until>0:return
	until+=.135 if track==6 else .24 if track==0 else .195
	var base:float=[220,146.83,196,246.94,174.61,130.81,164.81][track]
	var step:int=LEADS[track][beat%16]
	var key:int=[0,-5,-2,-7][(beat>>4)%4]
	if step>=0:
		var hz:=base*pow(2,(step+key)/12.0)
		play_tone(hz,hz,.31,-24)
	if beat%4==0:
		var bass:=base*.5*pow(2,key/12.0)
		play_tone(bass,bass,.64,-21)
	if track==6 and beat%2==0:play_tone(100,32,.12,-18)
	beat=(beat+1)%64
