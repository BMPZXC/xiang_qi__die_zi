extends RefCounted
class_name JiluCucun
const lu="user://qipan_jilu.cfg"
static  func sezi(section_:String,key_:String,value):
	var a=_cusi()
	a.set_value(section_,key_,value)
	a.save(lu)
static func cazao(section_:String,key_:String):
	var a=_cusi()
	return a.get_value(section_,key_,"")

static func _cusi()->ConfigFile:
	var a=ConfigFile.new()
	var b= a.load(lu)
	if not b==OK:
		a=ConfigFile.new()
	return a

func get_section()->String:
	var a=_cusi()
	var b=a.get_value("jisu","a","0")
	a.set_value("jisu","a",str(int(b)+1))
	a.save(lu)
	return b

var section
var key=0
var qipan:Qipan
func _init(qipan_:Qipan) -> void:
	section=get_section()
	qipan=qipan_
	var a=_cusi()
	var a1=[]
	for i in a.get_sections():
		if i=="jisu" or a.get_value(i,"souchang",""):continue
		a1.append(str(i))
	if a1.size()>19:
		a.erase_section(a1.min())
	
	a.set_value(section,"sijian_kaisi",sijian())
	a.set_value(section,"qipan",Kaiju.序列化(qipan_))
	a.save(lu)
	
	qipan_.yidong.connect(cucun_busu)
	qipan_.悔棋_.connect(悔棋)

func sijian():
	var dt := Time.get_datetime_dict_from_system()
	var date_str := "%04d-%02d-%02d" % [dt.year, dt.month, dt.day]  # "2025-09-02"
	var readable := Time.get_time_string_from_system()
	return [date_str,readable]
func cucun_busu(v:Array):
	var a=_cusi()
	a.set_value(section,str(key),v)
	key+=1
	a.save(lu)
func 终止():
	#self.free()
	pass
	#qipan.yidong.disconnect(cucun_busu)

func 悔棋():
	if not key>0:return
	key-=1
	var a=_cusi()
	a.erase_section_key(section,str(key))
	a.save(lu)



	
	
	
