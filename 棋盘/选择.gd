extends RefCounted
class_name 选择

var yiqi:Dictionary
var weizi:Vector2i
var 类型:String=""
######
var 无法一起移动:String=""
#true 一起 false 分离
var 受击:Dictionary[bool,bool]={true:false,false:false}
var 棋子:Qizi

static func 初始_受击(a:Array[选择],qipan:Qipan,qizi:Qizi)->Array[选择]:
	for x in a:
		var a1=qizi.限制移动(x.weizi)
		if a1.size()>=2:x.无法一起移动=a1[1]
		x._初始_受击(false,qipan,qizi)
	qipan.weizi_qizi.set(qizi.weizi,null)
	qipan.suaxing(qizi,qizi.weizi,qipan.刷新.攻击)
	qipan.tu_yazi_攻击()
	for x in a:
		x._初始_受击(true,qipan,qizi)
		x.棋子=qizi
	qipan.weizi_qizi.set(qizi.weizi,qizi)
	qipan.suaxing(qizi,qizi.weizi,qipan.刷新.攻击)
	qipan.tu_yazi_攻击()
	return a
func _初始_受击(y:bool,qipan:Qipan,qizi:Qizi):
	var l="将" in qizi.leixing and "将" not in 无法一起移动 if y else \
	"将" in 类型
	受击[y]=qipan.会被攻击_将(qizi.difang,weizi) if l \
	else qipan.tu_gongji.get(qizi.difang).has(weizi)
	
static  func 生成_所有(qizi:Qizi,y:Dictionary={"分离":true,"一起":true})->Array[选择] :
	if qizi.leixing.length()==1:y={"一起":true}
	var a=qizi.fanwei_移动.keys()
	var c:Array[选择]=[]
	c.resize(a.size())
	for i in a.size():
		var b=new()
		b.weizi=a[i]
		b.类型=qizi.fanwei_移动.get(a[i])
		b.yiqi=y.duplicate()
		c[i]=b
	return c

#func 反转():
	#var b=["一起","分离"]
	#for i in b:
		#if yiqi.has(i):yiqi.erase(i)
		#else :yiqi.set(i,true)
	
	
	
	
	
	
	
