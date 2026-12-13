module types

import protocol.serializer
import protocol.enums

pub struct ContainerSlotEntry {
pub mut:
	container_enum i8
	slots          []i8
}

pub fn (t ContainerSlotEntry) encode(mut w serializer.Writer) {
	w.i8(t.container_enum)
	w.write_varuint32(u32(t.slots.len))
	for s in t.slots {
		w.i8(s)
	}
}

pub fn ContainerSlotEntry.decode(mut r serializer.Reader) !ContainerSlotEntry {
	container_enum := r.i8()!
	count := r.read_count()!
	mut slots := []i8{cap: serializer.prealloc(count)}
	for _ in 0 .. count {
		slots << r.i8()!
	}
	return ContainerSlotEntry{
		container_enum: container_enum
		slots:          slots
	}
}

pub enum PredictedResult as u8 {
	failure = 0
	success = 1
}

pub fn (e PredictedResult) encode(mut w serializer.Writer) {
	w.u8(u8(e))
}

pub fn PredictedResult.decode(mut r serializer.Reader) !PredictedResult {
	return unsafe { PredictedResult(r.u8()!) }
}

pub enum TriggerType as u8 {
	unknown         = 0
	player_input    = 1
	simulation_tick = 2
}

pub fn (e TriggerType) encode(mut w serializer.Writer) {
	w.u8(u8(e))
}

pub fn TriggerType.decode(mut r serializer.Reader) !TriggerType {
	return unsafe { TriggerType(r.u8()!) }
}

pub enum HandSlot as u8 {
	main_hand = 0
	off_hand  = 1
}

pub fn (e HandSlot) encode(mut w serializer.Writer) {
	w.u8(u8(e))
}

pub fn HandSlot.decode(mut r serializer.Reader) !HandSlot {
	return unsafe { HandSlot(r.u8()!) }
}

pub struct PackedItemUseLegacyInventoryTransaction {
pub mut:
	id               i32
	container_slots  ?[]ContainerSlotEntry
	action           InventoryTransaction
	action_type      enums.ItemUseInventoryTransactionType
	trigger_type     TriggerType
	position         NetworkBlockPosition
	face             u8
	slot             i32
	hand_slot        HandSlot
	item             NetworkItemStackDescriptor
	from_position    [3]f32
	click_position   [3]f32
	target_block_id  u32
	predicted_result PredictedResult
	cooldown_state   i8
}

pub fn (t PackedItemUseLegacyInventoryTransaction) encode(mut w serializer.Writer) {
	w.write_varint32(t.id)
	if slots := t.container_slots {
		w.bool(true)
		w.write_varuint32(u32(slots.len))
		for e in slots {
			e.encode(mut w)
		}
	} else {
		w.bool(false)
	}
	t.action.encode(mut w)
	t.action_type.encode(mut w)
	t.trigger_type.encode(mut w)
	t.position.encode(mut w)
	w.u8(t.face)
	w.write_varint32(t.slot)
	t.hand_slot.encode(mut w)
	t.item.encode(mut w)
	w.le_f32(t.from_position[0])
	w.le_f32(t.from_position[1])
	w.le_f32(t.from_position[2])
	w.le_f32(t.click_position[0])
	w.le_f32(t.click_position[1])
	w.le_f32(t.click_position[2])
	w.write_varuint32(t.target_block_id)
	t.predicted_result.encode(mut w)
	w.i8(t.cooldown_state)
}

pub fn PackedItemUseLegacyInventoryTransaction.decode(mut r serializer.Reader) !PackedItemUseLegacyInventoryTransaction {
	mut t := PackedItemUseLegacyInventoryTransaction{}
	t.id = r.read_varint32()!
	if r.bool()! {
		count := r.read_count()!
		mut slots := []ContainerSlotEntry{cap: serializer.prealloc(count)}
		for _ in 0 .. count {
			slots << ContainerSlotEntry.decode(mut r)!
		}
		t.container_slots = slots
	}
	t.action = InventoryTransaction.decode(mut r)!
	t.action_type = enums.ItemUseInventoryTransactionType.decode(mut r)!
	t.trigger_type = TriggerType.decode(mut r)!
	t.position = NetworkBlockPosition.decode(mut r)!
	t.face = r.u8()!
	t.slot = r.read_varint32()!
	t.hand_slot = HandSlot.decode(mut r)!
	t.item = NetworkItemStackDescriptor.decode(mut r)!
	t.from_position = [r.le_f32()!, r.le_f32()!, r.le_f32()!]!
	t.click_position = [r.le_f32()!, r.le_f32()!, r.le_f32()!]!
	t.target_block_id = r.read_varuint32()!
	t.predicted_result = PredictedResult.decode(mut r)!
	t.cooldown_state = r.i8()!
	return t
}
