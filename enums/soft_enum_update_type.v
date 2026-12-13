module enums

import protocol.serializer

pub enum SoftEnumUpdateType as u8 {
	add     = 0
	remove  = 1
	replace = 2
}

pub fn (e SoftEnumUpdateType) encode(mut w serializer.Writer) {
	w.u8(u8(e))
}

pub fn SoftEnumUpdateType.decode(mut r serializer.Reader) !SoftEnumUpdateType {
	return unsafe { SoftEnumUpdateType(r.u8()!) }
}
