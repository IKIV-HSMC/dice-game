class_name Scoring
extends RefCounted

# Mỗi luật là một hàm nhận mảng giá trị xúc xắc và trả về Dictionary,
# các khóa đều tùy chọn:
#   "name":  tên luật (bắt buộc nếu luật áp dụng)
#   "chips": cộng thêm vào Chips
#   "mult":  cộng thêm vào Mult
#   "xmult": nhân Mult lên bấy nhiêu lần
# Trả về {} nếu luật không áp dụng.
#
# Điểm cuối = Chips x (Mult cơ bản + tổng "mult") x tích các "xmult")

const BASE_MULT := 1.0

# Chips của từng mặt xúc xắc
const FACE_CHIPS := {1: 10, 2: 20, 3: 30, 4: 40, 5: 50, 6: 60}

var rules: Array[Callable] = []

func _init() -> void:
	# THÊM LUẬT MỚI: viết hàm bên dưới rồi thêm tên hàm vào danh sách này
	rules = [
		rule_face_chips,
		rule_same_groups,
	]

func evaluate(values: Array[int]) -> Dictionary:
	var chips := 0
	var mult := BASE_MULT
	var xmult := 1.0
	var details: Array[String] = []
	for rule in rules:
		var r: Dictionary = rule.call(values)
		if r.is_empty():
			continue
		chips += r.get("chips", 0)
		mult += r.get("mult", 0)
		xmult *= r.get("xmult", 1.0)
		details.append(r["name"])
	var final_mult := mult * xmult
	return {
		"chips": chips,
		"mult": final_mult,
		"score": int(chips * final_mult),
		"details": details,
	}

# ---------- Các luật ----------

# Mỗi xúc xắc cho Chips theo mặt của nó (1 = 10, 2 = 20, ...)
func rule_face_chips(values: Array[int]) -> Dictionary:
	var sum := 0
	for v in values:
		sum += FACE_CHIPS[v]
	return {"name": "Điểm các mặt", "chips": sum}


func rule_same_groups(values: Array[int]) -> Dictionary:
	var add := 0
	for count in _counts(values).values():
		if count >= 2:
			add += count
	if add == 0:
		return {}
	return {"name": "Xúc xắc trùng nhau", "mult": add}

# ---------- Hàm hỗ trợ ----------

func _counts(values: Array[int]) -> Dictionary:
	var c := {}
	for v in values:
		c[v] = c.get(v, 0) + 1
	return c
