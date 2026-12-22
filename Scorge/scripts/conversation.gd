extends RefCounted

# Advance only the person speaking. Ordinary save checkpoints carry the cursors.
static func next_line(data:Dictionary,key:String,lines:Array)->String:
	if not data.has("conversation"):data.conversation={}
	var n:int=data.conversation.get(key,0)
	data.conversation[key]=n+1
	return lines[n%lines.size()]

const TOWN=[
	["See that blue along the edge? Someone rushed the quench.","My daughter used to sleep through this hammer. I can't sleep without it.","Lay it flat. I'll show you where the last blow landed."],
	["We found a doorstep under the rubble. Built a house to fit it.","Every roof takes timber. Every winter takes a roof.","I keep the old street names. People still come home asking for them."],
	["Hold your hand out low. Let them come the last step.","Found a tooth in the feed pail. I'm keeping an eye on the fence.","The little ones sleep against the windmill wall. They like the hum."],
	["Lift the cork. Real bitterroot makes your eyes water.","One bottle for the road. Another for the walk you didn't plan on.","Silas sent me six empty jars and an apology. Again."],
	["I can tell a gate coin by the nick it leaves in my thumb.","My first vault was a soup pot. Best lock I ever owned.","I keep the ledger in ink. Chalk is too kind to a debtor."],
	["I found two maps of the same floor. Even the doors disagree.","Someone keeps crossing out the names of the dead in my book.","I leave a blank page after every hunter. I've needed more than one."],
	["Wet boots by the fire. Swords under the bench, please.","I still set a place for the night watch. Old habit.","Hear the kettle? That's the only whistle I want to hear tonight."],
	["Oil the buckles before you pack that away.","If the lid sticks, lift the left corner. It's older than the walls.","Leave yourself something you'd be glad to find on a bad morning."],
	["Follow the seam of light. The voices tend to wander.","The frost comes through first. Then I know which gate is waking.","Keep your eyes open when you cross. Count the worlds if you can."]]

static func town(g,i:int,first:String)->String:
	var choices=[first]+TOWN[i]
	var d:Dictionary=g.d
	var quarry=g.record.find_hunter(d.get("quarry",-1))
	if quarry and i in [0,5,8]:
		if i==0 and quarry.stolen:choices.insert(1,"I'd know that %s anywhere. Bring it back from %s."%[quarry.stolen.back().name,quarry.name])
		if i==5:choices.insert(1,"I've marked every sighting of %s in red. We're low on ink."%quarry.name)
		if i==8:choices.insert(1,"%s was seen in the %s. Still going?"%[quarry.name,g.REGIONS[quarry.region]])
	if i==4 and d.bank>0:choices.insert(1,"%d gold, all accounted for. You can stop counting over my shoulder."%d.bank)
	if i==2 and d.farm:choices.insert(1,"Your lot hear you coming from the square. Look at those ears.")
	if i==1 and d.get("residents",[]):choices.insert(1,"We're setting another place at supper thanks to you.")
	return next_line(d,"town"+str(i),choices)

const CAMP=[
	["Give me a steady light. I can mend the rest.","Hear that dull note? There's a crack under the grip."],
	["Mara gets a shop. I get this fine piece of canvas.","Keep your voice down. I've lost two good mules on this road."],
	["Seal it tight. Things with too many legs like the hinges.","The chest came through with snow on it once. In midsummer."],
	["Let me see your hands. Both of them.","Breathe out slowly. Watch the flame if you have to."],
	["If the line breaks, we make for the stairs. Stay clear of the tents.","I count heads every time the fire gutters. Stand where I can see you."]]
const WATCH=["Hear the drip stop? That's when I draw steel.","Sand keeps filling the tracks. Watch for shadows instead.","I wrap the bell in wool. Bare metal sticks to skin here.","Those roots have moved since we pitched the tents.","Someone answered roll call from an empty house."]
const RESCUE=["The wings go quiet when they land. Clear the way to the stairs.","I can walk. Just clear a path to the stairs before the sand shifts.","I can barely feel my feet. Clear the stairs and I'll follow.","The vines hid me. Clear the path to the stairs while I can still move.","They keep knocking. Please clear the way to the stairs."]
const HOME=[
	["The rain on these roofs sounds like wings. I sleep with the shutters open.","I took up bell work. It's good to know where a sound comes from."],
	["I used to dream of cold water. Now I get to complain about the rain.","I shook out my coat yesterday. Still enough sand for an hourglass."],
	["I knit two pairs of gloves. Gave the spare to the gate watch.","The first hot cup I held here hurt worse than the cold."],
	["I trim every vine that touches my window. Even the roses.","A sapling came up by the well. I checked its roots twice."],
	["I know the names of everyone on this street. I like hearing them answer.","I used to dread footsteps at night. Now I know the baker's tread."]]

static func resident(g,person:Dictionary)->String:
	var key="resident"+str(person.get("seed",person.name))
	for i in g.REGIONS.size():
		if person.origin.begins_with(g.REGIONS[i]):
			return next_line(g.d,key,[person.line]+HOME[i])
	return person.line
