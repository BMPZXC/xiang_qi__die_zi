@tool
extends Control
class_name Qizi

var qipan:Qipan

@onready var label: Control = $Control
@export var leixing:String="000":
	set(a):
		if label:
			label.set("text",a)
		leixing=a

var weizi:Vector2i=Vector2i(-1,-1)

var difang=false
func _ready() -> void:
	if size==Vector2(0,0):
		size=Vector2(100,100)
		
	label.set("text",leixing)
	if qipan:
		qipan.xiahuihe.connect(souji)
	label.c2=_color_zenying(souji_1)
		
@export var qizi_yanse_1:Color
@export var qizi_yanse_2:Color
@export var qizi_yanse_suanzong:Color
func _draw() -> void:
	var radius=size.x/2*0.8
	if mosi!=-1:
		draw_circle(size/2, radius*1.1,_color_zenying(qizi_yanse_suanzong),false,radius*0.2,true)
	draw_circle(size/2, radius, _color_zenying(qizi_yanse_2),false,radius*0.2,true)
	draw_circle(size/2, radius, _color_zenying(qizi_yanse_1),true,-1,true)
var xianzi_qizi={
	"象":Qipan.区域.半,
	"士将":Qipan.区域.将
}
func 限制移动(w:Vector2i,c=weizi)->Array:
	var p=""
	var l=leixing
	if l.split("").size()>1 and c[0]>=0:
		for j in xianzi_qizi.keys():
			for i in j.split(""):
				if i in l and not Qipan.fanwei(w,xianzi_qizi[j],difang):
					var q=qucu_all(l,i)
					l=q[0]
					p+=q[1]
		if "兵" in l:
			var h=w.y-c.y if difang else c.y-w.y
			if Qipan.fanwei(w,qipan.区域.半,difang) and w.x!=c.x:h=-1
			if h<0:
				var q=qucu_all(l,"兵")
				l=q[0]
				p+=q[1]
	if p.is_empty():return [l]
	return [l,p]
signal yidong_
func yidong(w,huiqi:bool=false):
	
	qipan.qing_cu()
	if fanwei_cusi and not huiqi:
		qipan.悔棋_记录(weizi,w)
		
	var c=Vector2i(weizi)

	#限制
	var p=""
	if not huiqi:
		var a1=限制移动(w,c)
		leixing=a1[0]
		if a1.size()>=2:
			p=a1[1]
	
	if fanwei_cusi :
		qipan.weizi_qizi.set(c,null)
	if p:
		qipan.fangzi(c,p,difang)
	pass
	
	if not fanwei_cusi or not qipan.动画_棋子:
		position=qipan.positions.get(w)-size/2
	else :
		await 动画2(w,weizi)
	
	
	var sua=[]
	if fanwei_cusi :
		sua.append(c)
	#吃子
	
	var a=qipan.weizi_qizi.get(w)
	if a is Qizi:
		if a.difang ==difang:
			leixing+=a.leixing
		else :
			sua.append(w)
		a.queue_free()
	else :
		sua.append(w)
		
	
	qipan.weizi_qizi.set(w,self)
	
	weizi=w
	
	if fanwei_cusi :
		fanwei={}
		qipan.leixing(self)
		for i in sua.size():
			qipan.suaxing(self,sua[i])
		if not huiqi:
			yidong_.emit(self,["一起",[c,weizi]])
	
signal qiehuan
var mosi=-1:
	set(a):
		mosi=a
		if mosi==-1:
			queue_redraw()
signal xuanzong
func _on_button_pressed() -> void:
	if qipan.锁定:return
	if mosi==-1:
		mosi=0
		queue_redraw()
		xuanzong.emit(self)
	elif leixing.length()>1:
		mosi=(mosi+1)%2
		qiehuan.emit()
#动画存在问题
func fenli(w,lei:String):
	qipan.悔棋_记录(weizi,w)
	leixing=leixing.erase(leixing.find(lei))
	var a= qipan.fangzi(w,lei,difang)
	await a.动画2(w,weizi)
	fanwei={}
	qipan.leixing(self)
	qipan.suaxing(a,w)
	yidong_.emit(self,[lei,[weizi,w]])


func qucu_all(yuan:String,qu:String):
	var b=''
	var c=''
	for i in yuan:
		if i ==qu:
			c+=i
		else :
			b+=i
	return [b,c]
	
func is_huihe():
	return qipan.is_huihe(difang)

##移动 位置>类型
var fanwei_移动:Dictionary[Vector2i,String]
##攻击 位置> 类型+分区+位置     获取攻击方弱点分区的 [位置]
var fanwei_攻击_弱点:Dictionary[Vector2i,Array]
##弱点 位置>类型+分区
var fanwei_刷新:Dictionary[Vector2i,Dictionary]
##类型>分区>功能>位置
var fanwei:Dictionary
var fanwei_cusi:bool=false
var data={
	qipan.刷新.移动:fanwei_移动,
	qipan.刷新.攻击:fanwei_攻击_弱点,
	qipan.刷新.弱点:fanwei_刷新,
}
	
@export var souji_1:Color
@export var souji_2:Color
var 受击:bool=false
func souji():
	var a=qipan.会被攻击_将(difang,weizi) if "将" in leixing \
	else qipan.tu_gongji.get(difang).get(weizi)
	if a:
		label.c2=_color_zenying(souji_2)
		受击=true
		jiesu()
	else :
		label.c2=_color_zenying(souji_1)
		受击=false

func jiesu():
	if "将" in leixing :
		if not is_huihe():
			qipan.youxi_jiesu=true
		else :
			qipan.绝杀(difang)

func _color_zenying(b:Color):
	if not qipan:
		return b
	var a:Color
	if difang:
		a=qipan.敌方.self_modulate
	else :
		a=qipan.我方.self_modulate
	a=Color(a)
	a.v+=b.v-0.5
	a.s+=b.s-0.5
	a.a=b.a
	return a
	
func 种类()->int:
	var a={}
	for i in leixing.split(""):
		a.set(i,true)
	return a.size()
	

func 动画2(b:Vector2i,c:Vector2i):
	if  not qipan.动画_棋子:return
	qipan.锁定=true
	z_index+=100
	position=qipan.positions.get(c)-size/2
	var a=get_tree().create_tween()
	var h2=qipan.positions.get(b)-size/2
	a.set_ease(Tween.EASE_OUT)
	a.set_trans(Tween.TRANS_EXPO)
	a.tween_property(self,"position",h2,0.3)
	await a.finished
	z_index-=100
	qipan.锁定=false
