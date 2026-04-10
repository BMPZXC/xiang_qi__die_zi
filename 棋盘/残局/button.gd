extends Button
signal a
func _ready() -> void:
	$"/root/声音".按钮音效(self)
func _pressed() -> void:
	a.emit(text)
