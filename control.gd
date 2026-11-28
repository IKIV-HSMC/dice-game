extends Node2D

@onready var dices_node: Node2D = $Dices
@onready var roll_button: Button = $roll
@onready var score_label: Label = $Score
@onready var roll_timer: Timer = $RollTime
@onready var chips_label: Label = $Chips
@onready var mult_label: Label = $Mult

var scoring := Scoring.new()

const BASE_FLICKS := 10    # số lần đổi mặt của xúc xắc đầu tiên
const STAGGER := 4         # mỗi xúc xắc sau dừng muộn hơn chừng này nhịp

var rng := RandomNumberGenerator.new()
var dice_list: Array[Sprite2D] = []
var stop_at: Array[int] = []        # nhịp mà từng xúc xắc sẽ dừng
var final_values: Array[int] = []   # kết quả thật của từng xúc xắc
var roll_count := 0
var total_score := 0                # tổng điểm cộng dồn qua các lượt

func _ready() -> void:
	rng.randomize()
	for child in dices_node.get_children():
		if child is Sprite2D:
			dice_list.append(child)
			child.frame = 0
	score_label.text = "0"
	roll_button.pressed.connect(_on_roll_pressed)
	roll_timer.timeout.connect(_on_roll_timer_timeout)
	chips_label.add_theme_color_override("font_color", Color(0.3, 0.6, 1.0))
	mult_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	chips_label.text = "0"
	mult_label.text = "0"

func _on_roll_pressed() -> void:
	chips_label.text = "0"
	mult_label.text = "0"
	score_label.text = "0"
	roll_button.disabled = true
	roll_count = 0
	stop_at.clear()
	final_values.clear()
	for i in dice_list.size():
		stop_at.append(BASE_FLICKS + i * STAGGER)
		final_values.append(rng.randi_range(1, 6))
	roll_timer.start()

func _on_roll_timer_timeout() -> void:
	roll_count += 1
	var all_done := true
	for i in dice_list.size():
		var d := dice_list[i]
		if roll_count < stop_at[i]:
			all_done = false
			d.frame = rng.randi_range(0, 5)
		else:
			d.frame = final_values[i] - 1
			d.rotation = 0
	if all_done:
		roll_timer.stop()
		_show_score()
		roll_button.disabled = false

func _show_score() -> void:
	var result := scoring.evaluate(final_values)
	var round_score: int = result["score"]
	total_score += round_score

	chips_label.text = str(result["chips"])
	mult_label.text = str(snappedf(result["mult"], 0.01))

	var text := "%d\n" % round_score
	score_label.text = text
