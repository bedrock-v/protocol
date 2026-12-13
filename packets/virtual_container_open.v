module packets

import protocol.serializer
import protocol.types

pub struct VirtualContainerOpenPacket {
pub mut:
	container_id u8
	session_id   u64
	title        string
	slots        []types.NetworkItemStackDescriptor
}

pub fn (p &VirtualContainerOpenPacket) pid() u16 {
	return 366
}

pub fn (p &VirtualContainerOpenPacket) name() string {
	return 'VirtualContainerOpenPacket'
}

pub fn (p &VirtualContainerOpenPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &VirtualContainerOpenPacket) encode_payload(mut w serializer.Writer) {
	w.u8(p.container_id)
	w.write_varuint64(p.session_id)
	w.write_string(p.title)
	w.write_varuint32(u32(p.slots.len))
	for e in p.slots {
		e.encode(mut w)
	}
}

pub fn (mut p VirtualContainerOpenPacket) decode_payload(mut r serializer.Reader) ! {
	p.container_id = r.u8()!
	p.session_id = r.read_varuint64()!
	p.title = r.read_string()!
	count := r.read_count()!
	p.slots = []types.NetworkItemStackDescriptor{cap: serializer.prealloc(count)}
	for _ in 0 .. count {
		p.slots << types.NetworkItemStackDescriptor.decode(mut r)!
	}
}
