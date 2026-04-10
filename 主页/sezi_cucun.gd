extends Node
class_name Cucun
const lujing_sezi="user://sezi.cfg"

var _lu
func _init(lu) -> void:
	_lu=lu

func _cusi()->ConfigFile:
	var a=ConfigFile.new()
	var b= a.load(_lu)
	if not b==OK:
		a=ConfigFile.new()
	return a

func sezi(section_:String,key_:String,value):
	var a=_cusi()
	a.set_value(section_,key_,value)
	a.save(_lu)

func cazao(section_:String,key_:String):
	var a=_cusi()
	return a.get_value(section_,key_,"")
