extends Control

@onready var meta_upgrades_tab_container: TabContainer = $Panel/MetaUpgradesTabContainer

var tab_names = [
	"General Upgrades",
	"Human Upgrades"
]

func _ready() -> void:
	meta_upgrades_tab_container.set_tab_title(0, tab_names[0])
	meta_upgrades_tab_container.set_tab_title(1, tab_names[1])
