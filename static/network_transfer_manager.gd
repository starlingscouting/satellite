extends Node

signal state_changed(new_state: State)
signal stations_found(stations: Array[Dictionary])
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
var discovered_cache: Dictionary = {}
var outgoing_dict: Dictionary = {}
var abort_requested: bool = false


func is_locked() -> bool:
    return not station_id.is_empty()


func init_transfer(satellite_dict: Dictionary, scan_timeout: float = 2.0) -> void:
    if state != State.OFFLINE:
        return
    
    abort_requested = false
    outgoing_dict = satellite_dict
    discovered_cache.clear()
    set_state(State.SCANNING)

    var found: Array[Dictionary] = await scan_udp(scan_timeout)
    if abort_requested:
        cleanup_to_offline()
        return
    
    if is_locked() or found.size() == 1:
        var target: Dictionary = found[0]
        if not is_locked():
            lock_station(target)
        await exchange(target["host"], target["port"])
        return
    
    for entry: Dictionary in found:
        discovered_cache[entry["station_id"]] = entry
    
    set_state(State.AWAITING_SELECTION)
    stations_found.emit(found)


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


func lock_station(station_info: Dictionary):
    station_id = station_info["station_id"]
    station_name = station_info["station_name"]


func scan_udp(duration_sec: float) -> Array[Dictionary]:
    var udp: PacketPeerUDP = PacketPeerUDP.new()
    if udp.bind(DISCOVERY_PORT) != OK:
        return []
    
    var results_by_id: Dictionary = {}
    var deadline: int = Time.get_ticks_msec() + int(duration_sec * 1000.0)

    while Time.get_ticks_msec() < deadline and not abort_requested:
        while udp.get_available_packet_count() > 0:
            var packet = udp.get_var(false)
            var sender_ip: String = udp.get_packet_ip()
            if packet is Dictionary and packet.get("magic") == BEACON_MAGIC:
                var sid: String = str(packet.get("station_id", ""))
                if sid.is_empty():
                    continue
                if is_locked() and sid != station_id:
                    continue
                
                results_by_id[sid] = {
                    "station_id": sid,
                    "station_name": str(packet.get("name", "????")),
                    "host": sender_ip,
                    "port": int(packet.get("tcp_port", -1))
                }
                if is_locked():
                    break
        if is_locked() and not results_by_id.is_empty():
            break
        await get_tree().process_frame
    
    udp.close()

    var list: Array[Dictionary] = []
    for item: Dictionary in results_by_id.values():
        list.append(item)
    return list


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
            peer.disconnect_from_host()
            cleanup_to_offline()
            transfer_failed.emit("Connection timed out.")
            return
        peer.poll()
        await get_tree().process_frame
    
    if peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
        peer.disconnect_from_host()
        cleanup_to_offline()
        transfer_failed.emit("Connection failed.")
        return
    
    if StarlingNetworkPacketFramer.send_dict(peer, outgoing_dict) != OK:
        peer.disconnect_from_host()
        cleanup_to_offline()
        transfer_failed.emit("Failed to send data to Station.")
        return
    
    var reader: StarlingNetworkPacketFramer.DictReader = StarlingNetworkPacketFramer.DictReader.new()
    var station_response: Variant = null

    while station_response == null:
        if abort_requested or Time.get_ticks_msec() > deadline:
            peer.disconnect_from_host()
            cleanup_to_offline()
            transfer_failed.emit("Connection timed out.")
            return
        
        peer.poll()
        var status: int = peer.get_status()
        if status != StreamPeerTCP.STATUS_CONNECTED and peer.get_available_bytes() == 0:
            peer.disconnect_from_host()
            cleanup_to_offline()
            transfer_failed.emit("Station disconnected before transfer was complete.")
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