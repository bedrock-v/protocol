module types

import protocol.serializer
import protocol.enums

pub struct ItemEnchant {
pub mut:
	enchant_type  enums.EnchantType
	enchant_level i8
}

pub fn (t ItemEnchant) encode(mut w serializer.Writer) {
	t.enchant_type.encode(mut w)
	w.i8(t.enchant_level)
}

pub fn ItemEnchant.decode(mut r serializer.Reader) !ItemEnchant {
	return ItemEnchant{
		enchant_type:  enums.EnchantType.decode(mut r)!
		enchant_level: r.i8()!
	}
}

pub struct ItemEnchants {
pub mut:
	slot i32
	// One list per activation kind; the wire always holds three.
	enchants_for_given_activation [3][]ItemEnchant
}

pub fn (t ItemEnchants) encode(mut w serializer.Writer) {
	w.le_i32(t.slot)
	for list in t.enchants_for_given_activation {
		w.write_varuint32(u32(list.len))
		for e in list {
			e.encode(mut w)
		}
	}
}

pub fn ItemEnchants.decode(mut r serializer.Reader) !ItemEnchants {
	mut t := ItemEnchants{
		slot: r.le_i32()!
	}
	for i in 0 .. 3 {
		count := r.read_count()!
		mut items := []ItemEnchant{cap: serializer.prealloc(count)}
		for _ in 0 .. count {
			items << ItemEnchant.decode(mut r)!
		}
		t.enchants_for_given_activation[i] = items
	}
	return t
}
