extends Node

var network_access_enabled: bool = false
var active_scouter: StarlingScouter:
	set(new_scouter):
		active_scouter = new_scouter
		satellite_name = "Satellite " + active_scouter.scouter_name

var satellite_name: String = "Satellite [ID] (launchpad)"
