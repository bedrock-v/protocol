module enums

import protocol.serializer

pub enum VirtualContainerCloseKind as u8 {
	request   = 0
	closed    = 1
	confirmed = 2
}

pub fn (e VirtualContainerCloseKind) encode(mut w serializer.Writer) {
	w.u8(u8(e))
}

pub fn VirtualContainerCloseKind.decode(mut r serializer.Reader) !VirtualContainerCloseKind {
	return unsafe { VirtualContainerCloseKind(r.u8()!) }
}
