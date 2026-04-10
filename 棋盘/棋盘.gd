@tool
extends Control
class_name Qipan
var positions:Dictionary[Vector2i,Vector2]={}
##has并不准确,没有删除键
var weizi_qizi:Dictionary[Vector2i,Qizi]={}
const ui_xuanze=preload("res://棋盘/棋子.tscn")

var 动画_棋子=true
var cangdu:float
@export var danji:bool=true ##是否 可控制两边
signal youxi_jiesu_

@export var 取消选中:Control
var youxi_jiesu=false:
	set(a):
		youxi_jiesu=a
		if a:
			youxi_jiesu_.emit()

const  cangdu_2=Vector2i(8,9)

func _ready() -> void:
	if 取消选中:
		取消选中.focus_entered.connect(qing_cu)
	
	var grid_size := cangdu_2
	cangdu = min(size.x / grid_size.x, size.y / grid_size.y)
	var start_pos = (size - grid_size * cangdu) / 2
	for x in 9:
		for y in 10:
			positions.set(Vector2i(x,y),Vector2(
				start_pos.x + x * cangdu,
				start_pos.y + y * cangdu
			))
	cusi()
@onready var 我方: Control = $我方
@onready var 敌方: Control = $敌方
@onready var 敌我:Dictionary[bool,Control]={false:我方,true:敌方}
func clear_all_children(node: Node):
	for child in node.get_children():
		child.queue_free()
var yicusi:bool

func cusi():
	被绝杀方=null
	yicusi=true
	youxi_jiesu=false
	hui=null
	weizi_qizi={}
	huisu_1=[]
	绝杀_可选路径={}
	clear_all_children(我方)
	clear_all_children(敌方)
	if not Engine.is_editor_hint():
		上一步.huizi()
		tu_yazi()
	
func  suzu_kong():
	var a=[]
	for i in 9:
		var b=[]
		b.resize(10)
		a.append(b)
	return a
func _draw():
	if not positions:return

	for i in 9:
		_draw_line_(
			positions.get(Vector2i(i,0)),
			positions.get(Vector2i(i,4)),
		)
		_draw_line_(
			positions.get(Vector2i(i,5)),
			positions.get(Vector2i(i,9)),
		)
	
	for i in 10:
		_draw_line_(
			positions.get(Vector2i(0,i)),
			positions.get(Vector2i(8,i)),
		)
	var kuan=cangdu*0.2
	var zuo=positions.get(Vector2i(0,0))-Vector2(kuan,kuan)
	var zuo2=positions.get(Vector2i(0,9))+Vector2(-kuan,kuan)
	var you=positions.get(Vector2i(8,0))+Vector2(kuan,-kuan)
	var you2=positions.get(Vector2i(8,9))+Vector2(kuan,kuan)
	_draw_line_(zuo,you)
	_draw_line_(zuo,zuo2)
	_draw_line_(you,you2)
	_draw_line_(zuo2,you2)
	for i in 5:
		var b=Vector2i(i*2,3)
		jiaoxian(b)
		jiaoxian(fangzuan(b))
	xiexian(Vector2(4,1))
	xiexian(fangzuan(Vector2(4,1)))
@export var 线条颜色:Color=Color(0.225, 0.241, 0.283,0.5)
func _draw_line_(a,b):
	draw_line(a,b,线条颜色,4)
func jiaoxian(weizi:Vector2i):
	var a=[-1,1]
	var b=[]
	for i in a:
		for j in a:
			b.append(Vector2i(i,j))
	for i in b:
		jiaoxian2(weizi,i)
	
func jiaoxian2(weizi:Vector2i,fangxiang:Vector2i):
	var err=false
	var a=Vector2i(weizi)
	a=a+fangxiang
	a=fanwei(a)
	if not a:
		err=true
	if err:return
	var b=positions.get(weizi)
	var b1=b+Vector2(fangxiang)*cangdu*0.1
	var c=b1+Vector2(fangxiang.x,0)*cangdu*0.3
	var c2=b1+Vector2(0,fangxiang.y)*cangdu*0.3
	_draw_line_(b1,c)
	_draw_line_(b1,c2)
