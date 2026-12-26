# TimeSeriesPlot

A Godot 4 `Control` that draws named series over time, including in the editor.

I wanted a live graph I could actually see while laying out a scene. Other chart addons I tried only painted at runtime. This one is a node: drop it in, push dictionaries, watch the lines.

Plugin folder: `addons/enetheru.time-series-plot/`
Version is in `plugin.cfg` (currently 1.0.0). Developed against Godot **4.7**, and kept working on **4.8**.

---

## Install

1. Put this addon in your project, typically at `res://addons/enetheru.time-series-plot/`. A git submodule is fine.
2. Enable **TimeSeriesPlot(Control)** under **Project → Project Settings → Plugins**.

`class_name TimeSeriesPlot` registers the node. The plugin adds the inspector fake-data controls. You can also attach `tsp.gd` yourself.

---

## Quick start

Add a **TimeSeriesPlot** node, then push samples. Each sample is a dictionary of series names to **ints or floats**. If you omit `t`, the node stamps `Time.get_ticks_usec()`.

```gdscript
@onready var plot: TimeSeriesPlot = $TimeSeriesPlot

func _process(_delta: float) -> void:
	plot.push({
		"fps": Engine.get_frames_per_second(),
		"used_mb": OS.get_static_memory_usage() / 1048576.0,
	})
```

New keys show up on the legend automatically, each with the next colour from the built-in palette. You can override colours by editing the **Legend** dictionary on the node.

To stamp your own time (microseconds):

```gdscript
plot.push({"t": Time.get_ticks_usec(), "temp": 21.5})
```

Non-numeric values are ignored when drawing. `t` is the only reserved key.

---

## What you are looking at

**Domain (X)**
  Time, in microseconds. With animation on, this is a sliding window of the last *N* seconds. Turn **Domain From Data** on if you would rather fit the axis to the samples you have.

**Range (Y)**
  The value axis. **Range From Data** (default) fits the axis to the numeric samples currently in the buffer. **Range Include Zero** keeps 0 in view. You can also set start/end by hand.

**Data Size**
  How many samples to keep (2–2048, default 128). The oldest sample is dropped when the buffer is full.

**Animation**
  At runtime, with **Animate Enabled**, the plot scrolls so you always see the last **Show N Seconds**. **Update Frequency** is how often that window steps.

**Style**
  A `TspTheme` resource: margins, colours, title, ticks, grid lines, borders. Assign one on the node, or leave it and a default theme is created. Ready-made files live in `res/`.

**default_dark** / **default_light**
  Editor-like panel. Title, legend, ticks, faint grid.

**steam**
  Overlay HUD: dark fill, green readout, no title, legend, or x-clock.

**pgfplot**
  Paper figure: white field, black ink, boxed spines, titles outside.

**high_contrast**
  Black field, white ink, thick box. Projection and low vision.

**phosphor**
  Green-on-black telemetry with a faint grid.

There is a starter scene at `scenes/line_chart.tscn` if you want something to poke at.

---

## Editor preview

Select the node and look at the inspector. **Preview with fake data** feeds a wandering walk into whatever series are already on the legend (or a single `data` series if the legend is empty). Min, max, and deviation control how wild that walk is.

That is how you see the graph while you tune margins and colours, without running the game.

Preview uses the same `push` path as runtime samples, so **Range From Data** fits the fake walk on first creation.

---

## Talking to the node

```gdscript
plot.push({"cpu": 0.42})     # append one sample
plot.pop_front()             # drop the oldest
plot.clear()                 # drop everything
plot.set_domain(start_us, end_us)
plot.set_range(low, high)
```

`set_domain` / `set_range` also mark the plot dirty so it redraws. Changing the exported domain/range properties does the same.

---

## Files that matter

**tsp.gd**
  The `TimeSeriesPlot` node. Samples, axes, legend, animation.

**tsp_theme.gd**
  `TspTheme` resource. Visuals and layout.

**res/**
  Ready-made `TspTheme` presets (`default_dark`, `default_light`, `steam`, `pgfplot`, `high_contrast`, `phosphor`).

**tsp_plot.gd**
  Inner polyline surface. Created for you; you do not add this yourself.

**inspector.gd** / **scenes/inspector.tscn**
  The fake-data controls in the inspector.

---

## Not there yet

Line chart only. No fill-under, no bars, no interactive handles on the graph itself. Axis fonts are still the theme fallback. The buffer is a fixed size, not “delete whatever scrolled off the window.”

If you just need “show me these numbers over the last few seconds,” you are in the right place.
