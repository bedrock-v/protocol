module enums

import protocol.serializer

pub enum CursorItemDragState as u8 {
	start = 0
	stop  = 1
}

pub fn (e CursorItemDragState) encode(mut w serializer.Writer) {
	w.u8(u8(e))
}

pub fn CursorItemDragState.decode(mut r serializer.Reader) !CursorItemDragState {
	return unsafe { CursorItemDragState(r.u8()!) }
}
