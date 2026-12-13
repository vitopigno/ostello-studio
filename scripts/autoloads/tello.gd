extends Node


const TIMEOUT_MS: int = 5000

signal state_received(state: Dictionary)

var has_connection: bool = false

var _client: PacketPeerUDP = PacketPeerUDP.new()
var _server: UDPServer = UDPServer.new()
var _peers: Array[PacketPeerUDP] = []

var _commands: Array[Array] = []
var _is_waiting: bool = false
var _last_heartbeat: int = -1
var _commands_counter: int = -1


func _process(_delta: float) -> void:
	_server.poll()

	if _server.is_connection_available():
		var peer: PacketPeerUDP = _server.take_connection()
		var packet = peer.get_packet()
		print("Accepted peer: %s:%s" % [peer.get_packet_ip(), peer.get_packet_port()])
		print("Received data: %s" % [packet.get_string_from_utf8()])
		# Reply so it knows we received the message.
		peer.put_packet(packet)
		# Keep a reference so we can keep contacting the remote peer.
		_peers.append(peer)

		_last_heartbeat = Time.get_ticks_msec()

	for peer: PacketPeerUDP in _peers:
		if peer.get_available_packet_count() > 0:
			var packet: String = peer.get_packet().get_string_from_utf8()
			var state: Dictionary = {}

			for data: String in packet.split(";", false):
				if data.strip_edges().is_empty():
					continue

				var values: Array = data.split(":")
				state[values[0]] = values[1]

			state_received.emit(state)
			_last_heartbeat = Time.get_ticks_msec()
		elif Time.get_ticks_msec() - _last_heartbeat >= TIMEOUT_MS:
			print("timeout!")
			_peers.erase(peer)
			has_connection = false

	if _is_waiting:
		if _client.get_available_packet_count() > 0:
			var packet: String = _client.get_packet().get_string_from_utf8()

			print("Received response: %s" % packet)

			_is_waiting = false
			has_connection = true

			var command_id: int = _commands.pop_front()[1]

			emit_signal("command_%d_finished" % command_id, packet == "ok")
	elif not _commands.is_empty():
		var command: String = _commands.front()[0]
		print("Sending %s" % command)
		_is_waiting = true
		_client.put_packet(command.to_utf8_buffer())


func try_connection() -> void:
	#_peers.clear()
	#if _server.is_listening():
	#	_server.stop()

	#_is_waiting = false
	#_commands.clear()
	#if _client.is_socket_connected():
	#	_client.close()

	_client.connect_to_host("192.168.10.1", 8889)
	_server.listen(8890)

	await get_tree().create_timer(1.0).timeout

	send_command("command")


func send_command(command: String, force: bool = false) -> Signal:
	_commands_counter += 1

	add_user_signal("command_%d_finished" % _commands_counter, [
		{name: "completed", "type": TYPE_BOOL
	}])

	if force:
		_commands = [[command, _commands_counter]]
		_is_waiting = false
	else:
		_commands.push_back([command, _commands_counter])

	return Signal(self, "command_%d_finished" % _commands_counter)
