extends RefCounted
# The world uses screen-space x, one transition per 1/30 s. All inputs are masks.
const LEFT=1
const RIGHT=2
const HIGH=4
const LOW=8
const JAB=16
const KICK=32
const DRIVE=64
const WIDTH=1440
const MIN_X=160
const MAX_X=1280
const SPACE=104
const LIMIT=1800
const MOVES=[
	{},
	{"label":"直拳","cost":12,"open":5,"close":6,"last":14,"reach":186,"hurt":10,"push":26,"stun":7,"block":8,"guard":HIGH},
	{"label":"扫腿","cost":18,"open":10,"close":11,"last":25,"reach":214,"hurt":15,"push":52,"stun":10,"block":12,"guard":LOW},
	{"label":"冲锋拳","cost":22,"open":13,"close":15,"last":33,"reach":232,"hurt":30,"push":136,"stun":14,"block":18,"guard":HIGH}]
func player(x):
	return {"x":x,"hp":100,"sp":60,"charge":0,"action":0,"age":0,"spent":false,"guard":0,"stun":0,"held":0,"step":0,"landed":0,"stopped":0,"anchored":0,"flash":0,"note":"","chain":0,"last_hit":-80,"best":0}
func initial():
	return {"t":0,"p":[player(510),player(930)],"end":"","reason":"","pulse":0,"sign":0,"last":"候场","events":[]}
func next_brake(t):
	var n=0 if t<96 else 1+int((t-96)/144.0)
	return [96+n*144,-1 if n%2==0 else 1]

# TODO implement all transitions and input replay using the contracts in brief.md.
func advance(s,blue,orange):return s
func plan(s):return [0,"练习"]
func ai(s):return plan(s)[0]
# This drill is a tape of two ordinary controllers. No edits to state.
func keys(t,mode):
	var a=LEFT if t<=48 else 0
	var b=LEFT if t<=95 else 0
	if t==96 and mode==0:a=LOW
	if t>96:
		if t in [97,112,171,186,236,251,296,311,368]:a=JAB
		elif t in [128,204,267,328]:a=DRIVE
		elif t in [167,168,169,170,232,233,234,235,365,366,367]:a=HIGH
		else:a=RIGHT
		if t in [99,115,134,177,208,268,297,344]:b=KICK
		elif t in [162,227,359]:b=JAB
		elif t>=140:b=LEFT
	return [a,b]
func play(tape):
	var s=initial()
	for k in tape:advance(s,k[0],k[1])
	return s
