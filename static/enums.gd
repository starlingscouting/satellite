extends Node

enum AllianceColor {
	RED,
	BLUE,
	## Not an actual alliance color. Used in UI elements for not showing an alliance color.
	NEUTRAL,
}

enum CacheMode {
	## Do not use the cache.
	DISABLED,
	## Include teams inside and outside of the team cache.
	INCLUSIVE,
	## Only allow teams from inside the cache to be fetched.
	EXCLUSIVE,
}
