class_name Fuwuqi
extends Node

class PlaySelf extends Play:
	var time=Timer.new()
	func _zuangtai_guangbuo(a):
		if a==zuang_tai:return
		match zuang_tai:
			yuesu.寻找对手:
				time.stop()
			yuesu.游戏中:
				if multiplayer:
					multiplayer.multiplayer_peer=null
		match a:
			yuesu.下线,yuesu.游戏中:
				fasong([a])
			yuesu.寻找对手:
				time.start()
				_tan_ce()
	func _tan_ce():
		fasong([yuesu.寻找对手,name_play])
	
	var ip_pingbi:Array[String]=[]
	signal addnew(play:Play)
	var plays:Array[Play]=[]
	func cakan():
		if peer.get_available_packet_count() > 0:
			var  a=yuesu.jiesou(peer)
			var i=peer.get_packet_ip()
			var p=peer.get_packet_port()
			if p!=port:return
			if i in ip_pingbi:return
			print(a)
			var new=true
			for x in range(0,plays.size()):
				if not plays[x]:continue
				if plays[x].ip==i:
					plays[x].jiesou.emit(a)
					new=false
					match a[0]:
						yuesu.寻找对手:
							if a.size()<3:
								plays[x].fasong([zuang_tai,name_play,1])
						yuesu.下线:
							sancu_1(plays[x])
						yuesu.在线:
							if a[1]==0:
								plays[x].fasong([yuesu.在线,1])
			if new and (a[0]==yuesu.寻找对手 or a[0]==yuesu.游戏中):
				var b=Play.new(a[1],peer,a[0],i)
				b.weizi=plays.size()
				plays.append(b)
				addnew.emit(b)
				b.fasong([zuang_tai,name_play,1])
				
		
				
	class Zaima:
		var zai=false
		func  zaima(a):
			if a[0]==TongXingYueDing.在线 and a[1]==1:
				zai=true
	func sancu_1(a:Play):
		print("删除")
		plays[a.weizi]=null
		a.zuang_tai=yuesu.下线
	func sancu(a:Play):
		var d=0
		var c=Zaima.new()
		a.jiesou.connect(c.zaima)
		while d<10:
			a.fasong([yuesu.在线,0])
			await  get_tree().create_timer(0.1).timeout
			d+=1
			if d>=10:
				break
			elif c.zai:
				break
		if not c.zai:
			sancu_1(a)
		return c.zai
			
	func _init(name_play_,peer_,node:Node) -> void:
		suaxing.connect(_zuangtai_guangbuo)
		time.wait_time=10
		time.connect("timeout",_tan_ce)
		node.add_child(time)
		name_play=name_play_
		peer=peer_
		ip="255.255.255.255"
		屏蔽自己()

	func 屏蔽自己():
		for iface in IP.get_local_interfaces():
			ip_pingbi.append_array(iface.addresses)
			
		
	

var play_self:PlaySelf
var udp = PacketPeerUDP.new()
func _ready():
	udp.bind(Play.port)
	udp.set_broadcast_enabled(true)
	
	var text=""
	var config = ConfigFile.new()
	if config.load("user://scores.cfg")==OK:
		text=config.get_value("play","name",text)
		if text=="":
			text="???"
	else :
		text="???"
	play_self=PlaySelf.new(text,udp,self)
	
	add_child(play_self)
func _process(_delta):
	play_self.cakan()
	
func _notification(what):
	if what == NOTIFICATION_PREDELETE:
		play_self._zuangtai_guangbuo(TongXingYueDing.下线)
		
