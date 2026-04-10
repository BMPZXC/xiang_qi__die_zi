extends RefCounted
class_name JiluDuqu
static func get_sections():
	var a=JiluCucun._cusi()
	return a.get_sections()

var section
func _init(section_:String) -> void:
	section=section_
var key=-1
func xiayibu():
	key+=1
	var a=ca_zuangtai()
	if not a:
		key-=1
	return a
func sangyibu():
	var a=ca_zuangtai()
	if a:
		key-=1
	return a
func ca_zuangtai():
	return JiluCucun.cazao(section,str(key))
func duqu_sijian_kaisi():
	return JiluCucun.cazao(section,"sijian_kaisi")
func kaiju(qipan:Qipan):
	Kaiju.反序列化(qipan,JiluCucun.cazao(section,"qipan"))
	
