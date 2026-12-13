module packets

import protocol.serializer
import protocol.enums

pub struct VirtualContainerClosePacket {
pub mut:
	session_id u64
	kind       enums.VirtualContainerCloseKind
	cause      enums.VirtualContainerCloseCause
}

pub fn (p &VirtualContainerClosePacket) pid() u16 {
	return 367
}

pub fn (p &VirtualContainerClosePacket) name() string {
	return 'VirtualContainerClosePacket'
}

pub fn (p &VirtualContainerClosePacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &VirtualContainerClosePacket) encode_payload(mut w serializer.Writer) {
	w.write_varuint64(p.session_id)
	p.kind.encode(mut w)
	p.cause.encode(mut w)
}

pub fn (mut p VirtualContainerClosePacket) decode_payload(mut r serializer.Reader) ! {
	p.session_id = r.read_varuint64()!
	p.kind = enums.VirtualContainerCloseKind.decode(mut r)!
	p.cause = enums.VirtualContainerCloseCause.decode(mut r)!
}
