extends RefCounted
class_name Kaiju
const lu="user://qipan_kaiju.cfg"
static  func cucun(qipan:Qipan,mingzi:String):
	var a=_cusi()
	if not mingzi:
		var rng = RandomNumberGenerator.new()
		rng.randomize()
		while true:
			var h= "未命名-%s"%str(rng.randi_range(1000, 9999))
			if not a.has_section(h):
				mingzi=h
				break
	if a.has_section(mingzi):
		a.erase_section(mingzi)
		
	a.set_value(mingzi,"qipan",序列化(qipan))
	a.save(lu)
	
static func 序列化(qipan:Qipan)->Dictionary:
	var b={}
	b.我方=_序列化(qipan.我方)
	b.敌方=_序列化(qipan.敌方)
	return b
static func _序列化(a):
	var c={}
	for i:Qizi in a.get_children():
		if i.is_queued_for_deletion():continue
		var d={}
		if c.has(i.leixing):
			d=c.get(i.leixing)
		d.set(i.weizi,true)
		c.set(i.leixing,d)
	return c
static func duqu(qipan:Qipan,mingzi:String="开局"):
	var a=_cusi()
	var b=a.get_value(mingzi,"qipan","")
	assert(b)
	反序列化(qipan,b)
static func 反序列化(qipan:Qipan,b:Dictionary):
	qipan.cusi()
	for  i in b.keys():
		var c:Dictionary=b[i]
		for l in c.keys():
			var d:Dictionary=c[l]
			for w in d.keys():
				qipan.fangzi(w,l,i=="敌方")
	qipan.tu_yazi()
	qipan.xiahuihe.emit()

static func get_sections():
	var a=_cusi()
	return a.get_sections()
static func _cusi()->ConfigFile:
	var a=ConfigFile.new()
	var b= a.load(lu)
	if not b==OK:
		a.load("res://qipan_kaiju.cfg")
	return a
