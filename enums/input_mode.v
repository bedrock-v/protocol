module enums

import protocol.serializer

pub enum InputMode as u32 {
	undefined          = 0
	mouse              = 1
	touch              = 2
	game_pad           = 3
	motion_controller  = 4
	game_pad_and_mouse = 5
	count              = 6
}

pub fn (e InputMode) encode(mut w serializer.Writer) {
	w.write_varuint32(u32(e))
}

pub fn InputMode.decode(mut r serializer.Reader) !InputMode {
	return unsafe { InputMode(r.read_varuint32()!) }
}
