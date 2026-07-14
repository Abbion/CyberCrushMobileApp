#Refactor 1
extends PanelContainer

@export var key := "Default key";
@export var value := "Default value";

@onready var key_label: Label = $attribute_margin/h_box_container/key_bg/key_margin/key
@onready var value_label: Label = $attribute_margin/h_box_container/value_bg/value_margin/value

func _ready() -> void:
	key_label.text = key;
	value_label.text = value;
