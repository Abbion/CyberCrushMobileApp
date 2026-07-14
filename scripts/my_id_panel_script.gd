#Refactor 1
extends Control

@export var user_attribute_entry: PackedScene
@export var popup_log_entry: PackedScene

@onready var data_container: VBoxContainer = $main_margin/main_v_box/data_container
@onready var attributes: VBoxContainer = $main_margin/main_v_box/data_container/attributes_margin/attributes_scroll/attributes
@onready var username_label: Label = $main_margin/main_v_box/data_container/username_label
@onready var user_code_label: Label = $main_margin/main_v_box/data_container/user_code_label

@onready var spinner_container: CenterContainer = $main_margin/main_v_box/spinner_container
@onready var overlay: MarginContainer = $overlay
@onready var empty_log_label: Label = $overlay/overlay_center/popup_log_container/popup_log_margin/popup_data/empty_log_label
@onready var popup_log_scroll: ScrollContainer = $overlay/overlay_center/popup_log_container/popup_log_margin/popup_data/log_scroll_container
@onready var popup_log: VBoxContainer = $overlay/overlay_center/popup_log_container/popup_log_margin/popup_data/log_scroll_container/log_stack

#TODO Clean this. This is a quick fix for 1.0.9
const sorted_parameters: Array = ["imie", "nazwisko", "wiek", "rasa", "przynależność", "ubezpieczenie", "cdp", "poziom walki", "implanty bojowe", "implanty techniczne"]

func _ready() -> void:
	spinner_container.show()
	data_container.hide()
	var user_data := await ServerRequest.user_data()
	build_data_entires(user_data)
	spinner_container.hide()
	data_container.show()

func build_data_entires(user_data: GlobalTypes.UserData) -> void:
	AppSessionState.set_can_publish_posts(user_data.can_publish_posts)
	AppSessionState.set_cyber_defence_level(user_data.cyber_defence_level)
	
	username_label.text = user_data.username
	user_code_label.text = str(user_data.personal_number)
	
	var extra_data: Dictionary = user_data.extra_data
	
	#TODO Clean this. This is a quick fix for 1.0.9
	for parameter in sorted_parameters:
		if parameter == "cdp":
			var cyber_defence_attribute_instance = user_attribute_entry.instantiate()
			cyber_defence_attribute_instance.key = "cyber defence pack"
			cyber_defence_attribute_instance.value = GlobalConstants.CYBER_DEFENCE_PACK_NAME[user_data.cyber_defence_level]
			attributes.add_child(cyber_defence_attribute_instance)
			continue
		
		if extra_data.has(parameter):
			var user_attribute_instance = user_attribute_entry.instantiate()
			user_attribute_instance.key = parameter
		
			var attribute_value = extra_data[parameter]
		
			if typeof(attribute_value) == TYPE_FLOAT:
				var value_as_int = int(attribute_value)
				var can_be_int = attribute_value - value_as_int == 0
			
				if can_be_int:
					user_attribute_instance.value = str(value_as_int)
				else:
					user_attribute_instance.value = str(attribute_value)
			else:
				user_attribute_instance.value = str(attribute_value)
		
			attributes.add_child(user_attribute_instance)
			extra_data.erase(parameter)
	
	for key in extra_data:
		var user_attribute_instance = user_attribute_entry.instantiate()
		user_attribute_instance.key = key
		#TODO check the type of extra_data[key] and convert float, int, bool into str
		
		var attribute_value = user_data.extra_data[key]
		
		if typeof(attribute_value) == TYPE_FLOAT:
			var value_as_int = int(attribute_value)
			var can_be_int = attribute_value - value_as_int == 0
			
			if can_be_int:
				user_attribute_instance.value = str(value_as_int)
			else:
				user_attribute_instance.value = str(attribute_value)
			
		else:
			user_attribute_instance.value = str(attribute_value)
		
		attributes.add_child(user_attribute_instance)

func _on_logout_button_button_down() -> void:
	GlobalSignals.logout.emit()

func build_bug_log() -> void:
	var popup_list := PopupDisplayServer.popup_list
	empty_log_label.show()
	
	if popup_list.is_empty():
		return
	
	empty_log_label.hide()
	popup_log_scroll.show()
	
	for entry in popup_log.get_children():
		popup_log.remove_child(entry)
		entry.queue_free()
	
	for index in range(popup_list.size() -1, -1, -1):
		var popup = popup_list[index]
		var popup_entry = popup_log_entry.instantiate()
		popup_entry.type = popup.type
		popup_entry.short_description = popup.content
		popup_entry.long_description = popup.verbose
		popup_log.add_child(popup_entry)

func on_popup_log_button_pressed() -> void:
	build_bug_log()
	overlay.show()

func on_back_button_pressed() -> void:
	overlay.hide()
