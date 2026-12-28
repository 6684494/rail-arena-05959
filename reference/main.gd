extends "res://arena.gd"
const ONE=[KEY_A,KEY_D,KEY_W,KEY_S,KEY_J,KEY_K,KEY_L]
const TWO=[KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_1,KEY_2,KEY_3]
var state=g.initial()
var held=[0,0]
var taps=[0,0]
var pointer=0
var buttons=[]
var tape=[]
var cursor=0
var playing=false
var replay=false
var two=false
var partial=0.0
var mode="单人"
var help=false
var dragging=false
var slow=false
var journal=false
var pages=[]
var page_idx=0
var bookmark={}
var lesson=-1

# A drill should never replace the player's own match without an explicit restart.
func save_match():
	if not bookmark.is_empty():return
	bookmark={"tape":tape.duplicate(true),"cursor":cursor,"replay":replay,"mode":mode,"two":two,"slow":slow}

func restore():
	if bookmark.is_empty():return
	var saved=bookmark
	bookmark={}
	tape=saved.tape
	two=saved.two
	mode=saved.mode
	slow=saved.slow
	lesson=-1
	seek(saved.cursor)
	replay=saved.replay
	build()

func frames_by_event():
	# Derive every row from ordinary input, even for rounds decided at the time limit.
	var rows=[]
	var sim=g.initial()
	for pair in tape:
		g.advance(sim,pair[0],pair[1])
		var notes=[]
		for evt in sim.events:
			if evt[0]!=sim.t:break
			notes.push_front(evt[1])
		if not notes.is_empty() or sim.end!="":
			var a=sim.p[0]
			var b=sim.p[1]
			var detail="  /  ".join(notes)
			if sim.end!="":detail+="   "+sim.reason
			rows.append({"n":sim.t,"points":[a.x,b.x],"stamina":[a.sp,b.sp],"life":[a.hp,b.hp],"contact":detail.strip_edges(),"end":sim.end})
		if sim.end!="":break
	return rows

func page_total():
	return maxi(1,int(ceil(pages.size()/7.0)))

func open_book():
	journal=true
	playing=false
	release_all()
	pages=frames_by_event()
	var n=0
	for k in pages.size():
		if pages[k].n<=cursor:n=k
	page_idx=int(n/7.0)
	build()

func pair_text(x):
	return str(x[0])+"  /  "+str(x[1])

func book():
	buttons.clear()
	box(0,0,1440,900,"#060a1edb")
	box(92,59,1256,782,INK,26,"#637896",2)
	label("关键帧战报",146,125,32,CYAN,true)
	label("取自双侧操作记录，点击一行可回到当帧。",145,166,19,ICE)
	button("journal","返回   I",1133,92,156,51,CYAN,19)
	stroke(145,191,1294,191,"#455372",2)
	var col=[187,282,824,1012,1203]
	for k in col.size():
		label(["帧","事件","位置","耐力","生命"][k],col[k],230,17,MUT,true,0 if k==1 else 1)
	if pages.is_empty():
		label("尚无命中、格挡或急刹记录",720,420,26,ICE,true,1)
		label("按 I 返回，再按 F 加载急刹演练。",720,472,20,MUT,false,1)
	for k in 7:
		var at=7*page_idx+k
		if at>=pages.size():break
		var row=pages[at]
		var y=249+60*k
		var current=row.n==cursor
		box(142,y,1154,53,"#23475b" if current else ("#202e4d" if k%2==0 else "#1c2945"),9,CYAN if current else "",2)
		var tone=GOLD if row.end!="" else (CYAN if current else ICE)
		label("%04d"%row.n,col[0],y+33,18,tone,true,1)
		var h=row.contact
		label(h,col[1],y+34,18 if h.length()<25 else 15,tone,true)
		for j in 3:label(pair_text([row.points,row.stamina,row.life][j]),col[j+2],y+33,17,ICE,true,1)
		buttons.append([Rect2(142,y,1154,53),"seek_"+str(row.n)])
	label("数值从左到右为青方、橙方。位置在 160 与 1280 的黄线之内安全，压线有效。",148,705,18,MUT)
	button("earlier","上一页   ←",146,744,162,54)
	button("later","下一页   →",323,744,162,54)
	label("第 %d / %d 页　·　共 %d 帧事件"%[page_idx+1,page_total(),pages.size()],541,780,19,ICE,true)
	label("当前  %04d  帧"%cursor,1286,780,19,GOLD,true,2)

func book_action(id):
	if id=="journal":
		journal=false
	elif id=="earlier":page_idx=maxi(0,page_idx-1)
	elif id=="later":page_idx=mini(page_total()-1,page_idx+1)
	elif id.begins_with("seek_"):
		journal=false
		seek(int(id.substr(5)))
	build()


func release_all():
	held=[0,0]
	taps=[0,0]
	pointer=0
	dragging=false

func new_game(local=false):
	bookmark={}
	journal=false
	slow=false
	lesson=-1
	playing=true
	two=local
	mode="双人" if two else "单人"
	tape=[]
	replay=false
	cursor=0
	partial=0.0
	help=false
	state=g.initial()
	release_all()
	build()

