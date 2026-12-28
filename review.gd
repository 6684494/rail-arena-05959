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

# Extra checks for the enhanced viewer, never required of the learner.
func tap(w,k):
	key(w,k)
	key(w,k,false)

func slow_and_overlay(w):
	tap(w,KEY_I)
	must(w.journal and w.pages.is_empty() and w.page_total()==1,"empty book")
	tap(w,KEY_RIGHT)
	click(w,539,809)
	must(w.page_idx==0 and w.tape.is_empty() and w.journal,"book blocks the controls underneath")
	tap(w,KEY_ESCAPE)
	tap(w,KEY_T)
	key(w,KEY_D)
	key(w,KEY_LEFT)
	tap(w,KEY_V)
	for i in 7:w._physics_process(1.0/60.0)
	must(w.slow and w.cursor==0,"quarter speed has no early frame")
	w._physics_process(1.0/60.0)
	must(w.cursor==1 and w.tape==[[2,1]],"quarter speed advances once in eight clock ticks")
	click(w,810,868)
	for i in 4:w._physics_process(1.0/60.0)
	must(not w.slow and w.cursor==3,"button restores normal time")
	key(w,KEY_J)
	click(w,966,868)
	must(w.journal and w.held==[0,0] and w.taps==[0,0] and not w.playing,"opening report releases both sets of keys")
	for k in [KEY_F,KEY_B,KEY_H,KEY_R,KEY_V,KEY_SPACE,KEY_K]:tap(w,k)
	w._physics_process(2.0)
	must(w.cursor==3 and not w.slow and w.journal and not w.help,"modal report absorbs shortcuts")
	click(w,1200,116)
	must(not w.journal and not w.playing and w.state==g.play([[2,1],[2,1],[2,1]]),"report leaves game paused")
	tap(w,KEY_V)
	tap(w,KEY_SPACE)

func transitions(w):
	var original=w.state.duplicate(true)
	var recorded=w.tape.duplicate(true)
	tap(w,KEY_F)
	must(w.cursor==95 and w.bookmark.tape==recorded,"first lesson snapshots match")
	tap(w,KEY_PERIOD)
	must(w.cursor==96 and w.state.p[0].sp==54 and w.state.p[0].x==222,"grip")
	click(w,450,862)
	must(w.cursor==96 and w.state.p[0].x==126 and w.state.end=="橙方胜","contrast without guard")
	tap(w,KEY_I)
	must(w.pages.size()==1 and w.pages[0].life==[100,100] and w.pages[0].points==[126,264] and w.pages[0].contact.contains("出界"),"exit at full health")
	click(w,610,262)
	must(w.cursor==96 and not w.journal and w.state.reason=="出界","jump to final event")
	tap(w,KEY_COMMA)
	tap(w,KEY_ENTER)
	click(w,544,809)
	must(not w.replay and w.state.end=="" and w.tape[95]==[8,0] and w.state.p[1].x==326,"replace one input after exit")
	tap(w,KEY_G)
	tap(w,KEY_F)
	tap(w,KEY_V)
	click(w,1120,863)
	must(w.bookmark.is_empty() and not w.playing and not w.replay and w.two and w.slow,"restore paused local match and original clock")
	must(w.tape==recorded and w.state==original and w.cursor==3,"branch did not rewrite saved position")
	must(w.held==[0,0] and w.taps==[0,0] and w.pointer==0,"lesson cannot inject keys")
	tap(w,KEY_B)
	tap(w,KEY_PERIOD)
	must(w.cursor==4 and w.tape[3]==[0,0],"restore is single use and continuation is neutral")