func xiexian(weizi:Vector2i):
	var a=[-1,1]
	var b=[]
	for x in a:
		for y in a:
			b.append(weizi+Vector2i(x,y))
	for i in b:
		_draw_line_(
			positions.get(i),
			positions.get(weizi),
		)
			

func fangzi(w:Vector2i,lei:String,difang:bool=false)->Qizi:
	#print("11")
	var a=ui_xuanze.instantiate()
	a.qipan=self
	
	a.size=Vector2(cangdu,cangdu)
	a.leixing=lei
	a.difang=difang
	a.yidong(w)
	weizi_qizi.set(w,a)
	if not Engine.is_editor_hint():
		a.yidong_.connect(huihe)
		a.xuanzong.connect(xuanze)
	
		a.yidong_.connect(sangyibu)
		if not jingying:
			a.yidong_.connect(audio_stream_player.a)
		#a.jiangjun.connect(将军.jiangjun)
	if not difang:
		我方.add_child(a)
	else :
		敌方.add_child(a)
	return a
@onready var 将军: Control = $将军
var jingying=false
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer2
@onready var 上一步: Control = $上一步
func sangyibu(_a,da):
	var b=da[1]
	上一步.huizi(b[0],b[1])



################
signal fasong_duisou
signal xiahuihe
var hui
#var jilu:JiluCucun
signal yidong
func huihe(a:Qizi,b:Array):
	yicusi=false
	hui=!a.difang
	yidong.emit(b)
	if !a.difang:
		var d=[]
		for i in b[1]:
			d.append(fangzuan(i))
		fasong_duisou.emit([b[0],d])
	if youxi_jiesu:return
	状态刷新()
func 状态刷新():
	if 被绝杀方!=null:
		被绝杀方=null
		绝杀_可选路径={}
	tu_yazi()
	xiahuihe.emit()
	将军.huihe()
##是否允许 -1 不允许操作棋子   1 永久操作棋子
@export var kongzi:int=0
func is_kongzi(difang):
	match kongzi:
		1:
			return true
		-1:
			return false
	return is_huihe(difang)
	
func is_huihe(difang):
	if hui==null:
		return true
	return difang==hui
#危险区域
var tu_gongji:Dictionary[bool,Dictionary]
var tu_gongji_对将:Array   
var tu_gongji_将:Dictionary[bool,Qizi]
#刷新区域
var tu_gengxing:Dictionary[Vector2i,Array]
var tu_避免送对将:Qizi   #不用于刷新  仅用于 避免挪子 让对面对将

func suaxing(排除:Qizi,w,mosi:刷新=刷新.所有):
	var qizi= tu_gengxing.get(w,[])
	if not qizi :return
	for qi:Qizi in qizi:
		if qi.is_queued_for_deletion() or qi == 排除:continue
		var a= 配置.qizi_(qi)
		a.功能=mosi
		var b= qi.fanwei_刷新.get(w)
		if not b:continue  #拿起 和 放下 存在 重复
		assert(b is Dictionary)
		a.分区=b.分区
		var 类型=""
		for l in b.类型.split():
			if l in qi.leixing:类型+=l
		a.类型=类型
		leixing_(a)
	return
#func suaxing_棋子_分区(qizi:Qizi,w):
	#var a= 配置.qizi_(qizi)
	#var b= qizi.fanwei_刷新.get(w)
	#if not b:return  #拿起 和 放下 存在 重复
	#a.分区=b.分区
	#var 类型=""
	#for l in b.类型.split():
		#if l in qizi.leixing:类型+=l
	#a.类型=类型
	#leixing_(a)

func tu_yazi():
	tu_gengxing={}
	tu_gongji={false:{},true:{}}
	tu_gongji_对将=[]
	tu_避免送对将=null
	if weizi_qizi.size()==0:return
	for i:Qizi in weizi_qizi.values():
		if not i or i.is_queued_for_deletion():continue
		var gongji=tu_gongji.get(!i.difang)
		if i.fanwei_cusi!=true:
			i.fanwei_cusi=true
			leixing(i)
		for h in i.fanwei_刷新:
			tu_yazi_2(tu_gengxing,h,i)
		for h in i.fanwei_攻击_弱点:
			tu_yazi_2(gongji,h,i)
		if "将" in i.leixing:
			tu_gongji_将.set(i.difang,i)
			var h= leixing_jiang_duijiang_gongji(类棋子.qizi_(i))
			tu_gongji_对将.append_array(h)
	tu_避免送对将=避免送对将()
	拿起_受击_1()
	
