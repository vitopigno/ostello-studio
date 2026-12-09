extends Node


var udp = PacketPeerUDP.new()
var connected = false


func _ready():
	udp.connect_to_host("192.168.10.1", 8889)


func _process(_delta: float) -> void:
	if !connected:
		# Try to contact server
		udp.put_packet("command".to_utf8_buffer())
	if udp.get_available_packet_count() > 0:
		print("Connected: %s" % udp.get_packet().get_string_from_utf8())
		connected = true