func demo(which):
	save_match()
	lesson=which
	playing=false
	replay=true
	two=true
	mode="急刹 • 低防" if which==0 else "急刹 • 松手"
	tape=[]
	var temp=g.initial()
	for n in range(1,g.LIMIT+1):
		var pair=g.keys(n,which)
		tape.append(pair)
		g.advance(temp,pair[0],pair[1])
		if temp.end!="":break
	seek(95)

func seek(n):
	playing=false
	release_all()
	replay=not tape.is_empty()
	cursor=clampi(n,0,tape.size())
	state=g.play(tape.slice(0,cursor))
	partial=0.0
	build()

func take():
	if state.end!="":return
	tape=tape.slice(0,cursor)
	replay=false
	playing=false
	mode="双人接管" if two else "单人接管"
	release_all()
	build()

func advance():
	if state.end!="":
		playing=false
		return
	var command
	if replay:
		if cursor>=tape.size():
			playing=false
			return
		command=tape[cursor]
	else:
		command=[held[0]|taps[0]|pointer,(held[1]|taps[1]) if two else g.ai(state)]
		tape.append(command)
	taps=[0,0]
	g.advance(state,command[0],command[1])
	cursor+=1
	if state.end!="" or (replay and cursor==tape.size()):playing=false
	build()

func _physics_process(dt):
	if not playing or help or journal:return
	partial+=dt*(0.25 if slow else 1.0)
	while partial>=1.0/30.0-0.0000001 and playing:
		partial-=1.0/30.0
		advance()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		playing=false
		release_all()
		build()

func action(id):
	if journal:
		book_action(id)
		return
	if id=="help":
		help=not help
		playing=false
		release_all()
		build()
		return
	if help:return
	match id:
		"restore":restore()
		"slow":slow=not slow
		"journal":open_book()
		"play":
			if state.end!="" or (replay and cursor==tape.size()):seek(0)
			playing=not playing
			partial=0.0
		"solo":new_game(false)
		"local":new_game(true)
		"step":
			playing=false
			advance()
		"rewind":seek(cursor-1)
		"undo":
			seek(maxi(0,cursor-30))
			take()
		"take":take()
		"end":seek(tape.size())
		"left":demo(0)
		"right":demo(1)
		"switch":
			demo(1 if lesson==0 else 0)
			seek(96)
	build()

func hit_bar(u):
	seek(int(round((u-46)/1348.0*tape.size())))
	dragging=true

func _input(e):
	if e is InputEventMouseMotion and dragging:
		hit_bar(e.position.x)
		return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if not e.pressed:
			pointer=0
			dragging=false
			return
		if not (help or journal) and e.position.y>748 and e.position.y<781 and not tape.is_empty():
			hit_bar(e.position.x)
			return
		for b in buttons:
			if b[0].has_point(e.position):
				if typeof(b[1])==TYPE_INT:
					if not replay and state.end=="":
						pointer=b[1]
						taps[0]|=pointer
						if not playing:advance()
				else:action(b[1])
				return
	if not e is InputEventKey or e.echo:return
	var k=e.keycode
	if journal:
		if e.pressed:
			if k in [KEY_I,KEY_ESCAPE]:action("journal")
			elif k==KEY_LEFT:action("earlier")
			elif k==KEY_RIGHT:action("later")
		return
	if help:
		if e.pressed and k in [KEY_H,KEY_ESCAPE]:action("help")
		return
	if e.pressed:
		var controls={KEY_I:"journal",KEY_B:"restore",KEY_V:"slow",KEY_SPACE:"play",KEY_R:"solo",KEY_T:"local",KEY_PERIOD:"step",KEY_COMMA:"rewind",KEY_ENTER:"take",KEY_Z:"undo",KEY_F:"left",KEY_G:"right",KEY_END:"end",KEY_H:"help",KEY_ESCAPE:"help"}
		if controls.has(k):
			action(controls[k])
			return
	for i in 2:
		var kx=[ONE,TWO][i].find(k)
		if kx>=0 and not replay and state.end=="":
			if e.pressed:
				held[i]|=1<<kx
				taps[i]|=1<<kx
			else:held[i]&=~(1<<kx)

func button(id,title,x,y,w,h,accent="",size=17):
	var active=accent!=""
	buttons.append([Rect2(x,y,w,h),id])
	box(x,y,w,h,accent if active else "#253250",8)
	label(title,x+w/2.0,y+h/2.0+size*0.36,size,INK if active else ICE,true,1)

