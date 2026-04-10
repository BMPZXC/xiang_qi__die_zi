extends Control
class_name ui选择

@export var souji:Color
@export var hebing:Color
@export var co=Color(0.2, 0.2, 0.2,0.5)
@export var jingyong:Color
var danqian:Color
var you_qizi:bool
var co_fenli
var co_yiqi

var qizi:Qizi
#####
var qipan:Qipan
var xuanze:选择
func _ready() -> void:

	if qipan:
		size=Vector2(qipan.cangdu,qipan.cangdu)
	else :
		size=Vector2(20,20)
		
	position=position-size/2
	
	if xuanze:
		qizi=xuanze.棋子
		qizi.qiehuan.connect(qiehuan)
		you_qizi=true if qipan.weizi_qizi.get(xuanze.weizi) else false
		设置触碰面积()
		co_yiqi=yanse(true)
		co_fenli=yanse(false)
		danqian=co_yiqi
		
func yanse(y:bool):
	var a=co
	var j="将" in qizi.leixing and "将" not in xuanze.无法一起移动 if y else \
	"将" in xuanze.类型
	var sou=xuanze.受击.get(y)
	
	if sou:
		a=souji
	elif you_qizi:
		a=hebing
	if j and a==souji:
		if not y :
			xuanze.类型=xuanze.类型.replace("将","")
			if xuanze.类型.is_empty():
				xuanze.yiqi.erase("分离")
		else :
			a=jingyong
	if  not xuanze.yiqi.has(一起分离_转(y)):
		a=jingyong
	return a
	

		
func 一起分离_转(a)->String:
	if xuanze.无法一起移动.length()>0:return "分离"
	return "一起" if a else "分离"
	
func _draw() -> void:
	if danqian==jingyong and qipan.提示约束:
		texture_button.set_disabled(true)
	else :
		texture_button.set_disabled(false)
	if you_qizi:
		var radius=size.x/2*0.8
		draw_circle(size/2, radius*1.1, danqian,false,radius*0.2,true)
		z_index=-15
		return
		
	if yiqi:
		draw_circle(size/2, size.x*0.2,danqian,true,-1,true)
	else :
		var t = Transform2D()
		t=t.translated(-size/2)
		t=t.rotated(deg_to_rad(45))
		t=t.translated(size/2)
		draw_set_transform_matrix(t)
		var a=Vector2(size.x*0.2,size.y*0.6)
		var b=Vector2(size.x*0.4,size.y*0.2)
		draw_rect(Rect2(b,a),danqian, true,-1,true)
		a=huhuan(a)
		b=huhuan(b)
		draw_rect(Rect2(b,a),danqian, true,-1,true)
		draw_set_transform_matrix(Transform2D.IDENTITY)
func huhuan(a:Vector2):
	return Vector2(a.y,a.x)

var yiqi=true:
	set(a):
		yiqi=a
		if not yiqi:
			danqian=co_fenli
		else :
			danqian=co_yiqi
		
		queue_redraw()

func qiehuan():
	yiqi=!yiqi
	
var ui_2=preload("res://棋盘/ui选择2.tscn")
func _on_button_pressed() -> void:
		
	if qipan.youxi_jiesu:
		return
	if not qipan.is_kongzi(qizi.difang) or\
		qizi.difang==true and qipan.danji==false:
		return
		
	if yiqi:
		qizi.yidong(xuanze.weizi)
	else :
		var a=xuanze.类型.split("")
		if a.size()>1:
			var b=ui_2.instantiate()
			b.a=a
			qipan.add_child(b)
			b.w=xuanze.weizi
			b.qizi=qizi
		else :
			qizi.fenli(xuanze.weizi,a[0])
	
@onready var texture_button: TextureButton = $TextureButton

func 设置触碰面积():
	if you_qizi:
		texture_button.size=size
	else :
		texture_button.size=size/2*1.2
	texture_button.position=(size-texture_button.size)/2
	
