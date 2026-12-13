module types

import protocol.serializer

pub struct NetworkItemStackDescriptor {
pub mut:
	id               i16
	stack_size       u16
	aux_value        u32
	net_id           ?i32
	block_runtime_id u32
	user_data_buffer []u8
	blocking         bool
}

pub fn (t NetworkItemStackDescriptor) encode(mut w serializer.Writer) {
	w.le_i16(t.id)
	w.le_u16(t.stack_size)
	w.write_varuint32(t.aux_value)
	if v := t.net_id {
		w.bool(true)
		w.write_varint32(v)
	} else {
		w.bool(false)
	}
	w.write_varuint32(t.block_runtime_id)
	// An empty item (id 0) carries an empty user data buffer.
	if t.id == 0 {
		w.write_varuint32(0)
	} else {
		w.write_item_extra_data_opts(t.user_data_buffer, t.blocking)
	}
}

pub fn NetworkItemStackDescriptor.decode(mut r serializer.Reader) !NetworkItemStackDescriptor {
	mut t := NetworkItemStackDescriptor{}
	t.id = r.le_i16()!
	t.stack_size = r.le_u16()!
	t.aux_value = r.read_varuint32()!
	if r.bool()! {
		t.net_id = r.read_varint32()!
	}
	t.block_runtime_id = r.read_varuint32()!
	t.user_data_buffer = r.read_item_extra_data()!
	return t
}
