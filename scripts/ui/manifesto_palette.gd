extends RefCounted
## Printed decision and its retained imprint share the same pigments.
## The only colour source for migrated UI; consumers never write hex inline.

const INK := Color("271f1a")
const PORTICO := Color("292722")
const WOOD := Color("594738")
const IVORY := Color("e7d7b5")
const WAX := Color("923c32")
const BRASS := Color("b29461")
const MUTED := Color("a89c88")
## Disabled print: the surface sinks 16% toward ink, never a new hue.
const DISABLED_MIX: float = 0.16

static func pigment_on(material: StringName) -> Color:
	return INK if material == &"paper" else IVORY

static func surface_of(material: StringName) -> Color:
	return IVORY if material == &"paper" else WAX if material == &"wax" else INK
