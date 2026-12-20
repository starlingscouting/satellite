extends Node

signal state_changed(new_state: State)
signal station_found(station: Dictionary)
signal transfer_completed(received_from_station: Dictionary)
signal transfer_failed(reason: String)

enum State {
	OFFLINE,
	SCANNING,
	AWAITING_SELECTION,
	TRANSFERRING,
}

const DISCOVERY_PORT: int = 7673
const BEACON_MAGIC: String = "StarlingStationBeacon"

var state: State = State.OFFLINE
var station_id: String = ""
var station_name: String = ""
var discovered_cache: Dictionary[String, Dictionary] = {}
var outgoing_dict: Dictionary = {}
var abort_requested: bool = false

var _udp: PacketPeerUDP


func _process(_delta: float) -> void:
	if state != State.SCANNING or _udp == null:
		return
	
	while _udp.get_available_packet_count() > 0:
		var packet = _udp.get_var(false)
		var sender_ip: String = _udp.get_packet_ip()
		if packet is Dictionary and packet.get("magic") == BEACON_MAGIC:
			var sid: String = str(packet.get("station_id", ""))
			if sid.is_empty():
				continue
			if is_locked() and sid != station_id:
				continue
			
			var entry: Dictionary = {
				"station_id": sid,
				"station_name": str(packet.get("name", "????")),
				"host": sender_ip,
				"port": int(packet.get("tcp_port", -1))
			}
			
			var existing: Dictionary = discovered_cache.get(sid)
			if (
				existing == null
				or existing["host"] != entry["host"]
				or existing["port"] != entry["port"]
			):
				discovered_cache[sid] = entry
				station_found.emit(entry)
			
			if entry["sid"] == station_id:
				start_transfer(entry["sid"], outgoing_dict)
			
			if is_locked():
				break


func is_locked() -> bool:
	return not station_id.is_empty()


func init_transfer(satellite_dict: Dictionary) -> void:
	if state != State.OFFLINE:
		return
	
	abort_requested = false
	outgoing_dict = satellite_dict
	discovered_cache.clear()
	set_state(State.SCANNING)
	
	start_scan()


func select_station(sid: String) -> void:
	if state != State.AWAITING_SELECTION or not discovered_cache.has(sid):
		return
	
	var target: Dictionary = discovered_cache[sid]
	lock_station(target)
	await exchange(target["host"], target["port"])


func cancel_transfer() -> void:
	abort_requested = true
	if state == State.AWAITING_SELECTION:
		cleanup_to_offline()
	if state == State.SCANNING:
		stop_scan()


func lock_station(station_info: Dictionary):
	station_id = station_info["station_id"]
	station_name = station_info["station_name"]


func start_scan() -> Error:
	if state == State.TRANSFERRING:
		return ERR_BUSY
	if state == State.SCANNING:
		return OK
	
	_udp = PacketPeerUDP.new()
	var err: Error = _udp.bind(DISCOVERY_PORT)
	if err != OK:
		_udp = null
		return err
	
	discovered_cache.clear()
	set_state(State.SCANNING)
	set_process(true)
	return OK


func stop_scan() -> void:
	set_process(false)
	if _udp != null:
		_udp.close()
		_udp = null
	if state == State.SCANNING:
		set_state(State.OFFLINE)


func start_transfer(sid: String, satellite_dict: Dictionary) -> void:
	if state == State.TRANSFERRING or not discovered_cache.has(sid):
		return
	
	var target: Dictionary = discovered_cache[sid]
	stop_scan()
	abort_requested = false
	outgoing_dict = satellite_dict
	lock_station(target)
	await exchange(target["host"], target["port"], -1.0)


func exchange(host: String, port: int, timeout_sec: float = 8.0) -> void:
	set_state(State.TRANSFERRING)
	var peer: StreamPeerTCP = StreamPeerTCP.new()

	if peer.connect_to_host(host, port) != OK:
		cleanup_to_offline()
		transfer_failed.emit("Could not initiate connection.")
		return

	var deadline: int = Time.get_ticks_msec() + int(timeout_sec * 1000.0)
	while peer.get_status() == StreamPeerTCP.STATUS_CONNECTING:
		if abort_requested or Time.get_ticks_msec() > deadline:
			_exchange_failure(peer, "Connection timed out.")
			return
		peer.poll()
		await get_tree().process_frame
	
	if peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		_exchange_failure(peer, "Connection failed.")
		return
	
	if StarlingNetworkPacketFramer.send_dict(peer, outgoing_dict) != OK:
		_exchange_failure(peer, "Failed to send data to Station.")
		return
	
	var reader: StarlingNetworkPacketFramer.DictReader = StarlingNetworkPacketFramer.DictReader.new()
	var station_response: Variant = null

	while station_response == null:
		if abort_requested or (Time.get_ticks_msec() > deadline and timeout_sec >= 0.0):
			_exchange_failure(peer, "Connection timed out.")
			return
		
		peer.poll()
		var status: int = peer.get_status()
		if status != StreamPeerTCP.STATUS_CONNECTED and peer.get_available_bytes() == 0:
			_exchange_failure(peer, "Station disconnected before transfer was complete.")
			return
		
		station_response = reader.poll_dict(peer)
		if station_response == null:
			await get_tree().process_frame
	
	peer.disconnect_from_host()
	cleanup_to_offline()
	transfer_completed.emit(station_response)


func cleanup_to_offline() -> void:
	outgoing_dict = {}
	discovered_cache.clear()
	set_state(State.OFFLINE)


func set_state(new_state: State) -> void:
	if state != new_state:
		state = new_state
		state_changed.emit(state)


func _exchange_failure(peer: StreamPeerTCP, message: String) -> void:
	peer.disconnect_from_host()
	cleanup_to_offline()
	transfer_failed.emit(message)
