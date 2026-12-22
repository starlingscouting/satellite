class_name StarlingNetworkTransferManager
extends Node

signal scanning
signal found_stations(stations: Array[Dictionary])
signal handshake_completed(peer_info: Dictionary)
signal transfer_completed(peer_info: Dictionary, received_data: Dictionary)
signal transfer_failed(reason: String)

enum State {
	IDLE,
	DISCOVERING,
	CONNECTING,
	HANDSHAKING,
	TRANSFERRING,
	DONE,
}

const TCP_PORT: int = 7673
const UDP_PORT: int = 7674
const BROADCAST_MAGIC: String = "STARLING_STATION_BEACON"
const STATION_TIMEOUT: float = 3.5

var _state: State = State.IDLE

var _server: TCPServer = null
var _peer: StreamPeerTCP = null
var _udp: PacketPeerUDP = null

var _discovered_stations: Dictionary[String, Dictionary] = {}

var _peer_info: Dictionary = {}
var _received_data: Dictionary = {}
var _send_buffer: PackedByteArray = PackedByteArray()
var _recv_buffer: PackedByteArray = PackedByteArray()
var _sent_handshake: bool = false
var _sent_data: bool = false
var _got_data: bool = false
var _got_confirm: bool = false
var _expected_size: int = -1


func start_satellite() -> void:
	reset()
	
	_udp = PacketPeerUDP.new()
	var err: Error = _udp.bind(UDP_PORT)
	if err != OK:
		_fail("failed to bind UDP discovery port %d: %s" % [UDP_PORT, error_string(err)])
		return
	
	_state = State.DISCOVERING
	scanning.emit()


func _process(_delta: float) -> void:
	match _state:
		State.DISCOVERING:
			_listen_for_beacons()
		
		State.CONNECTING:
			if _peer == null:
				return
			_peer.poll()
			var status: StreamPeerTCP.Status = _peer.get_status()
			if status == StreamPeerTCP.STATUS_CONNECTED:
				_peer.set_no_delay(true)
				_state = State.HANDSHAKING
			elif status == StreamPeerTCP.STATUS_ERROR or status == StreamPeerTCP.STATUS_NONE:
				_fail("TCP connection failed.")
		
		State.HANDSHAKING, State.TRANSFERRING:
			if _peer == null:
				return
			_peer.poll()
			
			_send_pending_packets()
			_flush_send_buffer()
			_read_incoming_packets()
			if _peer == null:
				return
			_check_if_complete()
			
			if _peer == null:
				return
			
			if _peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
				_fail("peer disconnected unexpectedly.")
				return


func _listen_for_beacons() -> void:
	var changed: bool = false
	var now: float = Time.get_unix_time_from_system()
	
	while _udp.get_available_packet_count() > 0:
		var packet: PackedByteArray = _udp.get_packet()
		var sender_ip: String = _udp.get_packet_ip()
		var msg: Variant = bytes_to_var(packet)
		
		if msg is Dictionary and msg.get("magic", "" ) == BROADCAST_MAGIC:
			var station_name: String = msg.get("name", sender_ip)
			var host_port: int = msg.get("port", TCP_PORT)
			
			if not _discovered_stations.has(sender_ip) or _discovered_stations[sender_ip]["name"] != station_name:
				changed = true
			
			_discovered_stations[sender_ip] = {
				"ip": sender_ip,
				"port": host_port,
				"name": station_name,
				"last_seen": now,
			}
	
	if changed:
		found_stations.emit(_discovered_stations.values())


func _remove_stale_stations() -> void:
	var now: float = Time.get_unix_time_from_system()
	var changed: bool = false
	
	for ip in _discovered_stations.keys():
		if now - _discovered_stations[ip]["last_seen"] > STATION_TIMEOUT:
			_discovered_stations.erase(ip)
			changed = true
	
	if changed:
		found_stations.emit(_discovered_stations.values())


func _send_pending_packets() -> void:
	if _state == State.HANDSHAKING and not _sent_handshake:
		var handshake: Dictionary = {
			"type": "hello",
			"name": _get_local_identity(),
		}
		_send_dict(handshake)
		_sent_handshake = true
	
	if _state == State.TRANSFERRING and not _sent_data:
		var payload: Dictionary = {
			"type": "data",
			"dict": StarlingSessionStorage.to_transfer_dict(),
		}
		_send_dict(payload)
		_sent_data = true


