@tool
extends EditorInspectorPlugin

## Inspector plugin that adds fake-data controls for [TimeSeriesPlot].

const InspectorScene:PackedScene = preload( "inspector/inspector.tscn" )


func _can_handle( object:Object ) -> bool:
	if object is TimeSeriesPlot:
		return true
	return false


func _parse_begin( object:Object ) -> void:
	var tsp:TimeSeriesPlot
	if object is TimeSeriesPlot:
		tsp = object
	if not is_instance_valid( tsp ):
		return

	var inspector = InspectorScene.instantiate()
	inspector.set_values( tsp )
	inspector.enable_fake_data.connect(
		func( enabled:bool ) -> void:
			if enabled:
				tsp._fake_continuous_start()
			else:
				tsp._fake_continuous_stop()
	)
	inspector.fake_min_changed.connect(
		func( value:float ) -> void:
			tsp.fake_data_range_start = value
			tsp._fake_continuous_update()
	)
	inspector.fake_max_changed.connect(
		func( value:float ) -> void:
			tsp.fake_data_range_end = value
			tsp._fake_continuous_update()
	)
	inspector.fake_deviation_changed.connect(
		func( value:float ) -> void:
			tsp.fake_cont_deviation = value
			tsp._fake_continuous_update()
	)
	add_custom_control( inspector )
