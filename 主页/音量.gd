@tool
extends Control
@onready var h_slider: HSlider = $HSlider
@export var text:String
@export var s:String="设置"
@export var k:String
var xia=preload("res://主页/音乐/曲线.tres")
func _ready() -> void:
	$Label.text=text
	var a=  Cucun.new(Cucun.lujing_sezi)
	var b=a.cazao(s,k)
	if b is float:
		h_slider.set_value_no_signal(b)
		_on_h_slider_drag_ended(true)
	
func _on_h_slider_drag_ended(value_changed: bool=true) -> void:
	if not value_changed:return
	AudioServer.set_bus_volume_db(
		AudioServer.get_bus_index(k),
		linear_to_db(xia.sample(h_slider.value/100))
		)
	var a=  Cucun.new(Cucun.lujing_sezi)
	a.sezi(s,k,h_slider.value)


func _on_h_slider_value_changed(_value: float) -> void:
	_on_h_slider_drag_ended(true)