func tu_yazi_攻击():
	tu_gongji={false:{},true:{}}
	tu_gongji_对将=[]
	for i:Qizi in weizi_qizi.values():
		if not i or i.is_queued_for_deletion():continue
		var gongji=tu_gongji.get(!i.difang)
		for h in i.fanwei_攻击_弱点:
			tu_yazi_2(gongji,h,i)
		if "将" in i.leixing:
			var h= leixing_jiang_duijiang_gongji(类棋子.qizi_(i))
			tu_gongji_对将.append_array(h)
func tu_yazi_2(a:Dictionary,w,v):
	a.get_or_add(w,[]).append(v)

const 区域={"全":Rect2i(0,0,9,10),
"半":Rect2i(0,5,9,5),
"将":Rect2i(3,7,3,3)
}
static func 区域_棋子类型(l:String)->Rect2i:
	match l:
		"将","士":return 区域.将
		"象":return 区域.半
		_:return 区域.全

static  func fanwei(a:Vector2i,fang=区域.全,difang=false):
	var b=fangzuan(a) if difang else a
	if fang.has_point(b):return a
	return null

var ui_1=preload("res://棋盘/ui选择.tscn")
@onready var ui: Control = $ui
@onready var ui_受击=preload("res://棋盘/ui_受击.tscn")
signal 选中(a:Qizi)
func xuanze(a:Qizi):
	qing_cu()
	选中.emit(a)
	xuanzong_qizi=a
	var xuangze:Array[选择]
	
	var 绝杀选择= 被绝杀方!=null and 被绝杀方==a.difang
	
	if not 提示约束:
		xuangze= 选择.生成_所有(a)
		选择.初始_受击(xuangze,self,a)
	
	elif  not 绝杀选择:
		var j=tu_gongji_将.get(a.difang) as Qizi
		var g=拿起_受击.get(a.weizi,{}).get(j.weizi,{}) as Dictionary
		if not g.is_empty() :
			var qu:Array[区]
			for w in g.keys():
				qu.append(区.new(g.get(w),w,self))
			xuangze=是否引起变化(a,qu,{"一起":true})
			
			for x in xuangze:
				if g.has(x.weizi):continue  #击杀区 不 反转
				if x.yiqi.has("一起"):
					x.yiqi.erase("一起")
				else:
					x.yiqi.set("一起",true)
				x.yiqi.set("分离",true)
		else :
			xuangze= 选择.生成_所有(a)
		if tu_避免送对将==a:
			var x=tu_gongji_将[true].weizi.x
			for i in xuangze:
				if i.weizi.x==x:continue
				i.yiqi.erase("一起")
		选择.初始_受击(xuangze,self,a)
		var 炮架=保护_哪些位置_炮架(j)
		if 炮架.size()>0:
			if a!=j:
				for x in xuangze:
					if  x.weizi in 炮架:x.yiqi={} 
			elif a.leixing.length()>=2:
				for x in xuangze:
					if x.weizi in 炮架:
						if "将" in x.类型 and "将" not in x.无法一起移动:
							x.类型="将"
						else :
							x.yiqi.erase("分离")
	else :
		xuangze=绝杀_可选路径.get(a.weizi) as Array[选择]
		assert(xuangze,"为什么会为空")#待定
		
		选择.初始_受击(xuangze,self,a)
		
	for x in xuangze:
		xuanze_2(x)
	

	for w in 拿起_受击.get(a.weizi,{}).keys():
		xuanze_3(w)
func xuanze_2(x:选择):
	var c:ui选择=ui_1.instantiate()
	c.position=positions.get(x.weizi)
	c.xuanze=x
	c.qipan=self
	ui.add_child(c)
func xuanze_3(w:Vector2i):
	var c=ui_受击.instantiate()
	c.size=Vector2(cangdu,cangdu)*1.3
	c.position=positions.get(w)-c.size*0.5
	ui.add_child(c)
