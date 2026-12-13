module packets

import protocol.serializer
import protocol.enums

pub struct ServerBoundCursorItemDragPacket {
pub mut:
	state enums.CursorItemDragState
}

pub fn (p &ServerBoundCursorItemDragPacket) pid() u16 {
	return 358
}

pub fn (p &ServerBoundCursorItemDragPacket) name() string {
	return 'ServerBoundCursorItemDragPacket'
}

pub fn (p &ServerBoundCursorItemDragPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ServerBoundCursorItemDragPacket) encode_payload(mut w serializer.Writer) {
	p.state.encode(mut w)
}

pub fn (mut p ServerBoundCursorItemDragPacket) decode_payload(mut r serializer.Reader) ! {
	p.state = enums.CursorItemDragState.decode(mut r)!
}
