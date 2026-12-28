extends "res://paper.gd"
const Book=preload("res://rules.gd")
var g=Book.new()
const INK="#111831"
const ICE="#eaf5ff"
const MUT="#99adca"
const CYAN="#48eed1"
const RED="#ff785d"
const GOLD="#ffe18a"
const GROUND=596

func beam(x,y,xx,yy,thick,c):
	stroke(x,y,xx,yy,c,thick)
	oval(x,y,thick/2.0,thick/2.0,c)
	oval(xx,yy,thick/2.0,thick/2.0,c)

func sky(t):
	var tones=["#353573","#504589","#785291","#9b5b88","#cc7185","#ed8579","#ffab78","#ffcc86"]
	for i in 8:box(0,124+49*i,1440,50,tones[i])
	var x=830-t%3600*0.02
	oval(x,351,148,148,"#ffac7e42")
	oval(x,351,125,125,"#ffcd8842")
	oval(x,351,106,106,"#ffebac")
	for j in 5:box(x-101,355+j*17,202,3+j,["#cb7185","#d47882","#ea8579","#fa9679","#ffaa78"][j])
	for i in 33:
		var cx=posmod(i*173-int(t/3.0),1820)-200
		var cy=179+posmod(i*71,206)
		shape([[cx,cy],[cx+44,cy-4],[cx+60,cy-10],[cx+143,cy-6],[cx+196,cy],[cx+70,cy+3]],"#ffc39d56")
	for i in 29:
		var k=posmod(i*54-int(t/4.0),1566)-62
		var h=55+posmod(i*i*29,137)
		box(k,505-h,49,150,"#975a7e")
		if i%3==2:box(k+14,496-h,25,10,"#975a7e")
		for w in 3:box(k+4+w*14,512-h,9,2,"#ffce9766")
	# Tied arch, through truss and distant express.
	for u in [0,1440]:
		var d=1 if u==0 else -1
		for i in range(0,11):
			var x1=u+i*72*d
			var y1=240+1.8*i*i
			var x2=x1+72*d
			var y2=240+1.8*(i+1)*(i+1)
			stroke(x1,y1,x2,y2,"#604570",7)
			stroke(x1,y1,x1,460,"#604570",3)
		box(u+d*146,190,21,284,"#52436d")
		box(u+d*146+2,193,12,3,GOLD)
		stroke(u+d*156,210,u+d*485,463,"#514168",5)
		stroke(u+d*156,210,u+d*327,463,"#514168",3)
	box(0,451,1440,24,"#493b67")
	box(0,452,1440,3,"#e8a592")
	for j in 6:
		var u=posmod(1710+j*100+t*3,2130)-130
		box(u,426,96,25,"#874e71",6)
		for i in 5:box(u+7+i*17,431,12,10,"#ffe097",2)
	for i in 15:
		var k=posmod(i*108-t*2,1620)-108
		var h=61+posmod(i*67,84)
		box(k,580-h,98,h,"#423662")
		for w in 4:
			box(k+10+w*22,589-h,12,10,"#f9a782" if (i+w)%4==0 else "#675079",1)
			box(k+10+w*22,609-h,12,10,"#f9a782" if (i+w)%3==0 else "#675079",1)
	box(0,507,1440,69,"#231f45")
	for i in 13:
		var k=posmod(i*132-t*8,1716)-132
		stroke(k,509,k+100,576,"#53416c",8)
		box(k,493,6,82,"#25233e")
		box(k+13,540,32,3,"#ffda8e")
	box(0,498,1440,6,"#2b244a")
	stroke(0,181,1440,147,"#1b233f",4)
	stroke(0,202,1440,152,"#1b233f",2)
	for i in 7:
		var k=posmod(i*246-t*4,1722)-64
		stroke(k,182-k*0.024,k,201-k*0.035,"#242544",2)
	for j in 4:
		var bx=posmod(522+32*j+int(t/2.0),1536)-25
		var by=269-9*j+9*(j%2)
		stroke(bx-7,by-3,bx,by+2,"#44324f",2)
		stroke(bx,by+2,bx+7,by-4,"#44324f",2)

