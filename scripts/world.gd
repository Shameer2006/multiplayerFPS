extends Node3D

@onready var mainmenu: PanelContainer = $CanvasLayer/mainmenu
@onready var addressentry: LineEdit = $CanvasLayer/mainmenu/MarginContainer/VBoxContainer/addressentry

const player = preload("res://scenes/player.tscn")
const port = 9999
var enet = ENetMultiplayerPeer.new()



func _on_hostbutton_pressed() -> void:
	mainmenu.hide()
	enet.create_server(port)
	multiplayer.multiplayer_peer = enet
	multiplayer.peer_connected.connect(add_player)
	add_player(multiplayer.get_unique_id())


func _on_joinbutton_pressed() -> void:
	mainmenu.hide()
	enet.create_client("localhost",port)
	multiplayer.multiplayer_peer = enet

func add_player(peer_id):
	var player = player.instantiate()
	player.name = str(peer_id)
	add_child(player)