func inspect_log(w):
	tap(w,KEY_R)
	tap(w,KEY_F)
	tap(w,KEY_END)
	var log_input=w.tape.duplicate(true)
	tap(w,KEY_I)
	var targets=[96,101,116,140,166,186,217,240,255,277,300,315,353,372]
	must(w.pages.size()==14 and w.page_idx==1 and w.page_total()==2,"open on current page")
	tap(w,KEY_RIGHT)
	must(w.page_idx==1,"no wrap after last page")
	click(w,201,759)
	tap(w,KEY_LEFT)
	must(w.page_idx==0 and w.journal and w.cursor==372,"page arrows do not scrub timeline")
	must(w.pages[3].contact.contains("冲锋拳") and w.pages[3].life==[100,50],"drive row")
	must(w.pages[7].contact.count(" / ")==2 and w.pages[7].points==[458,588],"simultaneous strike and brake share a row")
	must(w.pages[-1].end=="青方胜" and w.pages[-1].life==[30,0],"final knockout row")
	for i in targets.size():
		var f=targets[i]
		if not w.journal:tap(w,KEY_I)
		if i==7:click(w,400,766)
		var row=w.pages[i]
		must(row.n==f and w.page_idx==int(i/7.0),"row number "+str(f))
		click(w,841,267+(i%7)*60)
		var expected=g.play(log_input.slice(0,f))
		must(not w.journal and w.cursor==f and w.tape==log_input and w.state==expected and w.replay and not w.playing,"seek replay "+str(f))
		for j in 2:
			var p=expected.p[j]
			must([p.hp,p.sp,p.x]==[row.life[j],row.stamina[j],row.points[j]],"report at "+str([f,j]))
	print("REPORT ",JSON.stringify(targets))
	tap(w,KEY_I)
	tap(w,KEY_LEFT)
	click(w,291,435)
	tap(w,KEY_Z)
	tap(w,KEY_I)
	must(w.cursor==110 and w.pages.size()==2 and w.pages[1].n==101,"trimmed timeline has no stale events")
	tap(w,KEY_I)
	tap(w,KEY_T)
	must(w.bookmark.is_empty() and w.tape.is_empty() and not w.slow,"new match clears lesson and speed")

func long_round(w):
	# Both players standing still must reach the decision after 12 alternating brakes.
	w.tape=[]
	for i in 1800:w.tape.append([0,0])
	w.seek(1800)
	must(w.state.reason=="读秒" and w.state.end=="平局","limit decision")
	tap(w,KEY_I)
	must(w.pages.size()==13 and w.pages[12].n==1800 and w.pages[12].contact=="读秒","clock is a meaningful final row")
	for j in 12:
		must(w.pages[j].n==96+j*144 and w.pages[j].points==([414,834] if j%2==0 else [510,930]),"clock brake "+str(j))
	click(w,532,560)
	must(not w.journal and w.cursor==1800,"clock row reachable")
	w.seek(923)
	var before=w.state.duplicate(true)
	tap(w,KEY_G)
	tap(w,KEY_B)
	must(w.replay and w.cursor==923 and w.tape.size()==1800 and w.state==before and not w.playing,"return to scrubbed game with future frames intact")
	tap(w,KEY_END)
	must(w.state.t==1800 and w.state.end=="平局","full history still plays")
	tap(w,KEY_R)
	for i in 47:w._physics_process(1.0/30.0)
	var solo=w.state.duplicate(true)
	tap(w,KEY_F)
	tap(w,KEY_B)
	must(not w.two and not w.replay and w.state==solo and not w.playing,"resume solo")
	tap(w,KEY_PERIOD)
	must(w.tape[47]==[0,g.ai(solo)],"solo opponent resumes after drill")
	key(w,KEY_D)
	w._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	must(w.held==[0,0] and w.taps==[0,0] and not w.dragging,"focus loss releases presses")
	print("CLOCK 1800 frames, 12 brakes, 13 event rows, draw")

func run():
	g=load("res://rules.gd").new()
	var w=load("res://main.tscn").instantiate()
	root.add_child(w)
	await process_frame
	w.set_physics_process(false)
	slow_and_overlay(w)
	transitions(w)
	inspect_log(w)
	long_round(w)
	w.queue_free()
	print("BONUS checks=",checks," failures=",failures)
	quit(1 if failures else 0)
