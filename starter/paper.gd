extends Node2D

# All paint commands are plain arrays. The headless checks export the very same
# command stream; the playable application uses only native Godot draw calls.
var frame: Array = []
var typefaces: Array = []
var sheets: Dictionary = {}
var clock_sec: float = 0.0

func _ready() -> void:
	for weight in [400,700]:
		var font = SystemFont.new()
		font.font_names = PackedStringArray(["Microsoft YaHei","PingFang SC","Noto Sans CJK SC","WenQuanYi Micro Hei","Arial"])
		font.font_weight = weight
		typefaces.append(font)
	build()

func box(x,y,w,h,c,rad=0,edge="",bw=1):
	frame.append(["r",x,y,w,h,c,rad,edge,bw])

func oval(x,y,rx,ry,c,angle=0.0):
	frame.append(["o",x,y,rx,ry,c,angle])

func stroke(x,y,xx,yy,c,w=2.0):
	frame.append(["l",x,y,xx,yy,c,w])

func shape(points,c):
	frame.append(["p",points,c])

func label(v,x,y,size,c,bold=false,align=0):
	frame.append(["t",str(v),x,y,size,c,1 if bold else 0,align])

func ink(v):
	return Color.from_string(v,Color.MAGENTA)

func build():
	pass

func _draw():
	for cmd in frame:
		match cmd[0]:
			"r":
				var rec = Rect2(cmd[1],cmd[2],cmd[3],cmd[4])
				if cmd[6] == 0 and cmd[7] == "":
					draw_rect(rec,ink(cmd[5]))
				else:
					var key = str([cmd[5],cmd[6],cmd[7],cmd[8]])
					if not sheets.has(key):
						var style = StyleBoxFlat.new()
						style.bg_color = ink(cmd[5])
						style.set_corner_radius_all(int(cmd[6]))
						if cmd[7] != "":
							style.border_color = ink(cmd[7])
							style.set_border_width_all(int(cmd[8]))
						sheets[key] = style
					draw_style_box(sheets[key],rec)
			"o":
				if cmd[3]<=0 or cmd[4]<=0:continue
				draw_set_transform(Vector2(cmd[1],cmd[2]),cmd[6],Vector2(1.0,cmd[4]/float(cmd[3])))
				draw_circle(Vector2.ZERO,cmd[3],ink(cmd[5]),true,-1,true)
				draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
			"l":
				draw_line(Vector2(cmd[1],cmd[2]),Vector2(cmd[3],cmd[4]),ink(cmd[5]),cmd[6],true)
			"p":
				var path = PackedVector2Array()
				for p in cmd[1]: path.append(Vector2(p[0],p[1]))
				draw_colored_polygon(path,ink(cmd[2]))
			"t":
				var f = typefaces[cmd[6]]
				var shift = f.get_string_size(cmd[1],HORIZONTAL_ALIGNMENT_LEFT,-1,cmd[4]).x * cmd[7] * 0.5
				draw_string(f,Vector2(cmd[2]-shift,cmd[3]),cmd[1],HORIZONTAL_ALIGNMENT_LEFT,-1,cmd[4],ink(cmd[5]))

func snapshot(to: String):
	build()
	var f = FileAccess.open(to,FileAccess.WRITE)
	if f == null: return false
	f.store_string(JSON.stringify(frame))
	f.close()
	return true
