module packets

import protocol.serializer
import protocol.types

pub struct DebugMarkerData {
pub mut:
	text                 string
	position             [3]f32
	color                types.Color
	millisecond_duration u64
}

pub fn (t DebugMarkerData) encode(mut w serializer.Writer) {
	w.write_string(t.text)
	w.le_f32(t.position[0])
	w.le_f32(t.position[1])
	w.le_f32(t.position[2])
	t.color.encode(mut w)
	w.le_u64(t.millisecond_duration)
}

pub fn DebugMarkerData.decode(mut r serializer.Reader) !DebugMarkerData {
	return DebugMarkerData{
		text:                 r.read_string()!
		position:             [r.le_f32()!, r.le_f32()!, r.le_f32()!]!
		color:                types.Color.decode(mut r)!
		millisecond_duration: r.le_u64()!
	}
}

// debug_marker_type is written as text and carried as given.
pub struct ClientBoundDebugRendererPacket {
pub mut:
	debug_marker_type string
	marker            ?DebugMarkerData
}

pub fn (p &ClientBoundDebugRendererPacket) pid() u16 {
	return 164
}

pub fn (p &ClientBoundDebugRendererPacket) name() string {
	return 'ClientBoundDebugRendererPacket'
}

pub fn (p &ClientBoundDebugRendererPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ClientBoundDebugRendererPacket) encode_payload(mut w serializer.Writer) {
	w.write_string(p.debug_marker_type)
	if v := p.marker {
		w.bool(true)
		v.encode(mut w)
	} else {
		w.bool(false)
	}
}

pub fn (mut p ClientBoundDebugRendererPacket) decode_payload(mut r serializer.Reader) ! {
	p.debug_marker_type = r.read_string()!
	if r.bool()! {
		p.marker = DebugMarkerData.decode(mut r)!
	}
}
