module packets

import protocol.serializer

// ClientBoundOnlineMusicPlaybackResponsePacket answers a request for online
// music. state travels as its name; the metadata and content are compact JWTs.
pub struct ClientBoundOnlineMusicPlaybackResponsePacket {
pub mut:
	request_id       u32
	state            string
	shared_metadata  string
	playback_content string
}

pub fn (p &ClientBoundOnlineMusicPlaybackResponsePacket) pid() u16 {
	return 363
}

pub fn (p &ClientBoundOnlineMusicPlaybackResponsePacket) name() string {
	return 'ClientBoundOnlineMusicPlaybackResponsePacket'
}

pub fn (p &ClientBoundOnlineMusicPlaybackResponsePacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ClientBoundOnlineMusicPlaybackResponsePacket) encode_payload(mut w serializer.Writer) {
	w.le_u32(p.request_id)
	w.write_string(p.state)
	w.write_string(p.shared_metadata)
	w.write_string(p.playback_content)
}

pub fn (mut p ClientBoundOnlineMusicPlaybackResponsePacket) decode_payload(mut r serializer.Reader) ! {
	p.request_id = r.le_u32()!
	p.state = r.read_string()!
	p.shared_metadata = r.read_string()!
	p.playback_content = r.read_string()!
}
