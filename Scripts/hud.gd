# Fourni : affiche le score et les PV, écoute les signaux du GameManager.
extends CanvasLayer

@onready var score_label: Label = $ScoreLabel
@onready var life_label: Label = $LifeLabel
@onready var pickup_sound: AudioStreamPlayer = $PickupSound

func _ready() -> void:
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.player_life_changed.connect(_on_player_life_changed)
	score_label.text = str(GameManager.score)

func _on_score_changed(score: int) -> void:
	score_label.text = str(score)
	pickup_sound.play()
	# Score punch (vu dans la partie Juice du TD Shoot them up)
	score_label.pivot_offset = score_label.size / 2.0
	score_label.scale = Vector2(1.4, 1.4)
	create_tween().tween_property(score_label, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_player_life_changed(life: int) -> void:
	life_label.text = "PV : %d" % max(life, 0)
