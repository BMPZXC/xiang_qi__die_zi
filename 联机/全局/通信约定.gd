extends Node
class_name TongXingYueDing
const 下线=    "下线!....."
const 寻找对手="寻找....对手!"
const 游戏中=  "游戏中!....."

const 请求对决="请求中!......"
const 在线="在线吗?"

static  func fasong(a:Array,b:PacketPeerUDP) :
	gesi(a)
	b.put_packet(JSON.stringify(a).to_utf8_buffer()) 
static  func jiesou(a:PacketPeerUDP)->Array:
	var b=a.get_packet().get_string_from_utf8()
	var c=JSON.new()
	if c.parse(b)==OK:
		return gesi(c.data)
	else :
		assert(false, "")
		return []

static func gesi(a:Array)->Array:
	assert(len(a)>=1, "")
	assert(typeof(a[0])==TYPE_STRING, "")
	return a
