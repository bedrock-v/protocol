module packets

import protocol.serializer

pub struct PlayerVideoCaptureStop {}

pub struct PlayerVideoCaptureStart {
pub mut:
	frame_rate  i32
	file_prefix string
}

pub type PlayerVideoCapturePacketAction = PlayerVideoCaptureStart | PlayerVideoCaptureStop

pub fn (t PlayerVideoCapturePacketAction) encode(mut w serializer.Writer) {
	match t {
		PlayerVideoCaptureStart {
			w.write_varuint32(0)
			w.le_i32(t.frame_rate)
			w.write_string(t.file_prefix)
		}
		PlayerVideoCaptureStop {
			w.write_varuint32(1)
		}
	}
}

pub fn PlayerVideoCapturePacketAction.decode(mut r serializer.Reader) !PlayerVideoCapturePacketAction {
	d := r.read_varuint32()!
	match d {
		0 {
			return PlayerVideoCaptureStart{
				frame_rate:  r.le_i32()!
				file_prefix: r.read_string()!
			}
		}
		1 {
			return PlayerVideoCaptureStop{}
		}
		else {
			return error('invalid PlayerVideoCapturePacketAction ${d}')
		}
	}
}

pub struct PlayerVideoCapturePacket {
pub mut:
	action PlayerVideoCapturePacketAction = PlayerVideoCaptureStop{}
}

pub fn (p &PlayerVideoCapturePacket) pid() u16 {
	return 324
}

pub fn (p &PlayerVideoCapturePacket) name() string {
	return 'PlayerVideoCapturePacket'
}

pub fn (p &PlayerVideoCapturePacket) can_be_sent_before_login() bool {
	return false
}

// The payload holds the action twice; both copies are written the same, and decoding keeps the
// second.
pub fn (p &PlayerVideoCapturePacket) encode_payload(mut w serializer.Writer) {
	p.action.encode(mut w)
	p.action.encode(mut w)
}

pub fn (mut p PlayerVideoCapturePacket) decode_payload(mut r serializer.Reader) ! {
	_ := PlayerVideoCapturePacketAction.decode(mut r)!
	p.action = PlayerVideoCapturePacketAction.decode(mut r)!
}
