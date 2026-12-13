module packets

import protocol.serializer

pub struct ServerBoundDataStorePacket {
pub mut:
	update DataStoreUpdate
}

pub fn (p &ServerBoundDataStorePacket) pid() u16 {
	return 332
}

pub fn (p &ServerBoundDataStorePacket) name() string {
	return 'ServerBoundDataStorePacket'
}

pub fn (p &ServerBoundDataStorePacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ServerBoundDataStorePacket) encode_payload(mut w serializer.Writer) {
	p.update.encode(mut w)
}

pub fn (mut p ServerBoundDataStorePacket) decode_payload(mut r serializer.Reader) ! {
	p.update = DataStoreUpdate.decode(mut r)!
}
