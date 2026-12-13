module packets

import protocol.serializer
import protocol.types

pub struct StructureBlockUpdatePacket {
pub mut:
	block_position      types.NetworkBlockPosition
	structure_data      types.StructureEditorData
	trigger             bool
	is_waterlogged      bool
	keep_structure_void bool
}

pub fn (p &StructureBlockUpdatePacket) pid() u16 {
	return 90
}

pub fn (p &StructureBlockUpdatePacket) name() string {
	return 'StructureBlockUpdatePacket'
}

pub fn (p &StructureBlockUpdatePacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &StructureBlockUpdatePacket) encode_payload(mut w serializer.Writer) {
	p.block_position.encode(mut w)
	p.structure_data.encode(mut w)
	w.bool(p.trigger)
	w.bool(p.is_waterlogged)
	w.bool(p.keep_structure_void)
}

pub fn (mut p StructureBlockUpdatePacket) decode_payload(mut r serializer.Reader) ! {
	p.block_position = types.NetworkBlockPosition.decode(mut r)!
	p.structure_data = types.StructureEditorData.decode(mut r)!
	p.trigger = r.bool()!
	p.is_waterlogged = r.bool()!
	p.keep_structure_void = r.bool()!
}
