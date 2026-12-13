module packets

import protocol.serializer

// ClientBoundPlayAudioContentPacket plays signed audio content. The metadata and
// content are compact JWTs and playback_type travels as its name.
pub struct ClientBoundPlayAudioContentPacket {
pub mut:
	shared_metadata  string
	playback_content string
	playback_type    string
	play_sound       PlaySoundPacket
}

pub fn (p &ClientBoundPlayAudioContentPacket) pid() u16 {
	return 359
}

pub fn (p &ClientBoundPlayAudioContentPacket) name() string {
	return 'ClientBoundPlayAudioContentPacket'
}

pub fn (p &ClientBoundPlayAudioContentPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ClientBoundPlayAudioContentPacket) encode_payload(mut w serializer.Writer) {
	w.write_string(p.shared_metadata)
	w.write_string(p.playback_content)
	w.write_string(p.playback_type)
	p.play_sound.encode_payload(mut w)
}

pub fn (mut p ClientBoundPlayAudioContentPacket) decode_payload(mut r serializer.Reader) ! {
	p.shared_metadata = r.read_string()!
	p.playback_content = r.read_string()!
	p.playback_type = r.read_string()!
	p.play_sound.decode_payload(mut r)!
}
