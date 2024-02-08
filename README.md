# godot-tsp - TimeSeriesPlot extends Control

## Description
I just wanted a graph for tracking data over time, I tried [Easy Charts](https://github.com/fenix-hub/godot-engine.easy-charts) but it didnt appear to show a preview in the editor of what I would see.

## Installation
Copy the addons/godot-tsp folder to \<yourProject\>/addons folder, then enable it in the editor project configuration.

## Usage
This plugin adds a new TimeSeriesPlot node, add it to your scene, and push data to it using `$mynode.push({'mykey':data})`.
