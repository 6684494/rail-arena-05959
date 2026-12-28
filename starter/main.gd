extends "res://arena.gd"
var state=g.initial()
func build():
	paint_arena(state)
	box(0,664,1440,236,INK)
	label("轨道拳馆    /    开发起点",56,726,34,CYAN,true)
	label("已提供矢量场景、双机甲、状态与招式表。请先阅读原始委托，完成对战、控制器及回放。",56,783,23,ICE)
	label("F5 运行工程     •     补齐 rules.gd 和 main.gd     •     保留入口及可测接口",56,836,20,MUT)
	queue_redraw()
func _input(event):
	pass