var xuanzong_qizi:Qizi
func qing_cu():
	for i in ui.get_children():
		i.queue_free()
	if xuanzong_qizi:
		xuanzong_qizi.mosi=-1
		xuanzong_qizi=null

############################################################################################
		
enum 刷新{
	所有,
	移动,
	攻击,
	弱点
}


var dingyi={
	"炮":{
		刷新.移动:leixing_有弱点.bind(leixing_pao),
		刷新.攻击:leixing_有弱点.bind(leixing_pao_攻击),
		刷新.弱点:leixing_有弱点.bind(leixing_pao_弱点)
	},
	"车":{
		刷新.移动:leixing_有弱点.bind(leixing_ce),
		刷新.攻击:null,
		刷新.弱点:null,
	},
	"马":{
		刷新.移动:leixing_有弱点.bind(leixing_ma),
		刷新.攻击:null,
		刷新.弱点:leixing_有弱点.bind(leixing_ma_弱点)
	},
	"象":{
		刷新.移动:leixing_有弱点.bind(leixing_xiang),
		刷新.攻击:"",
		刷新.弱点:leixing_有弱点.bind(leixing_xiang_弱点),
	},
	"士":{
		刷新.移动:leixing_无弱点.bind(leixing_si),
		刷新.攻击:null,
		刷新.弱点:无弱点,
	},
	"兵":{
		刷新.移动:leixing_无弱点.bind(leixing_bing),
		刷新.攻击:null,
		刷新.弱点:无弱点,
	},
	"将":{
		刷新.移动:leixing_无弱点.bind(leixing_jiang),
		刷新.攻击:null,
		刷新.弱点:无弱点,
	},
	
}

class 配置:
	var 功能:刷新=刷新.所有
	var 棋子:类棋子
	var 分区:Vector2i=Vector2i(0,0)
	var 更新:bool
	var 类型:String
	static  func qizi_(qizi:Qizi)-> 配置:
		var a=生成(类棋子.qizi_(qizi))
		a.类型=qizi.leixing
		return a
	static  func 生成(棋子_:类棋子,更新_:bool=true) -> 配置:
		var a=配置.new()
		a.更新=更新_
		a.棋子=棋子_
		return a
func leixing(a:Qizi):
	leixing_(配置.qizi_(a))
	a.fanwei_cusi=true
func leixing_(peizi:配置):
	var a={}
	if peizi.更新:
		assert(peizi.棋子.qizi)
		a=peizi.棋子.qizi.fanwei
	#类型>功能 棋子逻辑集
	#类型
	for l in dingyi.keys():
		if not l in peizi.类型:continue
		var lv=dingyi[l] as Dictionary
		if peizi.分区==分区_全:a.get(l,{}).clear()#清除旧的
		#功能
		var mosi_共享={}
		for mosi in lv.keys():
			if not 刷新_相同(mosi,peizi.功能):continue
			var mosiv=lv[mosi]
			var zi={}
			if not mosiv:
				if not mosi_共享:
					mosiv=lv[刷新.移动]
				else :zi=mosi_共享
			if not zi and mosiv is Callable:
				zi=mosiv.call(peizi.分区,peizi.棋子) as Dictionary
			if 刷新.移动==mosi:mosi_共享=zi
			#分区
			for fen in zi.keys():
				#开始改值
				#类型
				var al=a.get_or_add(l,{}) as Dictionary
				#分区
				var alf=al.get_or_add(fen,{}) as Dictionary
				#功能-[位置]
				alf.set(mosi,zi[fen])
	
	if not peizi.更新:return 源数据_转_棋子(a)
	#print(源数据_转_棋子(a))
	var qizi=peizi.棋子.qizi
	assert(qizi)
	源数据_转_棋子(a,peizi,qizi.data)
	return a

