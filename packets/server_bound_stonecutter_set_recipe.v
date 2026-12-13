module packets

import protocol.serializer

pub struct ServerBoundStonecutterSetRecipePacket {
pub mut:
	container_id u8
	recipe_index i32
}

pub fn (p &ServerBoundStonecutterSetRecipePacket) pid() u16 {
	return 354
}

pub fn (p &ServerBoundStonecutterSetRecipePacket) name() string {
	return 'ServerBoundStonecutterSetRecipePacket'
}

pub fn (p &ServerBoundStonecutterSetRecipePacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ServerBoundStonecutterSetRecipePacket) encode_payload(mut w serializer.Writer) {
	w.u8(p.container_id)
	w.write_varint32(p.recipe_index)
}

pub fn (mut p ServerBoundStonecutterSetRecipePacket) decode_payload(mut r serializer.Reader) ! {
	p.container_id = r.u8()!
	p.recipe_index = r.read_varint32()!
}
