extends Node

enum VersionNumber {
	MAJOR,
	MINOR,
	PATCH,
	TAG,
}

const STARLING_SATELLITE_VERSION: Dictionary[VersionNumber, String] = {
	VersionNumber.MAJOR: "0",
	VersionNumber.MINOR: "0",
	VersionNumber.PATCH: "0",
	VersionNumber.TAG: "alpha",
}
