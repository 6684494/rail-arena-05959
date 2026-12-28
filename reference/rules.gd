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

func event(s,i,what):
	var msg=("青 · " if i==0 else "橙 · ")+what
	s.last=msg
	s.events.push_front([s.t,msg])
	if s.events.size()>5:s.events.pop_back()

func prepare(f,k,dir):
	f.guard=0
	f.step=0
	var press=k & (~f.held)
	f.held=k
	f.flash=maxi(0,f.flash-1)
	if f.stun>0:
		f.stun-=1
		return
	if f.action!=0 and f.age>=MOVES[f.action].last:
		f.action=0
		f.age=0
		f.spent=false
	if f.action==0:
		var w=3 if press&DRIVE else (2 if press&KICK else (1 if press&JAB else 0))
		if w and f.sp>=MOVES[w].cost and (w!=3 or f.charge>=2):
			f.sp-=MOVES[w].cost
			if w==3:f.charge-=2
			f.action=w
			f.age=0
			f.spent=false
		elif k&(LOW|HIGH):
			f.guard=LOW if k&LOW else HIGH
		else:
			f.sp=mini(60,f.sp+2)
			f.step=6*(int((k&RIGHT)>0)-int((k&LEFT)>0))
	if f.action:
		f.age+=1
		if f.action==3 and f.age>=5 and f.age<=11:f.step=dir*12
	f.x+=f.step

func spread(p,locks):
	var left=p[0]
	var right=p[1]
	var overlap=SPACE-(right.x-left.x)
	if overlap<=0:return
	if locks[0] and not locks[1]:
		right.x=left.x+SPACE
	elif locks[1] and not locks[0]:
		left.x=right.x-SPACE
	else:
		var d=int(overlap/2.0)
		left.x-=d
		right.x+=overlap-d

func strike(a,b):
	if a.action==0 or a.spent:return 0
	var m=MOVES[a.action]
	if a.age<m.open or a.age>m.close or abs(a.x-b.x)>m.reach:return 0
	a.spent=true
	if b.guard!=m.guard:return 1
	return 2 if b.sp>=m.block else 3

func impact(s,i,kind,move):
	if not kind:return
	var a=s.p[i]
	var b=s.p[1-i]
	var dir=1 if i==0 else -1
	var m=MOVES[move]
	b.flash=7
	if kind==2:
		b.sp-=m.block
		b.charge=mini(3,b.charge+1)
		b.x+=dir*8
		b.stopped+=1
		b.note="格挡"
		event(s,1-i,"格挡 "+m.label)
		return
	b.hp=maxi(0,b.hp-m.hurt)
	b.x+=dir*m.push
	b.stun=m.stun+(6 if kind==3 else 0)
	b.guard=0
	b.action=0
	b.age=0
	b.spent=false
	if kind==3:b.sp=0
	b.note=("破防 " if kind==3 else "")+"−"+str(m.hurt)
	a.landed+=1
	a.charge=mini(3,a.charge+1)
	a.chain=a.chain+1 if s.t-a.last_hit<=30 else 1
	a.best=maxi(a.best,a.chain)
	a.last_hit=s.t
	event(s,i,m.label+" "+b.note)

func finish(s):
	var a=s.p[0]
	var b=s.p[1]
	var out_a=a.x<MIN_X or a.hp==0
	var out_b=b.x>MAX_X or b.hp==0
	if out_a or out_b:
		s.end="平局" if out_a and out_b else ("橙方胜" if out_a else "青方胜")
		s.reason="双倒" if out_a and out_b else ("击倒" if a.hp==0 or b.hp==0 else "出界")
	elif s.t>=LIMIT:
		s.end="平局" if a.hp==b.hp else ("青方胜" if a.hp>b.hp else "橙方胜")
		s.reason="读秒"

func advance(s,blue,orange):
	if s.end!="":return s
	var rail=next_brake(s.t)
	s.t+=1
	s.pulse=maxi(s.pulse-1,0)
	for i in 2:prepare(s.p[i],[blue,orange][i],1 if i==0 else -1)
	spread(s.p,[false,false])
	# Impact contacts are sampled together. The first interruption cannot erase a trade.
	var kinds=[strike(s.p[0],s.p[1]),strike(s.p[1],s.p[0])]
	var attacks=[s.p[0].action,s.p[1].action]
	for i in 2:impact(s,i,kinds[i],attacks[i])
	if s.t==rail[0]:
		s.sign=rail[1]
		s.pulse=12
		var fixed=[false,false]
		for i in 2:
			var f=s.p[i]
			if f.guard==LOW and f.sp>=6:
				f.sp-=6
				f.anchored+=1
				fixed[i]=true
				event(s,i,"稳住车身")
			else:
				f.x+=s.sign*96
				event(s,i,"向左滑" if s.sign<0 else "向右滑")
		spread(s.p,fixed)
	finish(s)
	return s

# Orange only reads the previous step. Its attack queue is fixed and visible.
func plan(s):
	var f=s.p[1]
	var a=s.p[0]
	var gap=f.x-a.x
	var rail=next_brake(s.t)
	var phase=int(s.t/46.0)%6
	var pick=[JAB,KICK,JAB,DRIVE,KICK,JAB][phase]
	if pick==DRIVE and f.charge<2:pick=KICK
	if rail[0]-s.t<=4 and f.sp>=6:return [LOW,"稳住"]
	if gap>172 and f.x>420:return [LEFT,"逼近"]
	if s.t%46<9 and gap<205 and a.action!=0:return [LOW if a.action==2 else HIGH,"防守"]
	if s.t%46==12 or s.t%46==34:
		return [pick,"进攻"]
	return [LEFT if gap>162 else (RIGHT if f.sp<18 and f.x<1060 else 0),("直拳" if pick==JAB else ("扫腿" if pick==KICK else "冲锋"))]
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