const 棋子_空模板={
	刷新.移动:{},
	刷新.攻击:{},
	刷新.弱点:{},
}
func 源数据_转_棋子(a:Dictionary,peizi:配置=配置.new(),b=棋子_空模板.duplicate(true)):
	for g in 刷新_棋子.keys() :
		if not 刷新_相同(g,peizi.功能):continue
		b.get(g,{}).clear()
		#类型>分区>功能>位置
		for l in a.keys():
			var lv =a[l] as Dictionary
			for f in lv.keys():
				var fv=lv[f] as Dictionary
				var w=fv.get(g,[])
				if not w:continue
				var c=刷新_棋子[g] as Callable
				c.call(b[g],l,f,w,a)
	return b
var 刷新_棋子={
	刷新.移动:刷新_移动,
	刷新.攻击:刷新_攻击,
	刷新.弱点:刷新_弱点,
}
#a 功能    y 数据源 fangwei  
func 刷新_移动(a:Dictionary,l:String,_f,w:Array,_y:Dictionary):
	for i in w:
		a.set(i,a.get(i,"")+l)
func 刷新_攻击(a:Dictionary,l:String,f,w:Array,y:Dictionary):
	for i in w:
		var b = y.get(l, {}).get(f, {}).get(刷新.弱点, [])
		a.get_or_add(i,[]).append_array(b)
func 刷新_弱点(a:Dictionary,l:String,f,w:Array,_y:Dictionary):
	for i in w:
		var h= a.get_or_add(i,{"类型":"","分区":f})
		h.set("类型",h.类型+l)
func 刷新_相同(a:刷新,b:刷新)->bool:
	if a==刷新.所有 or b==刷新.所有 \
		or a==b:return true
	return false
class 类棋子:
	var 位置:Vector2i
	var 敌方:bool
	var qizi:Qizi
	static  func qizi_(qi:Qizi)->类棋子:
		var a=生成(qi.weizi,qi.difang)
		a.qizi=qi
		return a
	static  func 生成(位置_,敌方_)->类棋子:
		var a=类棋子.new()
		a.位置=位置_
		a.敌方=敌方_
		return a

########
func 无弱点(_q:Vector2i,_qizi:类棋子)->Dictionary:
	return {}
####

const 分区_全=Vector2i.ZERO
func leixing_无弱点(_q:Vector2i,qizi:类棋子,h:Callable)->Dictionary:
	return {分区_全:h.call(qizi)}
const 分区_分=[Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT,Vector2i.LEFT]
func leixing_有弱点(q:Vector2i,qizi:类棋子,h:Callable)->Dictionary:
	if q!=分区_全:return {q:h.call(q,qizi)}
	var a={}
	for v in 分区_分:
		var b=h.call(v,qizi)
		if b:a.set(v,b)
	return a
####
func leixing_bing(qizi:类棋子)->Array:
	var b=[]
	var f=Vector2i(0,1) if qizi.敌方 else Vector2i(0,-1)
	添加_未超出(b,fanwei(qizi.位置+f))
	var mei=fanwei(qizi.位置,区域.半,qizi.敌方)
	if mei:return b
	添加_未超出(b,fanwei(qizi.位置+Vector2i(-1,0)))
	添加_未超出(b,fanwei(qizi.位置+Vector2i(1,0)))
	return b
func leixing_si(qizi:类棋子)->Array:
	var b=[]
	var a=[-1,1]
	for x in a:
		for y in a:
			添加_未超出(b,fanwei(qizi.位置+Vector2i(x,y),区域.将,qizi.敌方))
	return b
func leixing_jiang(qizi:类棋子)->Array:
	var b=[]
	var a=[-1,1]
	for x in a:
		添加_未超出(b,fanwei(qizi.位置+Vector2i(x,0),区域.将,qizi.敌方))
	for y in a:
		添加_未超出(b,fanwei(qizi.位置+Vector2i(0,y),区域.将,qizi.敌方))
	return b
func leixing_jiang_duijiang_gongji(qizi:类棋子)->Array:
	var a=Vector2i(0,1) if qizi.敌方 else Vector2i(0,-1)
	var b:Array=[]
	var c:Array=leixing_xian(qizi.位置,a)
	if c.size()>1:
		c[0].append(c[1])
		c=c[0]
		c.reverse()
		for q in c.size():
			var i=c[q]
			if not fanwei(i,区域.将,!qizi.敌方):break
			b.append(i)
	else :
		b=c[0]
		#print(b.slice(-3))
		return b.slice(-3)
	return b
	