func roof(s):
	box(0,574,1440,110,"#151932")
	shape([[132,551],[1308,551],[1380,620],[60,620]],"#494468")
	stroke(134,551,1308,551,"#edaa9b",5)
	for i in 23:
		var px=160+i*51
		stroke(px,557,px+int((px-720)*0.10),614,"#393657",3)
	for side in [0,1]:
		var px=75 if side==0 else 1281
		for j in 5:
			var sx=px+j*14
			shape([[sx,612],[sx+9,612],[sx+48*(1-side*2),556],[sx+48*(1-side*2)-9,556]],"#ffb060")
		var edge=160 if side==0 else 1280
		stroke(edge,491,edge,615,"#ff8468",3)
		oval(edge,490,7,7,RED)
		oval(edge,490,17,17,"#ff785d44")
	box(56,616,1328,46,"#262944",7)
	box(61,617,1318,5,"#99a0b9")
	box(59,633,1320,4,"#ee755d")
	for i in 13:
		var px=111+i*99
		box(px,644,63,14,"#10152c",4)
		box(px+3,646,43,3,"#546080",1)
	box(568,620,304,39,INK,5)
	label("N° 07    /    环城高架    •    末班专列",720,646,16,"#ffdfb0",true,1)
	var rail=g.next_brake(s.t)
	var diff=rail[0]-s.t
	var active=s.pulse>0
	var arrow=rail[1] if not active else s.sign
	var danger=diff<=30 or active
	var text="制动中" if active else "%d 帧后急刹"%diff
	var cue=("#ff735c" if danger else "#fcda89")
	box(546,162,348,46,"#13152de8",8,cue,2)
	label(("向左滑" if arrow<0 else "向右滑")+"   /   "+text,720,192,21,cue,true,1)
	var ax=577 if arrow<0 else 861
	shape([[ax+10*arrow,185],[ax-6*arrow,176],[ax-6*arrow,194]],cue)
	for i in 2:
		for j in 3:
			var x=186+1005*i+j*31
			var off=16*arrow
			var c="#ffdf87" if danger else "#ffd19b88"
			stroke(x,524,x+off,533,c,4)
			stroke(x,542,x+off,533,c,4)

