extends Node

enum AllianceColor {
	RED,
	BLUE,
}

enum CacheMode {
	## Do not use the cache.
	DISABLED,
	## Include teams inside and outside of the team cache.
	INCLUSIVE,
	## Only allow teams from inside the cache to be fetched.
	EXCLUSIVE,
}