#####
func leixing_ma(f:Vector2i,qizi:类棋子)->Array:
	var b=fanwei(f+qizi.位置)
	if not b or weizi_qizi.get(b):return []
	var a=[]
	添加_未超出(a,fanwei(qizi.位置+转向(Vector2i(2,1),f)))
	添加_未超出(a,fanwei(qizi.位置+转向(Vector2i(2,-1),f)))
	return a
func leixing_ma_弱点(f:Vector2i,qizi:类棋子)->Array:
	var a=[]
	添加_未超出(a,fanwei(qizi.位置+f))
	return a
func leixing_xiang(f:Vector2i,qizi:类棋子)->Array:
	var b=fanwei(qizi.位置+转向(Vector2i(1,1),f),区域.半,qizi.敌方)
	if not b or weizi_qizi.get(b):return []
	var a=[]
	添加_未超出(a,fanwei(qizi.位置+转向(Vector2i(2,2),f),区域.半,qizi.敌方))
	return a
func leixing_xiang_弱点(f:Vector2i,qizi:类棋子)->Array:
	var a=[]
	添加_未超出(a,fanwei(qizi.位置+转向(Vector2i(1,1),f),区域.半,qizi.敌方))
	return a
func 转向(a:Vector2i,方向:Vector2i):
	match 方向:
		Vector2i.UP:
			return Vector2i(a.y,-a.x)
		Vector2i.DOWN:
			return Vector2i(-a.y,a.x)
		Vector2i.RIGHT:
			return a
		Vector2i.LEFT:
			return Vector2i(-a.x,-a.y)
####
func leixing_xian(w:Vector2i,f:Vector2i)->Array:
	var a=[]
	var c=[a]
	var b:Vector2i=w
	while true:
		b=b+f
		if fanwei(b)==null :
			break
		if weizi_qizi.get(b):
			c.append(b)
			break
		a.append(Vector2i(b))
	return c
func leixing_ce(f:Vector2i,qizi:类棋子)->Array:
	var a:Array
	var b=leixing_xian(qizi.位置,f)
	a=b[0]
	if b.size()>1:a.append(b[1])
	return a
func leixing_pao(f:Vector2i,qizi:类棋子)->Array:
	var a:Array
	var b=leixing_xian(qizi.位置,f)
	a=b[0]
	if b.size()>1:
		if weizi_qizi.get(b[1]).difang==qizi.敌方:
			a.append(b[1])
		b=leixing_xian(b[1],f)
		if b.size()>1:
			if weizi_qizi.get(b[1]).difang!=qizi.敌方:
				a.append(b[1])
	return a
func leixing_pao_攻击(f:Vector2i,qizi:类棋子)->Array:
	var a:Array=[]
	var b=leixing_xian(qizi.位置,f)
	if b.size()>1:
		b=leixing_xian(b[1],f)
		a.append_array(b[0])
		if b.size()>1:a.append(b[1])
	return a
func leixing_pao_弱点(f:Vector2i,qizi:类棋子)->Array:
	var a:Array=[]
	var b=leixing_xian(qizi.位置,f)
	a=b[0]
	if b.size()>1:
		a.append(b[1])
		b=leixing_xian(b[1],f)
		a.append_array(b[0])
		if b.size()>1:a.append(b[1])
	return a
####

static  func fangzuan(a:Vector2i):
	return Vector2i(8,9)-a
func 添加_未超出(a:Array,b):
	if b is Vector2i:a.append(b)
######################################################################################


var 被绝杀方=null
#位置>选择集
var 绝杀_可选路径:Dictionary[Vector2i,Array]={}

