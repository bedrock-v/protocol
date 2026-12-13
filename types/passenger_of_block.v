module types

import protocol.serializer
import protocol.enums

pub struct PassengerOfBlockArguments {
pub mut:
	block_position NetworkBlockPosition
	offset         [3]f32
	rotation       f32
	rotation_limit f32
	emote_type     enums.PassengerEmoteType
	block_type     u64
	pack_uuid      Uuid
}

pub fn (t PassengerOfBlockArguments) encode(mut w serializer.Writer) {
	t.block_position.encode(mut w)
	w.le_f32(t.offset[0])
	w.le_f32(t.offset[1])
	w.le_f32(t.offset[2])
	w.le_f32(t.rotation)
	w.le_f32(t.rotation_limit)
	t.emote_type.encode(mut w)
	w.le_u64(t.block_type)
	t.pack_uuid.encode(mut w)
}

pub fn PassengerOfBlockArguments.decode(mut r serializer.Reader) !PassengerOfBlockArguments {
	return PassengerOfBlockArguments{
		block_position: NetworkBlockPosition.decode(mut r)!
		offset:         [r.le_f32()!, r.le_f32()!, r.le_f32()!]!
		rotation:       r.le_f32()!
		rotation_limit: r.le_f32()!
		emote_type:     enums.PassengerEmoteType.decode(mut r)!
		block_type:     r.le_u64()!
		pack_uuid:      Uuid.decode(mut r)!
	}
}
