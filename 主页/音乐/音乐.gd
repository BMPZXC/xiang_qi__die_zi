extends Node
@onready var a={"a":$AudioStreamPlayer,
"b":$AudioStreamPlayer/AudioStreamPlayer

}
#@onready var a1: AudioStreamPlayer = $AudioStreamPlayer
#@onready var a2: AudioStreamPlayer = $AudioStreamPlayer/AudioStreamPlayer

func _ready() -> void:
	#get_tree().node_added.connect(按钮音效)
	切换背景音乐(a.a)
@onready var _背景音乐:AudioStreamPlayer=a.a
func 切换背景音乐(c:AudioStreamPlayer):
	_背景音乐.stop()
	c.play()
	_背景音乐=c

@onready var 按钮: AudioStreamPlayer = $按钮
@onready var 按钮_入: AudioStreamPlayer = $按钮/按钮_入

func 按钮音效(node:Node):
	var bu:=node as Button
	if bu:
		bu.pressed.connect(按钮.play)
		#if OS.get_name() != "Android":
			#bu.mouse_entered.connect(按钮_入.play)
	for ch in node.get_children():
		按钮音效(ch)
