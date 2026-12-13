module packets

import protocol.serializer
import protocol.enums
import protocol.types

pub struct LegacySetItemSlotsEntry {
pub mut:
	container_enum i8
	slot_vector    []i8
}

pub fn (e LegacySetItemSlotsEntry) encode(mut w serializer.Writer) {
	w.i8(e.container_enum)
	w.write_varuint32(u32(e.slot_vector.len))
	for s in e.slot_vector {
		w.i8(s)
	}
}

pub fn LegacySetItemSlotsEntry.decode(mut r serializer.Reader) !LegacySetItemSlotsEntry {
	container_enum := r.i8()!
	count := r.read_count()!
	mut slots := []i8{cap: serializer.prealloc(count)}
	for _ in 0 .. count {
		slots << r.i8()!
	}
	return LegacySetItemSlotsEntry{
		container_enum: container_enum
		slot_vector:    slots
	}
}

pub struct InventoryTransactionPacket {
pub mut:
	raw_id                i32
	legacy_set_item_slots ?[]LegacySetItemSlotsEntry
	transaction           types.InventoryTransaction
	data                  types.InventoryTransactionData = types.NormalTransactionData{}
}

pub fn (p &InventoryTransactionPacket) pid() u16 {
	return 30
}

pub fn (p &InventoryTransactionPacket) name() string {
	return 'InventoryTransactionPacket'
}

pub fn (p &InventoryTransactionPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &InventoryTransactionPacket) encode_payload(mut w serializer.Writer) {
	w.write_varint32(p.raw_id)
	if slots := p.legacy_set_item_slots {
		w.bool(true)
		w.write_varuint32(u32(slots.len))
		for e in slots {
			e.encode(mut w)
		}
	} else {
		w.bool(false)
	}
	data := p.data
	data.transaction_type().encode(mut w)
	p.transaction.encode(mut w)
	match data {
		types.NormalTransactionData, types.MismatchTransactionData {}
		types.UseItemTransactionData { data.encode(mut w) }
		types.UseItemOnEntityTransactionData { data.encode(mut w) }
		types.ReleaseItemTransactionData { data.encode(mut w) }
	}
}

pub fn (mut p InventoryTransactionPacket) decode_payload(mut r serializer.Reader) ! {
	p.raw_id = r.read_varint32()!
	if r.bool()! {
		count := r.read_count()!
		mut slots := []LegacySetItemSlotsEntry{cap: serializer.prealloc(count)}
		for _ in 0 .. count {
			slots << LegacySetItemSlotsEntry.decode(mut r)!
		}
		p.legacy_set_item_slots = slots
	} else {
		p.legacy_set_item_slots = none
	}
	kind := enums.ComplexInventoryTransactionType.decode(mut r)!
	p.transaction = types.InventoryTransaction.decode(mut r)!
	p.data = match kind {
		.normal_transaction { types.InventoryTransactionData(types.NormalTransactionData{}) }
		.inventory_mismatch { types.MismatchTransactionData{} }
		.item_use_transaction { types.UseItemTransactionData.decode(mut r)! }
		.item_use_on_entity_transaction { types.UseItemOnEntityTransactionData.decode(mut r)! }
		.item_release_transaction { types.ReleaseItemTransactionData.decode(mut r)! }
		else { return error('unknown inventory transaction type ${u32(kind)}') }
	}
}
