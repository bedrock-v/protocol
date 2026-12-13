module packets

import protocol.serializer
import protocol.types

pub struct ClientBoundStonecutterSetRecipePacket {
pub mut:
	player_id    types.ActorUniqueID
	container_id u8
	recipe_index i32
}

pub fn (p &ClientBoundStonecutterSetRecipePacket) pid() u16 {
	return 355
}

pub fn (p &ClientBoundStonecutterSetRecipePacket) name() string {
	return 'ClientBoundStonecutterSetRecipePacket'
}

pub fn (p &ClientBoundStonecutterSetRecipePacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ClientBoundStonecutterSetRecipePacket) encode_payload(mut w serializer.Writer) {
	p.player_id.encode(mut w)
	w.u8(p.container_id)
	w.write_varint32(p.recipe_index)
}

pub fn (mut p ClientBoundStonecutterSetRecipePacket) decode_payload(mut r serializer.Reader) ! {
	p.player_id = types.ActorUniqueID.decode(mut r)!
	p.container_id = r.u8()!
	p.recipe_index = r.read_varint32()!
}
