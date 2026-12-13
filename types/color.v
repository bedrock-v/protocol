module types

import protocol.serializer

pub struct Color {
pub mut:
	r i8
	g i8
	b i8
	a i8
}

// A colour travels as one little-endian int32 holding A<<24 | R<<16 | G<<8 | B,
// so the bytes are blue, green, red, alpha.
pub fn (t Color) encode(mut w serializer.Writer) {
	w.le_u32(u32(u8(t.a)) << 24 | u32(u8(t.r)) << 16 | u32(u8(t.g)) << 8 | u32(u8(t.b)))
}

pub fn Color.decode(mut r serializer.Reader) !Color {
	v := r.le_u32()!
	return Color{
		a: i8(u8(v >> 24))
		r: i8(u8(v >> 16))
		g: i8(u8(v >> 8))
		b: i8(u8(v))
	}
}
