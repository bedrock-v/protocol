module packets

import protocol.serializer

pub struct ServerBoundRequestOnlineMusicPlaybackPacket {
pub mut:
	request_id       u32
	sound_event_name string
}

pub fn (p &ServerBoundRequestOnlineMusicPlaybackPacket) pid() u16 {
	return 362
}

pub fn (p &ServerBoundRequestOnlineMusicPlaybackPacket) name() string {
	return 'ServerBoundRequestOnlineMusicPlaybackPacket'
}

pub fn (p &ServerBoundRequestOnlineMusicPlaybackPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ServerBoundRequestOnlineMusicPlaybackPacket) encode_payload(mut w serializer.Writer) {
	w.le_u32(p.request_id)
	w.write_string(p.sound_event_name)
}

pub fn (mut p ServerBoundRequestOnlineMusicPlaybackPacket) decode_payload(mut r serializer.Reader) ! {
	p.request_id = r.le_u32()!
	p.sound_event_name = r.read_string()!
}