func guide():
	box(0,0,1440,900,"#090d21d9")
	buttons.clear()
	box(200,86,1040,728,INK,24,"#59668a",2)
	label("驾驶舱   /   对战手册",255,154,32,CYAN,true)
	label("目标是在 60 秒内把对手打出黄线，或把对手的生命值打到 0。时间到时生命多的一方赢。",255,206,20,ICE)
	var rows=[
		["移动与格挡","A / D 移动，W 高防挡直拳和冲锋，S 低防挡扫腿并抓地。"],
		["直拳  J","第 5–6 帧命中，伤害 10，消耗 12 耐力，射程 186。"],
		["扫腿  K","第 10–11 帧命中，伤害 15，消耗 18 耐力，射程 214。"],
		["冲锋  L","消耗 2 格蓄力和 22 耐力，突进后第 13–15 帧打出 30 伤害。"],
		["蓄力与破防","命中或挡住加 1 格。挡三招各耗 8 / 12 / 18 耐力，不足会破防。"],
		["急刹","倒数到 0 时按住 S，另耗 6 耐力。否则沿提示方向滑出 96 像素。"],
		["双人  T","橙方用方向键移动和防御，数字 1 / 2 / 3 出招。R 重开单人。"],
		["慢练与分支","空格暂停，按住方向或出招并按句号单步。拖时间线回看，回车接管。"],
		["急刹演练","F / G 到第 95 帧，句号推进。Z 退 30 帧接管，End 末帧。"],
		["复盘工具","V 切换四分之一速度，I 打开战报，B 回到演练前原局。"]]
	for i in rows.size():
		label(rows[i][0],255,263+i*46,20,GOLD,true)
		label(rows[i][1],462,263+i*46,19,ICE)
	button("help","返回  H",925,728,245,53,CYAN,20)
	label("每次攻击需要重新按键。空闲和走路时每帧恢复 2 耐力。",255,762,18,MUT)

func build():
	buttons=[]
	paint_arena(state)
	var over=state.end!=""
	if state.t==0 and not playing and not replay:
		box(501,230,438,78,"#101831ef",11)
		label("空格开打    ·    H 看出招表",720,263,24,ICE,true,1)
		label("击倒对手或将其逼出两侧黄线",720,292,17,GOLD,false,1)
	elif over:
		box(545,215,350,99,"#101831f5",14)
		label(state.end+"    /    "+state.reason,720,257,30,GOLD,true,1)
		label("命中 %d 比 %d   ·   青方最高 %d 连击"%[state.p[0].landed,state.p[1].landed,state.p[0].best],720,293,18,ICE,false,1)
	elif not playing:
		box(546,224,348,43,"#151730eb",7)
		label("回放暂停    /    可接管" if replay else "慢练    /    点招式走一帧",720,252,19,ICE,true,1)
	box(0,664,1440,236,INK)
	label(mode+"    /    "+("回看" if replay else ("进行中" if playing else ("结束" if over else "暂停"))),45,701,20,CYAN,true)
	label(("橙方  "+g.plan(state)[1] if not two else "橙方   ← → ↑ ↓    1 2 3"),45,732,17,MUT)
	var note=("%04d    "%state.events[0][0]+state.last) if not state.events.is_empty() else "黄线以外判负"
	if state.pulse==12:
		var left="抓稳" if state.p[0].guard==8 and state.events.any(func(e):return e[0]==state.t and e[1]=="青 · 稳住车身") else "滑动"
		var right="抓稳" if state.p[1].guard==8 and state.events.any(func(e):return e[0]==state.t and e[1]=="橙 · 稳住车身") else "滑动"
		note="%04d    青方%s    /    橙方%s"%[state.t,left,right]
	if state.t==95 and replay:note="下一帧 急刹 · 低防耗 6 耐力"
	label(note,360,702,20,GOLD,true)
	label("拖动时间线回放     •     回车接管双侧操作" if two else "拖动时间线回放    •    回车接管青方",360,733,16,MUT)
	button("play",("暂停" if playing else ("重看" if over else ("播放" if replay else "开打")))+"  空格",760,683,155,54,CYAN,19)
	button("rewind","上一帧",925,683,101,54)
	button("step","下一帧",1036,683,101,54)
	button("take","接管",1147,683,100,54,GOLD if replay and not over else "")
	button("end","看结局",1257,683,137,54)
	box(46,760,1348,6,"#364666",3)
	var span=1348.0*cursor/maxi(1,tape.size())
	if span>0:box(46,760,span,6,CYAN,3)
	for k in range(96,tape.size()+1,144):box(45+1348.0*k/tape.size(),754,3,18,GOLD,1)
	oval(46+span,763,8,8,ICE)
	var titles=["A   左移","D   右移","W   高防","S   低防","J   直拳","K   扫腿","L   冲锋"]
	for i in 7:
		var down=(state.p[0].held & (1<<i))!=0
		button(1<<i,titles[i],46+i*149,790,139,45,CYAN if down else "")
	button("solo","单人   R",1090,790,143,45)
	button("local","双人   T",1243,790,151,45)
	button("left","看低防  F",46,845,150,42)
	button("right","看松手  G",206,845,150,42)
	button("switch","换第 96 帧",366,845,160,42)
	button("undo","退 30 帧接管  Z",536,845,180,42)
	button("slow","慢放  V" if not slow else "速度  ¼×  V",727,845,149,42,CYAN if slow else "")
	button("journal","战报  I",886,845,144,42)
	if not bookmark.is_empty():
		button("restore","回原局   B",1041,845,172,42,GOLD)
	else:
		label("低防抗急刹耗 6",1127,872,16,MUT,true,1)
	button("help","出招表  H",1226,845,168,42,GOLD)
	if help:guide()
	if journal:book()
	queue_redraw()
