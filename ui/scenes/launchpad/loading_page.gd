class_name StarlingUILaunchpadLoadingPage
extends Control

enum LoadState { IDLE, RESOURCE, INSTANTIATING }

@export var progress_bar: ProgressBar

var _state: LoadState = LoadState.IDLE
var _progress: Array = []
var _task_id: int = -1
var _main_instance: Node = null

@onready var launchpad_root: Control = get_tree().current_scene


func _ready() -> void:
	set_process(false)


func start_loading() -> void:
	if _state != LoadState.IDLE:
		return
	
	_state = LoadState.RESOURCE
	
	var err: Error = ResourceLoader.load_threaded_request("res://ui/scenes/main/main.tscn")
	if err != OK:
		OS.alert("Failed to launch.", "Starling Satellite")
		_state = LoadState.IDLE
		get_tree().quit()
	
	set_process(true)


func _process(_delta: float) -> void:
	match _state:
		LoadState.RESOURCE:
			var status := ResourceLoader.load_threaded_get_status("res://ui/scenes/main/main.tscn", _progress)
			match status:
				ResourceLoader.THREAD_LOAD_IN_PROGRESS:
					progress_bar.value = _progress[0] * 100.0
				ResourceLoader.THREAD_LOAD_LOADED:
					progress_bar.value = _progress[0] * 100.0
					var packed: PackedScene = ResourceLoader.load_threaded_get("res://ui/scenes/main/main.tscn")
					_finalize_launch(packed)
				ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
					set_process(false)
					OS.alert("Failed to launch.", "Starling Satellite")
					get_tree().quit()
					return
		LoadState.INSTANTIATING:
			if WorkerThreadPool.is_task_completed(_task_id):
				WorkerThreadPool.wait_for_task_completion(_task_id)
				_task_id = -1
				_complete_launch()


func _finalize_launch(packed: PackedScene) -> void:
	_state = LoadState.INSTANTIATING
	_task_id = WorkerThreadPool.add_task(func() -> void:
		_main_instance = packed.instantiate()
	)


func _complete_launch() -> void:
	_state = LoadState.IDLE
	set_process(false)
	
	get_tree().root.add_child(_main_instance)
	launchpad_root.queue_free()
	get_tree().current_scene = _main_instance
