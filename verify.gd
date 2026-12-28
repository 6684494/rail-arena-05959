extends SceneTree
var checks=0
var failures=0
var g
func _init():call_deferred("run")
func must(ok,title):
	checks+=1
	if not ok:
		if failures<10:printerr("FAIL ",title)
		failures+=1
func key(w,k,down=true):
	var ev=InputEventKey.new()
	ev.keycode=k
	ev.pressed=down
	w._input(ev)
func click(w,x,y):
	var ev=InputEventMouseButton.new()
	ev.position=Vector2(x,y)
	ev.button_index=MOUSE_BUTTON_LEFT
	ev.pressed=true
	w._input(ev)
	ev.pressed=false
	w._input(ev)

func face(gap=145):
	var s=g.initial()
	s.p[0].x=500
	s.p[1].x=500+gap
	return s
func roll(s,n,a=0,b=0):
	for k in n:g.advance(s,a,b)
	return s
func move_table():
	var records=[]
	for j in 3:
		var cost=[12,18,22][j]
		var st=[5,10,13][j]
		var reach=[186,214,316][j]
		var limit=[14,25,33][j]
		for border in [0,1]:
			var s=face(reach+border)
			s.p[0].charge=2
			roll(s,st-1,16<<j)
			must(s.p[1].hp==100 and s.p[0].sp==60-cost,"R2 windup cost "+str(j))
			g.advance(s,16<<j,0)
			must(s.p[1].hp==(100 if border else [90,85,70][j]),"R2 reach/active "+str(j))
			must(s.p[0].charge==(2 if border else 3) if j!=2 else s.p[0].charge==(0 if border else 1),"R2 earned and spent meter")
			roll(s,limit+7,16<<j)
			must(s.p[0].landed==1-border and s.p[0].action==0,"R2 one contact and no held repeat")
		var short=face()
		short.p[0].sp=cost-1
		short.p[0].charge=2
		g.advance(short,16<<j,0)
		must(short.p[0].action==0 and short.p[0].charge==2,"R2 short stamina")
		for stance in [4,8]:
			for power in [7,8,11,12,17,18]:
				var s=face()
				s.p[0].charge=2
				s.p[1].sp=power
				roll(s,st,16<<j,stance)
				var b=s.p[1]
				records.append([j,stance,power,b.hp,b.sp,b.stun,b.charge])
				var right=stance==[4,8,4][j]
				var fee=[8,12,18][j]
				if right and power>=fee:
					must(b.hp==100 and b.sp==power-fee and b.charge==1 and b.stopped==1,"R3 block cost / meter")
				else:
					must(b.hp==[90,85,70][j] and b.charge==0 and b.stun==[7,10,14][j]+(6 if right else 0) and b.sp==(0 if right else power),"R3 break or wrong height")
	var close=face(122)
	roll(close,6,16,0)
	must(close.p[1].hp==90 and close.p[0].landed==1,"R2 no repeat in range")
	var late=face(191)
	roll(late,5,16,0)
	g.advance(late,0,1)
	must(late.p[1].hp==90,"R2 enters on last contact frame")
	var late2=face(191)
	roll(late2,6,16,0)
	g.advance(late2,0,1)
	must(late2.p[1].hp==100,"R2 beyond active window")
	var unready=face()
	unready.p[0].charge=1
	g.advance(unready,64,0)
	must(unready.p[0].action==0 and unready.p[0].charge==1,"R2 charge requires two")
	print("DEFENCE ",JSON.stringify(records))

func symmetric():
	var trade=face()
	trade.p[0].hp=10
	trade.p[1].hp=10
	roll(trade,5,16,16)
	must(trade.end=="平局" and trade.reason=="双倒" and trade.p[0].hp==0 and trade.p[1].hp==0,"R4 double knockout")
	var frozen=trade.duplicate(true)
	roll(trade,130,0,16)
	must(trade==frozen,"R4 frozen scoreboard")
	for diff in [-5,0,5]:
		var s=g.initial()
		s.t=1799
		s.p[0].hp=95+diff
		s.p[1].hp=95
		g.advance(s,0,0)
		must(s.end==("青方胜" if diff>0 else ("橙方胜" if diff<0 else "平局")) and s.reason=="读秒","R4 final health")
	var edge=face()
	edge.p[0].x=166
	g.advance(edge,1,0)
	must(edge.end=="","R4 boundary inclusive")
	g.advance(edge,1,0)
	must(edge.end=="橙方胜" and edge.reason=="出界","R4 one step out")
	var streak=face()
	roll(streak,16,16,0)
	g.advance(streak,0,0)
	roll(streak,5,16,0)
	must(streak.p[0].best==2 and streak.p[1].hp==80,"R2 release and chain")
	var total=0
	var hit=0
	var guard=0
	var seed=2437
	var choices=[0,0,1,2,2,4,4,8,8,16,32,64,2,0]
	for k in 100:
		var s=face(108+k*2)
		var rev=g.initial()
		rev.p[0].x=1440-s.p[1].x
		rev.p[1].x=1440-s.p[0].x
		for t in 95:
			seed=(seed*48271)%2147483647
			var a=choices[seed%choices.size()]
			seed=(seed*48271)%2147483647
			var b=choices[seed%choices.size()]
			if t%38<7:a=2;b=1
			g.advance(s,a,b)
			g.advance(rev,flip(b),flip(a))
			for i in 2:
				var f=rev.p[1-i].duplicate()
				f.held=flip(f.held)
				f.step=-f.step
				f.x=1440-f.x
				if not f==s.p[i]:
					must(false,"R4 asymmetric frame "+str([k,t,i]))
					return
			total+=1
		for p in s.p:
			hit+=p.landed
			guard+=p.stopped
	must(total==9500 and hit>100 and guard>10,"R4 mirror coverage")
	print("MIRROR ",JSON.stringify([total,hit,guard]))