func mech(f,i,t):
	var col=CYAN if i==0 else RED
	var body="#167e89" if i==0 else "#bd3b47"
	var dark="#184964" if i==0 else "#782c48"
	var outline="#101631"
	var d=1 if i==0 else -1
	var x=f.x
	var y=GROUND
	var down=f.hp<=0
	var punch=f.action==1 or f.action==3
	var kick=f.action==2
	var age=f.age
	var glide=sin(t*0.31) if f.step!=0 else 0.0
	var hit=f.stun>0
	var duck=26 if f.guard==8 else 0
	var weight=0.0
	if f.action!=0:
		var q=g.MOVES[f.action]
		if age<q.open:weight=-0.38*sin(PI*age/q.open)
		elif age<=q.close:weight=1.0
		else:weight=1.0-(age-q.close)/float(q.last-q.close)
	var hip=x+d*weight*15
	var waist=y-84+duck+abs(glide)*5
	var chest=hip+d*(10+weight*22-(35 if hit else 0))
	var top=waist-68+int(sin(t*0.19+i)*3)
	var head=chest+d*11
	var visor=top-39
	# The last frame is frozen. Drop to one knee so the knockout reads in a still.
	if down:
		hip=x-d*14
		waist=y-42
		chest=hip-d*37
		top=waist-45
		head=chest-d*12
		visor=top-36
	oval(x,y+3,92,12,"#100e2db0")
	if f.action==3 and age>=5 and age<=15:
		for k in 6:
			var line=x-d*(100+k*18)
			stroke(line,top+k*17,line+d*(100+k*9),top+k*17,col,4 if k%2 else 8)
	# Lower body, hydraulic pistons and ankle pads.
	for side in [-1,1]:
		var front=side==1
		var foot=x+d*(side*54+glide*18*side)
		var sole=y-9+glide*side*5
		var knee=hip+d*(side*34+16+glide*12)
		var ky=waist+35
		if front and kick:
			knee+=d*38*weight
			ky-=31*weight
			foot+=d*117*weight
			sole-=48*weight
		if down:
			foot=x+d*(55 if front else -66)
			sole=y-9
			knee=x+d*(44 if front else -23)
			ky=y-(59 if front else 14)
		beam(hip,waist,knee,ky,40,outline)
		beam(hip,waist,knee,ky,27,body if front else dark)
		beam(knee,ky,foot,sole,33,outline)
		beam(knee,ky,foot,sole,21,"#687a9c")
		stroke(knee,ky,foot,sole,"#ced8df",6)
		oval(knee,ky,17,16,outline)
		oval(knee,ky,11,10,col if front else body)
		box(foot-25+d*6,sole-14,51,26,outline,8)
		box(foot-19+d*6,sole-10,39,13,body if front else dark,4)
		stroke(foot-18+d*7,sole+6,foot+17+d*7,sole+6,"#abb7d2",3)
	# Moving chassis, radiator grille and face.
	beam(hip,waist,chest,top,69,outline)
	beam(hip,waist,chest,top,55,dark)
	for k in 3:stroke(hip-d*12,waist-28+k*7,hip+d*22,waist-28+k*7,body,4)
	box(chest-45,top-20,90,65,outline,19)
	box(chest-38,top-13,76,51,body,14)
	stroke(chest-24,top-8,chest+22,top-8,col,5)
	box(hip-33,waist-10,66,23,outline,6)
	for k in 3:box(hip-23+k*17,waist-4,12,9,GOLD if f.charge>k else dark,2)
	box(head-33,visor-29,66,58,outline,15)
	box(head-26,visor-22,52,44,body,11)
	box(head-23,visor-21,46,9,col,5)
	box(head+d*13-23,visor-9,46,20,outline,5)
	if down:
		for shift in [7,22]:
			stroke(head+d*shift-4,visor-5,head+d*shift+4,visor+4,GOLD,3)
			stroke(head+d*shift-4,visor+4,head+d*shift+4,visor-5,GOLD,3)
	else:
		box(head+d*15-16,visor-4,32,7,GOLD if hit else ICE,3)
	oval(head-d*26,visor+3,11,15,outline)
	oval(head-d*26,visor+3,7,9,col)
	for k in [-1,1]:
		var near=k==-1
		var shoulder=chest+d*k*24
		var elbow=chest+d*(2+29*k)
		var ey=top+41
		var glove=chest+d*(67+k*16)
		var gy=top-8+k*16
		if f.guard!=0:
			glove=chest+d*(50+k*7)
			gy=top+(-28 if f.guard==4 else 35)+k*11
			elbow+=d*14
		elif hit:
			glove-=d*65
			gy+=43
		elif punch and (near==(f.action==3)):
			glove+=d*(94 if near else 69)*weight
			gy-=k*14*weight
			elbow+=d*87*weight
			ey-=36*weight
		if down:
			elbow=chest+d*k*45
			ey=top+34
			glove=chest+d*k*62
			gy=y-29 if near else top+45
		beam(shoulder,top,elbow,ey,36,outline)
		beam(shoulder,top,elbow,ey,21,dark)
		beam(elbow,ey,glove,gy,30,outline)
		beam(elbow,ey,glove,gy,18,"#bbc5db")
		oval(shoulder,top,26,26,outline)
		oval(shoulder,top,20,20,body)
		if near:label("07" if i==0 else "12",shoulder,top+5,15,ICE,true,1)
		oval(glove,gy,31,31,outline)
		oval(glove,gy,24,24,body)
		oval(glove+d*4,gy-5,20,17,col)
		box(glove+d*4-13,gy-16,25,5,ICE,2)
	if f.guard:
		var dy=32 if f.guard==8 else -12
		for k in 4:
			stroke(chest+d*94,top-33+dy+k*21,chest+d*94,top-19+dy+k*21,"#fffabe",4)
	if f.flash>0:
		var px=head+20*d if down else x+d*60
		var flash_y=visor-18 if down else top
		for k in 10:
			var angle=k*PI/5
			var n=45+(7-f.flash)*6+(k%3)*8
			stroke(px+cos(angle)*29,flash_y+sin(angle)*29,px+cos(angle)*n,flash_y+sin(angle)*n,GOLD if k%2 else ICE,5)
		var notice_x=clampi(int(head-d*62 if down else x),60,1380)
		if down:visor-=27
		box(notice_x-55,visor-81,110,35,INK,8)
		label(f.note,notice_x,visor-55,21,GOLD,true,1)
	elif t==0:
		box(x-49,visor-86,98,34,INK,6)
		label("01   青" if i==0 else "02   橙",x,visor-62,18,col,true,1)
		shape([[x-7,visor-52],[x+7,visor-52],[x,visor-44]],INK)

