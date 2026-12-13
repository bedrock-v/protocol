module packets

import protocol.serializer

pub struct EditorNetworkPacket {
pub mut:
	route_to_manager bool
	raw_variant_name string
	raw_variant_data string
}

pub fn (p &EditorNetworkPacket) pid() u16 {
	return 190
}

pub fn (p &EditorNetworkPacket) name() string {
	return 'EditorNetworkPacket'
}

pub fn (p &EditorNetworkPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &EditorNetworkPacket) encode_payload(mut w serializer.Writer) {
	w.bool(p.route_to_manager)
	w.write_string(p.raw_variant_name)
	w.write_string(p.raw_variant_data)
}

pub fn (mut p EditorNetworkPacket) decode_payload(mut r serializer.Reader) ! {
	p.route_to_manager = r.bool()!
	p.raw_variant_name = r.read_string()!
	p.raw_variant_data = r.read_string()!
}