func flip(v):return (v&124)|((v&1)<<1)|((v&2)>>1)

func brake():
	var before=g.initial()
	for t in range(1,96):
		g.advance(before,1 if t<=48 else 0,1)
		must(g.keys(t,0)==g.keys(t,1) and g.keys(t,0)==[1 if t<=48 else 0,1],"R5 independent prefix")
	must(before.p[0].x==222 and before.p[1].x==360,"R5 staging")
	var saved=[]
	for mask in 128:
		var s=before.duplicate(true)
		g.advance(s,mask,0)
		if not s.end:saved.append(mask)
		must(s.end=="" if ((mask&8) and ((mask&48)==0 or (mask&64))) else s.end=="橙方胜","R5 brake input "+str(mask))
	print("ANCHOR ",JSON.stringify(saved))
	var s=face()
	s.t=95
	s.p[0].sp=5
	s.p[1].sp=6
	g.advance(s,8,8)
	must(s.p[0].x==404 and s.p[1].x==645 and s.p[0].sp==5 and s.p[1].sp==0,"R5 anchor resource")
	s=face()
	s.t=239
	g.advance(s,0,0)
	must(s.p[0].x==596 and s.p[1].x==741 and g.next_brake(240)==[384,-1],"R5 alternating")
	for branch in 2:
		s=g.initial()
		var tape=[]
		var changes=[]
		for t in range(1,373):
			var pair=g.keys(t,branch)
			if g.keys(t,0)!=g.keys(t,1):changes.append(t)
			tape.append(pair)
			g.advance(s,pair[0],pair[1])
			if t==96:
				must(s.p[0].x==[222,126][branch] and s.p[0].sp==[54,60][branch] and s.p[1].x==[326,264][branch],"R5 brake resolution")
		must(changes==[96] and s==g.play(tape),"R5 single edit / replay")
		var row=[s.t,s.p[0].hp,s.p[1].hp,s.end,s.reason,s.p[0].best]
		must(row==[[372,30,0,"青方胜","击倒",3],[96,100,100,"橙方胜","出界",0]][branch],"R5 paired outcomes")
		print("PAIR ",JSON.stringify(row))

func ui():
	var w=load("res://main.tscn").instantiate()
	root.add_child(w)
	await process_frame
	w.set_physics_process(false)
	if not w.has_method("seek") or not w.has_method("take"):must(false,"R6 seek and take required");w.queue_free();return
	key(w,KEY_T)
	key(w,KEY_D)
	key(w,KEY_LEFT)
	w._physics_process(1.0/60.0)
	must(w.state.t==0,"R1 half frame")
	w._physics_process(1.0/60.0)
	must(w.state.p[0].x==516 and w.state.p[1].x==924,"R6 dual keyboard")
	key(w,KEY_D,false)
	key(w,KEY_LEFT,false)
	key(w,KEY_K)
	key(w,KEY_K,false)
	key(w,KEY_1)
	key(w,KEY_1,false)
	w._physics_process(1.0/30.0)
	must(w.tape[1]==[32,16],"R6 two short taps")
	key(w,KEY_SPACE)
	w._physics_process(0.2)
	must(w.state.t==2 and not w.playing,"R6 pause")
	click(w,268,859)
	must(w.cursor==95 and w.tape.size()==96,"R6 choose release")
	key(w,KEY_PERIOD)
	must(w.state.end=="橙方胜","R6 single step out")
	key(w,KEY_COMMA)
	key(w,KEY_ENTER)
	click(w,544,809)
	must(w.state.p[0].x==222 and w.state.p[1].x==326 and w.state.end=="" and w.tape[95]==[8,0],"R6 retake losing tape")
	key(w,KEY_F)
	click(w,1342,705)
	must(w.state.end=="青方胜" and w.state.t==372,"R6 seek end")
	click(w,720,764)
	must(w.state.t==186 and w.state.p[0].hp==75,"R6 midpoint")
	key(w,KEY_Z)
	must(w.tape.size()==156 and not w.replay and w.state==g.play(w.tape),"R6 trim suffix")
	key(w,KEY_H)
	must(w.help and not w.playing,"R7 tutorial")
	key(w,KEY_H)
	key(w,KEY_R)
	for t in 90:w._physics_process(1.0/30.0)
	must(w.state.p[0].hp<100 and w.state==g.play(w.tape),"R7 opponent hits idle player")
	w._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	must(not w.playing and w.held==[0,0],"R7 focus")
	var count=w.frame.size()
	w.build()
	w.build()
	must(count==w.frame.size() and count>100 and count<3500,"R7 stable scene rebuild")
	print("INPUT ",[w.state.t,w.state.p[0].hp,count])
	w.queue_free()

func run():
	g=load("res://rules.gd").new()
	var s=g.initial()
	g.advance(s,2,1)
	must(s.t==1 and s.p[0].x==516 and s.p[1].x==924,"R1 movement or unfinished solution")
	if failures:quit(1);return
	roll(s,43,2,1)
	must(s.p[1].x-s.p[0].x==104,"R1 separation")
	move_table()
	symmetric()
	brake()
	await ui()
	print("RESULT checks=",checks," failures=",failures)
	quit(1 if failures else 0)
