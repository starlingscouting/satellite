class_name StarlingUIMainTransferQRTransferOutgoingPage
extends Control

@export_group("Components")
@export var qr_code_rect: QRCodeRect
@export var jump_spinbox: SpinBox
@export var progress_label: Label
@export var progress_bar: ProgressBar

var chunks: Array[PackedInt64Array] = []
var chunk_size: int = 720
var original_size: int = 0
var cdf: PackedFloat32Array = []

var droplet_history: Array[PackedByteArray] = []
var current_index: int = -1
var timer: Timer


func begin_transfer() -> void:
	if timer:
		timer.stop()
		timer.queue_free()
		timer = null
	chunks.clear()
	droplet_history.clear()
	current_index = -1

	var source_dict: Dictionary = StarlingSessionStorage.to_transfer_dict()
	if source_dict.is_empty():
		return
	
	timer = Timer.new()
	timer.one_shot = false
	timer.timeout.connect(_on_step_to_next_pressed)
	add_child(timer)
	
	var source_data: PackedByteArray = var_to_bytes(source_dict)
	
	original_size = source_data.size()
	chunks.clear()

	assert(chunk_size % 8 == 0, "chunk_size must be a multiple of 8")

	var num_chunks: int = ceili(float(original_size) / chunk_size)
	for i: int in range(num_chunks):
		var start: int = i * chunk_size
		var slice: PackedByteArray = source_data.slice(start, mini(start + chunk_size, original_size))
		if slice.size() < chunk_size:
			slice.resize(chunk_size)
		chunks.append(slice.to_int64_array())
	
	_build_cdf(num_chunks)

	var initial_batch: int = maxi(1, ceili(num_chunks * 1.2))
	for i: int in range(initial_batch):
		droplet_history.append(next_droplet())
	
	_go_to_packet(0)

	timer.wait_time = 1.0


func next_droplet() -> PackedByteArray:
	if chunks.is_empty():
		return PackedByteArray()
	
	var k: int = chunks.size()
	var seed_val: int = randi()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_val

	var degree: int = sample_degree(rng.randf())
	var indices: Array = range(k)
	for i: int in range(degree):
		var swap_idx: int = rng.randi_range(i, k - 1)
		var tmp: int = indices[i]
		indices[i] = indices[swap_idx]
		indices[swap_idx] = tmp

	var word_count: int = int(chunk_size / 8.0)
	var payload_words: PackedInt64Array = PackedInt64Array()
	payload_words.resize(word_count)

	if degree == 1:
		payload_words = chunks[indices[0]].duplicate()
	else:
		for i: int in range(degree):
			var chunk: PackedInt64Array = chunks[indices[i]]
			for w: int in range(word_count):
				payload_words[w] ^= chunk[w]
	
	var packet: PackedByteArray = PackedByteArray()
	packet.resize(10)
	packet.encode_u32(0, seed_val)
	packet.encode_u16(4, k)
	packet.encode_u32(6, original_size)
	packet.append_array(payload_words.to_byte_array())
	return packet


func _build_cdf(k: int, c: float = 0.1, delta: float = 0.05) -> void:
	var rho: PackedFloat32Array = PackedFloat32Array()
	rho.resize(k + 1)
	rho[1] = 1.0 / k
	for d: int in range(2, k + 1):
		rho[d] = 1.0 / (d * (d - 1))
	
	var r: float = c * log(k / delta) * sqrt(k)
	var spike: int = maxi(1, int(round(k / r)))
	var tau: PackedFloat32Array = PackedFloat32Array()
	tau.resize(k + 1)
	for d: int in range(1, k + 1):
		if d < spike:
			tau[d] = r / (d * k)
		elif d == spike:
			tau[d] = (r * log(r / delta)) / k
	
	var z: float = 0.0
	for d: int in range(1, k + 1):
		z += rho[d] + tau[d]
	
	cdf.resize(k + 1)
	var cumulative: float = 0.0
	for d: int in range(1, k + 1):
		cumulative += (rho[d] + tau[d]) / z
		cdf[d] = cumulative


func sample_degree(u: float) -> int:
	for d: int in range(1, cdf.size()):
		if u <= cdf[d]:
			return d

	return cdf.size() - 1


func _go_to_packet(index: int) -> void:
	if droplet_history.is_empty():
		return
	
	current_index = posmod(index, droplet_history.size())
	var packet: PackedByteArray = droplet_history[current_index]

	qr_code_rect.data = packet
	qr_code_rect.queue_redraw()

	_update_ui()


func _update_ui():
	var total_generated: int = droplet_history.size()
	var display_num: int = current_index + 1

	progress_label.text = "Packet %03d of %03d" % [display_num, total_generated]

	progress_bar.min_value = 1
	progress_bar.max_value = total_generated
	progress_bar.value = display_num

	jump_spinbox.set_block_signals(true)
	jump_spinbox.min_value = 1
	jump_spinbox.max_value = total_generated
	jump_spinbox.value = display_num
	jump_spinbox.set_block_signals(false)


func _on_auto_switch_toggled(toggled_on: bool) -> void:
	if toggled_on and not chunks.is_empty():
		timer.start()
	else:
		timer.stop()


func _on_speed_value_changed(value: float) -> void:
	timer.wait_time = maxf(0.5, value)


func _on_jump_to_packet_value_changed(value: float) -> void:
	_go_to_packet(int(value) - 1)


func _on_step_to_start_pressed() -> void:
	_go_to_packet(0)


func _on_step_to_previous_pressed() -> void:
	if current_index > 0:
		_go_to_packet(current_index - 1)


func _on_step_to_next_pressed() -> void:
	_go_to_packet(current_index + 1)


func _on_step_to_last_pressed() -> void:
	_go_to_packet(droplet_history.size() - 1)