func 绝杀(difang:bool):
	##绝杀_可选路径={}
	assert(绝杀_可选路径.size()==0)#一回合只会触发一次,且每回合都会清除
	被绝杀方=difang
	
	
	var 受击方:Qizi=tu_gongji_将[difang]
	var 炮架=保护_哪些位置_炮架(受击方)
	var g=tu_gongji.get(difang).get(受击方.weizi) as Array[Qizi]
	var 弱点区:Array[区]=[]
	for g_q in g:
		var 弱点=g_q.fanwei_攻击_弱点.get(受击方.weizi) as Array
		弱点=弱点.filter(func (a):return a not in 炮架)
		var q=区.new(弱点,g_q.weizi,self)
		弱点区.append(q)
	
	for q:Qizi in 敌我[difang].get_children():
		if 拿起_受击.get(q.weizi,{}).has(受击方.weizi):
			绝杀_可选路径.set(q.weizi,是否引起变化(q,弱点区,{"分离":true}))
		else :
			绝杀_可选路径.set(q.weizi,是否引起变化(q,弱点区))
	
	
	##躲避 补丁  受击方主动躲避
	var j= 绝杀_可选路径.get(受击方.weizi) as Array[选择]
	var 将_移动:Array=受击方.fanwei.get("将").get(Vector2i.ZERO).get(刷新.移动)
	选择.初始_受击(j,self,受击方)
	for x in j:
		if fanwei(x.weizi,区域.将,difang) is Vector2i:
			if  x.受击.get(true):
				x.yiqi.erase("一起")
			else :
				x.yiqi.set("一起",true)
				
			if x.类型.length()>1 and not x.受击.get(false) and  x.weizi in 将_移动:
				if not x.yiqi.has("分离"):
					x.类型="将"
					x.yiqi.set("分离",true)

	if 是_绝杀():
		youxi_jiesu=true
		绝杀_.emit(difang,true)
	else :
		绝杀_.emit(difang,false)
signal 绝杀_

func 是_绝杀()->bool:
	for q:Array[选择] in 绝杀_可选路径.values():
		for x in q:
			if not x.yiqi.is_empty():
				return false
	return true
		
######
class 区:
	var 弱点_占用:Array[Vector2i]
	var 弱点_无占用:Array[Vector2i]
	var 棋子_在区内:bool
	var 击杀:Vector2i
	func _init(弱点_:Array,击杀_:Vector2i,q:Qipan) -> void:
		for w in 弱点_:
			if q.weizi_qizi.get(w) is Qizi:
				弱点_占用.append(w)
			else :
				弱点_无占用.append(w)
		击杀=击杀_
	func 更换棋子(qizi:Vector2i):
		棋子_在区内=qizi in 弱点_占用
	func 移动有效(to:Vector2i,yiqi:Dictionary)->Dictionary:
		var a:=yiqi.duplicate()
		var 起:=yiqi.has("一起")
		var 落:= not to in 弱点_占用
		if not (起 or 落):return {}  #无效
		var 落1=(落 and to in 弱点_无占用)
		if 起:
			if (起 and 棋子_在区内)!=落1 or to ==击杀:pass
			else :a.erase("一起")
		if yiqi.has("分离"):
			if 落1 or to ==击杀:pass
			else :a.erase("分离")
		return a
		
func 是否引起变化(qizi:Qizi,qu:Array[区],yiqi=null)->Array[选择]:
	for q in qu:
		q.更换棋子(qizi.weizi)
	var a:Array[选择]
	if yiqi:a=选择.生成_所有(qizi,yiqi)
	else :a=选择.生成_所有(qizi)
	for x in a:
		var b:Dictionary=qu[0].移动有效(x.weizi,x.yiqi)
		if qu.size()>1:
			for i in range(1,qu.size()):
				var b1={}
				for k in qu[i].移动有效(x.weizi,x.yiqi).keys():
					if b.has(k):b1.set(k,true)
				b=b1
				if b.is_empty():break
		x.yiqi=b
	return a

#####################################
###自己回合 不该走的
##
func 避免送对将()->Qizi:
	var q1=tu_gongji_将[true].weizi
	var q2=tu_gongji_将[false].weizi
	if q1.x==q2.x:
		var a=0
		var c=0
		for y in range(q1.y+1,q2.y):
			if weizi_qizi.get(Vector2i(q2.x,y)) is Qizi:
				a+=1
				if a==1:c=y
				else :break
		if a==1:return weizi_qizi.get(Vector2i(q2.x,c))
	return null

