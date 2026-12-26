@tool
class_name TspPlot
extends Control

##[codeblock]
##│ _____        ___ _     _
##│|_   _|___ __| _ \ |___| |_
##│  | |(_-< '_ \  _/ / _ \  _|
##│  |_|/__/ .__/_| |_\___/\__|
##│        |_|
##╰──────────────────────────────
##[/codeblock]Scrolling interior of a [TimeSeriesPlot].
##
## Series, domain grid, and domain ticks share this node's transform so they
## slide together. The parent [TimeSeriesPlot] mask is a static window
## over this surface; title, range axis, and legend stay on the parent.
#[br][color=goldenrod]TODO[/color]:


# ██████  ██████   ██████  ██████  ███████ ██████  ████████ ██ ███████ ███████ #
# ██   ██ ██   ██ ██    ██ ██   ██ ██      ██   ██    ██    ██ ██      ██      #
# ██████  ██████  ██    ██ ██████  █████   ██████     ██    ██ █████   ███████ #
# ██      ██   ██ ██    ██ ██      ██      ██   ██    ██    ██ ██           ██ #
# ██      ██   ██  ██████  ██      ███████ ██   ██    ██    ██ ███████ ███████ #
func                        ________PROPERTIES_______              ()->void:pass

var recalc_flag:bool = false

var tsp:TimeSeriesPlot

var centre_offset:Vector2 = Vector2( 0, 0 )

var plots:Dictionary

var div_major_values:PackedInt64Array
var div_major_labels:PackedStringArray
var div_major_lines:PackedVector2Array

var div_minor_values:PackedInt64Array
var div_minor_labels:PackedStringArray
var div_minor_lines:PackedVector2Array

@onready var default_font:Font = ThemeDB.fallback_font


#             ███████ ██    ██ ███████ ███    ██ ████████ ███████              #
#             ██      ██    ██ ██      ████   ██    ██    ██                   #
#             █████   ██    ██ █████   ██ ██  ██    ██    ███████              #
#             ██       ██  ██  ██      ██  ██ ██    ██         ██              #
#             ███████   ████   ███████ ██   ████    ██    ███████              #
func                        __________EVENTS_________              ()->void:pass

func _on_resized() -> void:
	queue_recalc()


#      ██████  ██    ██ ███████ ██████  ██████  ██ ██████  ███████ ███████     #
#     ██    ██ ██    ██ ██      ██   ██ ██   ██ ██ ██   ██ ██      ██          #
#     ██    ██ ██    ██ █████   ██████  ██████  ██ ██   ██ █████   ███████     #
#     ██    ██  ██  ██  ██      ██   ██ ██   ██ ██ ██   ██ ██           ██     #
#      ██████    ████   ███████ ██   ██ ██   ██ ██ ██████  ███████ ███████     #
func                        ________OVERRIDES________              ()->void:pass

func _draw() -> void:
	if not is_instance_valid( tsp ):
		return
	var style:TspTheme = tsp.style
	if recalc_flag:
		recalc_flag = false
		recalc_all()

	if style.xaxis_lines_enabled and div_major_values.size() > 0:
		draw_multiline( div_major_lines, style.div_major_line_color, style.div_major_line_width )

	if style.xaxis_ticks_enabled:
		_draw_xaxis()

	for key:Variant in tsp.legend.keys():
		if plots.has( key ) and plots[key].size() > 1:
			draw_polyline( plots[key], tsp.legend[key] )


#         ███    ███ ███████ ████████ ██   ██  ██████  ██████  ███████         #
#         ████  ████ ██         ██    ██   ██ ██    ██ ██   ██ ██              #
#         ██ ████ ██ █████      ██    ███████ ██    ██ ██   ██ ███████         #
#         ██  ██  ██ ██         ██    ██   ██ ██    ██ ██   ██      ██         #
#         ██      ██ ███████    ██    ██   ██  ██████  ██████  ███████         #
func                        _________METHODS_________              ()->void:pass

## Mark the plot dirty and request a redraw.
func queue_recalc() -> void:
	recalc_flag = true
	queue_redraw()


func recalc_all() -> void:
	if not is_instance_valid( tsp ):
		return
	calc_multiplot( tsp._data )
	calc_major_div()
	centre_offset.y = 1.0 #zero line at bottom of rect
	centre_offset.y += tsp.range_start / tsp.range_width


func calc_multiplot( data:Array[Dictionary] ) -> void:
	for key:Variant in tsp.legend.keys():
		if not plots.has( key ):
			var points:PackedVector2Array = PackedVector2Array()
			points.resize( data.size() )
			plots[key] = points
		plots[key].resize( data.size() )

	for i:int in range( data.size() ):
		# error checking for dict without 't'
		var last_t:int = 0
		if data[i].has( &'t' ):
			last_t = data[i][&'t']
		else:
			data[i][&'t'] = last_t
		var sample_t:float = data[i][&'t']
		var domain_start_f:float = tsp.domain_start
		var xn:float = ( sample_t - domain_start_f ) / tsp.domain_width

		for key:Variant in tsp.legend.keys():
			if not data[i].has( key ):
				continue
			var sample:float = TimeSeriesPlot.sample_number( data[i][key] )
			if is_nan( sample ):
				continue

			var yn:float = sample / tsp.range_width

			plots[key][i].x = xn * size.x + centre_offset.x * size.x
			plots[key][i].y = -yn * size.y + centre_offset.y * size.y


