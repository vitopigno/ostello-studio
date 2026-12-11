extends Node


var _client: PacketPeerUDP = PacketPeerUDP.new()
var _commands: Array[String] = []
var _is_waiting: bool = false


func _ready():
	_client.connect_to_host("192.168.10.1", 8889)


func _process(_delta: float) -> void:
	if _is_waiting:
		if _client.get_available_packet_count() > 0:
			print(_client.get_packet().get_string_from_utf8())
			_is_waiting = false
			print("stop waiting...")
	elif not _commands.is_empty():
		var command: String = _commands.pop_front()
		print("Sending %s" % command)
		_is_waiting = true
		_client.put_packet(command.to_utf8_buffer())


func send_command(command: String) -> void:
	_commands.push_back(command)
