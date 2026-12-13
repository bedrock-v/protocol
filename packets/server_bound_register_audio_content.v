module packets

import protocol.serializer

// AudioContentRegistration names a piece of signed audio content. The three
// contents are compact JWTs.
pub struct AudioContentRegistration {
pub mut:
	audio_content_id string
	shared_metadata  string
	server_content   string
	playback_content string
}

pub fn (t AudioContentRegistration) encode(mut w serializer.Writer) {
	w.write_string(t.audio_content_id)
	w.write_string(t.shared_metadata)
	w.write_string(t.server_content)
	w.write_string(t.playback_content)
}

pub fn AudioContentRegistration.decode(mut r serializer.Reader) !AudioContentRegistration {
	return AudioContentRegistration{
		audio_content_id: r.read_string()!
		shared_metadata:  r.read_string()!
		server_content:   r.read_string()!
		playback_content: r.read_string()!
	}
}

pub struct ServerBoundRegisterAudioContentPacket {
pub mut:
	registrations []AudioContentRegistration
}

pub fn (p &ServerBoundRegisterAudioContentPacket) pid() u16 {
	return 360
}

pub fn (p &ServerBoundRegisterAudioContentPacket) name() string {
	return 'ServerBoundRegisterAudioContentPacket'
}

pub fn (p &ServerBoundRegisterAudioContentPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ServerBoundRegisterAudioContentPacket) encode_payload(mut w serializer.Writer) {
	w.write_varuint32(u32(p.registrations.len))
	for e in p.registrations {
		e.encode(mut w)
	}
}

pub fn (mut p ServerBoundRegisterAudioContentPacket) decode_payload(mut r serializer.Reader) ! {
	count := r.read_count()!
	p.registrations = []AudioContentRegistration{cap: serializer.prealloc(count)}
	for _ in 0 .. count {
		p.registrations << AudioContentRegistration.decode(mut r)!
	}
}
