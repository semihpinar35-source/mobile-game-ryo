class_name FloatingText
extends Label3D

func start(text_content: String, color: Color = Color.WHITE, is_crit: bool = false) -> void:
	text = text_content
	modulate = color
	billboard = BaseMaterial3D.BILLBOARD_ENABLED
	no_depth_test = true
	font_size = 48 if is_crit else 36
	outline_size = 8
	outline_modulate = Color(0, 0, 0, 0.9)
	
	var tween: Tween = create_tween()
	var target_pos: Vector3 = position + Vector3(randf_range(-0.3, 0.3), 1.8, randf_range(-0.2, 0.2))
	
	# Yukarı doğru süzülme ve kaybolma animasyonu
	tween.tween_property(self, "position", target_pos, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.9).set_delay(0.3)
	tween.tween_callback(queue_free)
