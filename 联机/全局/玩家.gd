extends Node
class_name Play
const port:int=22345
var ip:String
var peer:PacketPeerUDP

@warning_ignore("unused_signal")
signal jiesou(a:Array)
func fasong(a:Array):
	assert(a.size()>0)
	peer.set_dest_address(ip,port)
	TongXingYueDing.fasong(a,peer)
###############################################
#func _ready() -> void:
	#jiesou.connect(suaxing_)

#########################################
var yuesu=TongXingYueDing
var name_play:String
var weizi:int

signal suaxing(new:String,old:String)
func suaxing_(a):
	zuang_tai=a[0]

@warning_ignore("unused_signal")
signal qingqiu
var zuang_tai:String:
	set(a):
		if a==zuang_tai:return
		match a:
			yuesu.下线,yuesu.寻找对手,yuesu.游戏中:
				suaxing.emit(a)
				zuang_tai=a
		pass
@warning_ignore("shadowed_variable")
func _init(name_play_,udp,zuang_tai_,ip_) -> void:
	name_play=name_play_
	peer=udp
	zuang_tai=zuang_tai_
	ip=ip_
	jiesou.connect(suaxing_)
