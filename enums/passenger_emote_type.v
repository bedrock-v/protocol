module enums

import protocol.serializer

pub enum PassengerEmoteType as u8 {
	standing = 0
	riding   = 1
	laying   = 2
}

pub fn (e PassengerEmoteType) encode(mut w serializer.Writer) {
	w.u8(u8(e))
}

pub fn PassengerEmoteType.decode(mut r serializer.Reader) !PassengerEmoteType {
	return unsafe { PassengerEmoteType(r.u8()!) }
}