func connect_to_station(host_ip: String, port: int) -> void:
	_peer = StreamPeerTCP.new()
	var err: Error = _peer.connect_to_host(host_ip, port)
	if err != OK:
		_fail("failed to connect to %s:%d" % [host_ip, port])
		return
	_state = State.CONNECTING


func _read_incoming_packets() -> void:
	if _peer == null or _peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		return
	
	var avail: int = _peer.get_available_bytes()
	if avail > 0:
		var chunk: Array = _peer.get_data(avail)
		if chunk[0] != OK:
			_handle_disconnect("failed to read incoming bytes: %s" % error_string(chunk[0]))
			return
		_recv_buffer.append_array(chunk[1])
	
	while _peer != null:
		if _expected_size == -1:
			if _recv_buffer.size() < 4:
				return
			_expected_size = _recv_buffer.decode_u32(0)
			_recv_buffer = _recv_buffer.slice(4)
		
		if _recv_buffer.size() < _expected_size:
			return
		
		var packet_bytes: PackedByteArray = _recv_buffer.slice(0, _expected_size)
		_recv_buffer = _recv_buffer.slice(_expected_size)
		_expected_size = -1
		
		var msg: Variant = bytes_to_var(packet_bytes)
		if msg is Dictionary:
			_handle_message(msg)
			if _peer == null:
				return


func _handle_message(msg: Dictionary) -> void:
	match msg.get("type", ""):
		"hello":
			_peer_info = msg
			_state = State.TRANSFERRING
			handshake_completed.emit(_peer_info.duplicate(true))
			_send_pending_packets()
		"data":
			_received_data = msg.get("dict", {})
			_got_data = true
			_send_dict({ "type": "confirm" })
			_check_if_complete()
		"confirm":
			print(msg)
			_got_confirm = true
			_check_if_complete()


func _check_if_complete() -> void:
	print("checking")
	if _state != State.TRANSFERRING or _peer == null:
		return
	if _got_data and _got_confirm and _send_buffer.is_empty():
		_finalize_exchange()


func _finalize_exchange() -> void:
	print("who up finalizing it")
	_state = State.DONE
	var final_info: Dictionary = _peer_info.duplicate(true)
	var final_data: Dictionary = _received_data.duplicate(true)
	_close_connections()
	transfer_completed.emit(final_info, final_data)


func _handle_disconnect(reason: String) -> void:
	if _peer != null:
		_peer.disconnect_from_host()
		_peer = null
	
	transfer_failed.emit(reason)
	
	reset()


func _flush_send_buffer() -> void:
	while not _send_buffer.is_empty():
		var result: Array = _peer.put_partial_data(_send_buffer)
		var err: int = result[0]
		var sent: int = result[1]
		
		if err != OK:
			_handle_disconnect("send failed: %s" % error_string)
			return
		
		if sent == 0:
			return
		
		if sent >= _send_buffer.size():
			_send_buffer.clear()
		else:
			_send_buffer = _send_buffer.slice(sent)


func _send_dict(data: Dictionary) -> void:
	var payload: PackedByteArray = var_to_bytes(data)
	var header: PackedByteArray = PackedByteArray()
	header.resize(4)
	header.encode_u32(0, payload.size())
	_send_buffer.append_array(header)
	_send_buffer.append_array(payload)


func _get_local_identity() -> String:
	return StarlingSessionConfig.satellite_name


func _fail(reason: String) -> void:
	_close_connections()
	transfer_failed.emit(reason)


func _stop_discovery() -> void:
	if _udp != null:
		_udp.close()
		_udp = null


func _close_connections() -> void:
	_stop_discovery()
	if _peer != null:
		_peer.disconnect_from_host()
		_peer = null
	if _server != null:
		_server.stop()
		_server = null


func reset(vars_only: bool = false) -> void:
	if not vars_only:
		_close_connections()
		_state = State.IDLE
	_peer_info.clear()
	_received_data.clear()
	_send_buffer.clear()
	_recv_buffer.clear()
	_sent_handshake = false
	_sent_data = false
	_got_data = false
	_got_confirm = false
	_expected_size = -1
