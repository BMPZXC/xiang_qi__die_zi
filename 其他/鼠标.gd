extends RefCounted
class_name 鼠标

var _按下:Vector2
func 是点击(event: InputEvent)->bool:
	if event is InputEventMouseButton :
		if event.button_index == MOUSE_BUTTON_LEFT: 
			if event.is_pressed() :
				_按下=event.position
			elif (_按下-event.position).length()<10:
				return true
	return false
