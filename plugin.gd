# plugin.gd
@tool
extends EditorPlugin

## Registers [TimeSeriesPlot] and its inspector plugin.

const INSPECTOR_PLUGIN:GDScript = preload( "inspector.gd" )
const TYPE_PLUGIN:GDScript = preload( "tsp.gd" )
const TYPE_ICON:Texture2D = preload( "icon.svg" )

var _inspector_plugin:EditorInspectorPlugin


func _enter_tree() -> void:
	_inspector_plugin = INSPECTOR_PLUGIN.new()
	add_inspector_plugin( _inspector_plugin )
	add_custom_type( "TimeSeriesPlot", "Control", TYPE_PLUGIN, TYPE_ICON )


func _exit_tree() -> void:
	remove_inspector_plugin( _inspector_plugin )
	remove_custom_type( "TimeSeriesPlot" )