func state_name(f):
	if f.hp==0:return "倒下"
	if f.x<160 or f.x>1280:return "已出界"
	if f.stun>0:return "硬直 "+str(f.stun)
	if f.guard:return "低防" if f.guard==8 else "高防"
	if f.action:
		var m=g.MOVES[f.action]
		var phase="起手" if f.age<m.open else ("攻击" if f.age<=m.close else "收势")
		return m.label+" · "+phase
	return "移步" if f.step!=0 else "待机"

# Both numbers stay readable even if the two centres are only 104 units apart.
func track(s):
	for i in 2:
		var f=s.p[i]
		var c=CYAN if i==0 else RED
		var inside=f.x-160 if i==0 else 1280-f.x
		var x=clampi(f.x,11,1429)
		shape([[x,598],[x-12,614],[x+12,614]],INK)
		shape([[x,602],[x-7,612],[x+7,612]],c)
		var u=112 if i==0 else 1008
		box(u,623,320,34,INK,6)
		label(("青方" if i==0 else "橙方")+"   x  %04d"%f.x,u+15,646,16,c,true)
		var tag=("越线  %d"%(-inside) if inside<0 else ("压线" if inside==0 else "距边线  %d"%inside))
		label(tag,u+302,646,16,GOLD if inside<=96 else ICE,true,2)
		if inside<0:
			var edge=160 if i==0 else 1280
			stroke(x,588,edge,588,GOLD,4)
			stroke(edge,580,edge,596,GOLD,4)
			stroke(x,580,x,596,GOLD,4)

func paint_arena(s):
	frame.clear()
	sky(s.t)
	roof(s)
	var foreground=0 if s.p[0].guard or s.p[0].hp==0 else 1
	mech(s.p[1-foreground],1-foreground,s.t)
	mech(s.p[foreground],foreground,s.t)
	track(s)
	box(0,0,1440,134,INK)
	box(0,132,1440,4,"#2c3858")
	label("轨 道 拳 馆",720,39,26,ICE,true,1)
	label("%02d"%int(ceil((1800-s.t)/30.0)),720,94,52,GOLD,true,1)
	label("第 %04d 帧   /   30 Hz"%s.t,720,119,15,MUT,false,1)
	for i in 2:
		var x=40+i*827
		var f=s.p[i]
		var c=CYAN if i==0 else RED
		label("青   /   07   逆风" if i==0 else "橙   /   12   重锤",x,39,21,c,true)
		label(state_name(f),x+280,38,18,ICE,true,1)
		label("生命  "+str(f.hp),x+533,39,21,ICE,true,2)
		box(x,53,533,19,"#354466",3)
		if f.hp>0:box(x,53,5.33*f.hp,19,c,3)
		for k in range(1,10):box(x+53.3*k,53,3,19,INK)
		label("耐力 %02d"%f.sp,x,108,17,MUT,true)
		box(x+80,95,190,10,"#354466",4)
		if f.sp>0:box(x+80,95,190*f.sp/60.0,10,ICE,4)
		label("蓄力",x+317,108,17,MUT,true)
		for k in 3:box(x+372+k*55,93,47,14,GOLD if f.charge>k else "#354466",3)
