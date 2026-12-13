module packets

import protocol.serializer

// DataStoreValue is a data-driven UI variable's value: a double, a bool or a
// string, written after its index in that order.
pub type DataStoreValue = bool | f64 | string

pub fn (v DataStoreValue) encode(mut w serializer.Writer) {
	match v {
		f64 {
			w.write_varuint32(0)
			w.le_f64(v)
		}
		bool {
			w.write_varuint32(1)
			w.bool(v)
		}
		string {
			w.write_varuint32(2)
			w.write_string(v)
		}
	}
}

pub fn DataStoreValue.decode(mut r serializer.Reader) !DataStoreValue {
	kind := r.read_varuint32()!
	return match kind {
		0 { DataStoreValue(r.le_f64()!) }
		1 { DataStoreValue(r.bool()!) }
		2 { DataStoreValue(r.read_string()!) }
		else { error('unknown data store value type ${kind}') }
	}
}

pub struct DataStoreUpdate {
pub mut:
	variable_name string
	value         DataStoreValue = f64(0)
	update_count  u32
}

pub fn (t DataStoreUpdate) encode(mut w serializer.Writer) {
	w.write_string(t.variable_name)
	t.value.encode(mut w)
	w.le_u32(t.update_count)
}

pub fn DataStoreUpdate.decode(mut r serializer.Reader) !DataStoreUpdate {
	return DataStoreUpdate{
		variable_name: r.read_string()!
		value:         DataStoreValue.decode(mut r)!
		update_count:  r.le_u32()!
	}
}

// DataStoreChange carries its count before the value, the other way round
// from DataStoreUpdate.
pub struct DataStoreChange {
pub mut:
	variable_name string
	update_count  u32
	new_value     DataStoreValue = f64(0)
}

pub fn (t DataStoreChange) encode(mut w serializer.Writer) {
	w.write_string(t.variable_name)
	w.le_u32(t.update_count)
	t.new_value.encode(mut w)
}

pub fn DataStoreChange.decode(mut r serializer.Reader) !DataStoreChange {
	return DataStoreChange{
		variable_name: r.read_string()!
		update_count:  r.le_u32()!
		new_value:     DataStoreValue.decode(mut r)!
	}
}

pub struct DataStoreRemoval {
pub mut:
	variable_name string
}

pub type DataStoreEntry = DataStoreChange | DataStoreRemoval | DataStoreUpdate

pub fn (e DataStoreEntry) encode(mut w serializer.Writer) {
	match e {
		DataStoreUpdate {
			w.write_varuint32(0)
			e.encode(mut w)
		}
		DataStoreChange {
			w.write_varuint32(1)
			e.encode(mut w)
		}
		DataStoreRemoval {
			w.write_varuint32(2)
			w.write_string(e.variable_name)
		}
	}
}

pub fn DataStoreEntry.decode(mut r serializer.Reader) !DataStoreEntry {
	kind := r.read_varuint32()!
	return match kind {
		0 { DataStoreEntry(DataStoreUpdate.decode(mut r)!) }
		1 { DataStoreEntry(DataStoreChange.decode(mut r)!) }
		2 { DataStoreEntry(DataStoreRemoval{
				variable_name: r.read_string()!
			}) }
		else { error('unknown data store entry type ${kind}') }
	}
}

pub struct ClientBoundDataStorePacket {
pub mut:
	entries []DataStoreEntry
}

pub fn (p &ClientBoundDataStorePacket) pid() u16 {
	return 330
}

pub fn (p &ClientBoundDataStorePacket) name() string {
	return 'ClientBoundDataStorePacket'
}

pub fn (p &ClientBoundDataStorePacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ClientBoundDataStorePacket) encode_payload(mut w serializer.Writer) {
	w.write_varuint32(u32(p.entries.len))
	for e in p.entries {
		e.encode(mut w)
	}
}

pub fn (mut p ClientBoundDataStorePacket) decode_payload(mut r serializer.Reader) ! {
	count := r.read_count()!
	p.entries = []DataStoreEntry{cap: serializer.prealloc(count)}
	for _ in 0 .. count {
		p.entries << DataStoreEntry.decode(mut r)!
	}
}
