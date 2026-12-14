class_name LoopData
extends CardData

enum Role {
	PERCUSSION,
	BASS,
	RHYTHM,
	LEAD
}

enum Instrument {
	DRUMS,
	ELECTRIC_BASS,
	SYNTH_BASS,
	ELECTRIC_GUITAR,
	ACOUSTIC_GUITAR,
	SYNTH,
	PIANO,
	SAXOPHONE
}

@export var role: Role
@export var instrument: Instrument
@export var art: Texture2D
@export var value: int

static func role_text(value: Role) -> String:
	return str(Role.find_key(value)).capitalize()
	
static func instrument_text(value: Instrument) -> String:
	return str(Instrument.find_key(value)).capitalize()