##攻击该棋子 哪些位置 会成为 敌人的炮架
func 保护_哪些位置_炮架(qizi:Qizi)->Array:
	var qizis= tu_gengxing.get(qizi.weizi,[])
	var r=[]
	for qi:Qizi in qizis:
		if qi.is_queued_for_deletion()  \
		or qi.difang==qizi.difang:continue
		if not "炮" in qi.leixing:continue
		#确认为 没有 炮架 的 炮
		var a= qi.fanwei_刷新.get(qizi.weizi)
		if not "炮" in a.类型:continue
		if  qi.fanwei.get("炮").get(a.get("分区")).get(刷新.攻击,{}).has(qizi.weizi):continue
		
		var b= qi.fanwei_刷新.get(qizi.weizi)
		var b1:Array= qi.fanwei.get("炮").get(b.get("分区"),{}).get(刷新.移动,[])
		if b1.size()>0 and weizi_qizi.get(b1[-1]):b1.pop_back()
		r.append_array(b1)
	return r
#棋子位置>  #受击位置 敌人位置 敌人弱点区
var 拿起_受击:Dictionary[Vector2i,Dictionary]
func 拿起_受击_1():
	拿起_受击={}
	for q:Qizi in weizi_qizi.values():
		if not q:continue
		var a= 拿起_有哪些会被攻击(q)
		#print(a)
		if a:拿起_受击.set(q.weizi,a)
func 拿起_有哪些会被攻击(qizi:Qizi)->Dictionary:
	var w=qizi.weizi
	assert(weizi_qizi.get(w))
	weizi_qizi.set(qizi.weizi,null)
		
	var qizis= tu_gengxing.get(w,[])
	#受击位置 敌人位置 敌人弱点区
	var a1={}
	for qi:Qizi in qizis:
		if qi.is_queued_for_deletion()  \
		or qi.difang==qizi.difang:continue
		var a= 配置.qizi_(qi)
		a.更新=false
		a.功能=刷新.攻击
		var b= qi.fanwei_刷新.get(w)
		assert(b)
		a.分区=b.分区
		a.类型=b.类型
		var h= leixing_(a)
		
		for i in h.get(刷新.攻击).keys():
			var q=weizi_qizi.get(i)
			if q is Qizi :
				if q.difang!=qizi.difang:continue
				a.功能=刷新.弱点
				var h2= leixing_(a)
				var h3=h2.get(刷新.弱点).keys()
				a1.get_or_add(q.weizi,{}).set(qi.weizi,h3)
	weizi_qizi.set(w,qizi)
	return a1
#############################悔棋
func 悔棋_记录(w,w2):
	var a=[w,w2]
	var c:Qizi= weizi_qizi.get(w)
	a.append(c.leixing)
	var h=weizi_qizi.get(w2)
	if h is Qizi:
		a.append_array([h.leixing,h.difang])
	huisu_1.append(a)
#起始位置 落子位置 类型 吃子类型 敌我
var 锁定=false
var huisu_1:Array
signal 悔棋_
@rpc("any_peer", "call_remote", "reliable", 1)
func 悔棋(被调用=false):
	if 锁定:return
	var  动画_棋子1=动画_棋子
	动画_棋子=false
	var b=huisu_1.pop_back()
	if not b:return
	var h:Qizi= weizi_qizi.get(b[1])
	h.fanwei_cusi=false  #禁用常规流程的 进入下回合,采取手动
	weizi_qizi.set(b[1],null)
	h.yidong(b[0],true)
	h.leixing=b[2]
	if b.size()==5:
		fangzi(b[1],b[3],b[4])
	if huisu_1.size()>0:
		var a1=huisu_1[-1]
		上一步.huizi(a1[0],a1[1])
	else :
		上一步.huizi()
	youxi_jiesu=false
	hui=!hui
	suaxing(h,b[1])
	suaxing(h,b[0])
	动画_棋子=动画_棋子1
	悔棋_.emit()
	状态刷新()
	if not 被调用:
		rpc("悔棋",true)
	
func 会被攻击_将(difang,w)->bool:
	return tu_gongji.get(difang).has(w) or w in tu_gongji_对将


##主要用于 提示出错时,造成部分有效选项不可用
var 提示约束:bool=true
