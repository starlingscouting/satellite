class_name StarlingNetworkPacketFramer
extends RefCounted


static func send_dict(peer: StreamPeerTCP, data: Dictionary) -> Error:
    var bytes: PackedByteArray = var_to_bytes(data)
    peer.put_u32(bytes.size())
    return peer.put_data(bytes)


class DictReader extends RefCounted:
    var expected_size: int = -1
    var buffer: PackedByteArray = PackedByteArray()

    func poll_dict(peer: StreamPeerTCP) -> Variant:
        if expected_size < 0:
            if peer.get_available_bytes() < 4:
                return null
            expected_size = peer.get_u32()
            if expected_size <= 0:
                return {}
        
        var remaining: int = expected_size - buffer.size()
        var available: int = peer.get_available_bytes()
        if available > 0 and remaining > 0:
            var to_read: int = mini(available, remaining)
            var res: Array = peer.get_data(to_read)
            if res[0] == OK:
                buffer.append_array(res[1])
        
        if buffer.size() >= expected_size:
            var decoded: Variant = bytes_to_var(buffer)
            if decoded is Dictionary:
                return decoded
            return {}
        
        return null