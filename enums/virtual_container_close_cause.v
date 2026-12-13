module enums

import protocol.serializer

pub enum VirtualContainerCloseCause as u8 {
	unknown            = 0
	user_closed        = 1
	server_requested   = 2
	user_busy          = 3
	client_not_ready   = 4
	invalid_contents   = 5
	ui_creation_failed = 6
	ui_cancelled       = 7
}

pub fn (e VirtualContainerCloseCause) encode(mut w serializer.Writer) {
	w.u8(u8(e))
}

pub fn VirtualContainerCloseCause.decode(mut r serializer.Reader) !VirtualContainerCloseCause {
	return unsafe { VirtualContainerCloseCause(r.u8()!) }
}