func calc_major_div() -> void:
	#FIXME, these coordinate pairs only need to be calculated sometimes.
	# it strikes me that they might be so predictable that all the calculation is completely unnecessary
	div_major_labels.clear()
	div_major_values.clear()
	div_major_lines.clear()

	var style:TspTheme = tsp.style

	if style.xaxis_major_every < 1:
		return #nothing to do

	if tsp.domain_width <= 0:
		return
	var ndivisions:int = tsp.domain_width / style.xaxis_major_every
	if ndivisions > 100:
		return # skip doing dumb things.
	ndivisions += 5
	div_major_labels.resize( ndivisions )
	div_major_values.resize( ndivisions )
	div_major_lines.resize( ndivisions * 2 )

	# generate positions based on tsp domain
	var start:int = tsp.domain_start - ( tsp.domain_start % style.xaxis_major_every )
	start += style.xaxis_major_every

	for i:int in range( ndivisions ):
		var value:int = start + i * style.xaxis_major_every
		div_major_values[i] = value
		div_major_labels[i] = tsp.domain_to_string_relative( value )
		var value_f:float = value
		var domain_start_f:float = tsp.domain_start
		var norm:float = ( value_f - domain_start_f ) / tsp.domain_width
		var t:Vector2 = Vector2( norm * tsp.plot_width, 0 )
		var b:Vector2 = t + Vector2( 0, tsp.plot_height )
		div_major_lines[i * 2] = t
		div_major_lines[i * 2 + 1] = b


#       ██ ███    ██ ████████ ███████ ██████  ███    ██  █████  ██             #
#       ██ ████   ██    ██    ██      ██   ██ ████   ██ ██   ██ ██             #
#       ██ ██ ██  ██    ██    █████   ██████  ██ ██  ██ ███████ ██             #
#       ██ ██  ██ ██    ██    ██      ██   ██ ██  ██ ██ ██   ██ ██             #
#       ██ ██   ████    ██    ███████ ██   ██ ██   ████ ██   ██ ███████        #
func                        ________INTERNAL_________              ()->void:pass

func _draw_xaxis() -> void:
	var style:TspTheme = tsp.style

	if tsp._mb < style.div_major_tick_length + style.div_major_label_size:
		return
	var last_right:float = -INF
	for i:int in range( 0, div_major_values.size() ):
		var label_text:String = div_major_labels[i]
		var label_width:float = default_font.get_string_size(
			label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, style.div_major_label_size
		).x
		var tick_x:float = div_major_lines[i * 2 + 1].x
		var label_left:float = tick_x - label_width * 0.5
		var label_right:float = label_left + label_width
		if label_left < 1.0 or label_right > size.x - 1.0:
			continue
		if label_left < last_right + 6.0:
			continue
		_draw_tick(
			div_major_lines[i * 2 + 1],
			"BELOW",
			style.div_major_tick_length,
			style.div_major_tick_width,
			style.div_major_tick_color,
			label_text,
			style.div_major_label_color,
			style.div_major_label_size
		)
		last_right = label_right


func _draw_tick(
	tick_position:Vector2,
	alignment:String,
	tick_length:float,
	tick_width:float,
	tick_color:Color,
	label_text:String,
	label_color:Color,
	label_size:int,
	_label_font:String = ""
) -> void:
	var tick_end:Vector2
	var label_start:Vector2
	var font:Font = default_font
	if not is_instance_valid( font ):
		font = ThemeDB.fallback_font
	var label_width:float = font.get_string_size( label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, label_size ).x
	var label_half:float = label_width / 2.0
	match alignment:
		"ABOVE":
			tick_end = tick_position + Vector2( 0, -1 ) * tick_length
			label_start = tick_end + Vector2( -label_half, -3 )
		"BELOW":
			tick_end = tick_position + Vector2( 0, 1 ) * tick_length
			label_start = tick_end + Vector2( -label_half, label_size + 4 )
		"LEFTOF":
			tick_end = tick_position + Vector2( -1, 0 ) * tick_length
			label_start = tick_end + Vector2( -label_width - 4, label_size / 3.0 )
		"RIGHTOF":
			tick_end = tick_position + Vector2( 1, 0 ) * tick_length
			label_start = tick_end + Vector2( 3, label_size / 3.0 )
		_:
			return

	draw_line( tick_position, tick_end, tick_color, tick_width )

	draw_string(
		font,
		label_start,
		label_text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		label_size,
		label_color
	)
