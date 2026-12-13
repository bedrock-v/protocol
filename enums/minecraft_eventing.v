module enums

import protocol.serializer

pub enum InteractionType as i32 {
	breeding   = 1
	taming     = 2
	curing     = 3
	crafted    = 4
	shearing   = 5
	milking    = 6
	trading    = 7
	feeding    = 8
	igniting   = 9
	coloring   = 10
	naming     = 11
	leashing   = 12
	unleashing = 13
	pet_sleep  = 14
	trusting   = 15
	commanding = 16
	equipping  = 17
	@none      = 0
}

pub fn (e InteractionType) encode(mut w serializer.Writer) {
	w.write_varint32(i32(e))
}

pub fn InteractionType.decode(mut r serializer.Reader) !InteractionType {
	return unsafe { InteractionType(r.read_varint32()!) }
}
