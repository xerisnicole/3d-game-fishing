extends Panel

@onready var master_slider: HSlider = $VolumeSettingsContainer/SliderContainer/MasterVolumeSlider
@onready var music_slider: HSlider = $VolumeSettingsContainer/SliderContainer/MusicVolumeSlider
@onready var sfx_slider: HSlider = $VolumeSettingsContainer/SliderContainer/SFXVolumeSlider
@onready var ambient_slider: HSlider = $VolumeSettingsContainer/SliderContainer/AmbientVolumeSlider

func _ready() -> void:
	master_slider.value_changed.connect(_on_master_volume_changed)
	music_slider.value_changed.connect(_on_music_volume_changed)
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	ambient_slider.value_changed.connect(_on_ambient_volume_changed)


func _on_master_volume_changed(value: float) -> void:
	_set_bus_volume("Master", value)


func _on_music_volume_changed(value: float) -> void:
	_set_bus_volume("Music", value)


func _on_sfx_volume_changed(value: float) -> void:
	_set_bus_volume("SoundFX", value)


func _on_ambient_volume_changed(value: float) -> void:
	_set_bus_volume("Ambient", value)


func _set_bus_volume(bus_name: String, value: float) -> void:
	var bus_index = AudioServer.get_bus_index(bus_name)
	
	if bus_index == -1:
		return
	
	if value <= 0:
		AudioServer.set_bus_mute(bus_index, true)
	else:
		AudioServer.set_bus_mute(bus_index, false)
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(value / 100.0))
