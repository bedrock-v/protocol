module enums

import protocol.serializer

pub enum EditorPackType as u8 {
	@none      = 0
	core       = 1
	annotation = 2
}

pub fn (e EditorPackType) encode(mut w serializer.Writer) {
	w.u8(u8(e))
}

pub fn EditorPackType.decode(mut r serializer.Reader) !EditorPackType {
	return unsafe { EditorPackType(r.u8()!) }
}
