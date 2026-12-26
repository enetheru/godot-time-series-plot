# plugin.gd
@tool
extends EditorPlugin

## Registers the TimeSeriesPlot inspector. The node itself is a [code]class_name[/code].

const INSPECTOR_PLUGIN:GDScript = preload( "inspector.gd" )

var _inspector_plugin:EditorInspectorPlugin


func _enter_tree() -> void:
	_inspector_plugin = INSPECTOR_PLUGIN.new()
	add_inspector_plugin( _inspector_plugin )


func _exit_tree() -> void:
	remove_inspector_plugin( _inspector_plugin )
