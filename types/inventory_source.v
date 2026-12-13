module types

import protocol.serializer
import protocol.enums

pub enum InventorySourceType as u32 {
	container_inventory          = 0
	global_inventory             = 1
	world_interaction            = 2
	creative_inventory           = 3
	non_implemented_feature_todo = 99999
}

// InventorySource is where an inventory action takes its item from. The
// container and the flags are written as optionals whatever the source type.
pub struct InventorySource {
pub mut:
	source_type  InventorySourceType
	container_id ?enums.ContainerID
	flags        ?u32
}

pub fn (t InventorySource) encode(mut w serializer.Writer) {
	w.write_varuint32(u32(t.source_type))
	if v := t.container_id {
		w.bool(true)
		v.encode(mut w)
	} else {
		w.bool(false)
	}
	if v := t.flags {
		w.bool(true)
		w.write_varuint32(v)
	} else {
		w.bool(false)
	}
}

pub fn InventorySource.decode(mut r serializer.Reader) !InventorySource {
	mut t := InventorySource{
		source_type: unsafe { InventorySourceType(r.read_varuint32()!) }
	}
	if r.bool()! {
		t.container_id = enums.ContainerID.decode(mut r)!
	}
	if r.bool()! {
		t.flags = r.read_varuint32()!
	}
	return t
}
