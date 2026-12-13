module packets

import protocol.serializer

// MusicPlaybackFailure says why music didn't play. state travels as its name.
pub struct MusicPlaybackFailure {
pub mut:
	state       string
	description string
}

pub fn (t MusicPlaybackFailure) encode(mut w serializer.Writer) {
	w.write_string(t.state)
	w.write_string(t.description)
}

pub fn MusicPlaybackFailure.decode(mut r serializer.Reader) !MusicPlaybackFailure {
	return MusicPlaybackFailure{
		state:       r.read_string()!
		description: r.read_string()!
	}
}

pub struct ClientBoundMusicPlaybackFailurePacket {
pub mut:
	failures []MusicPlaybackFailure
}

pub fn (p &ClientBoundMusicPlaybackFailurePacket) pid() u16 {
	return 365
}

pub fn (p &ClientBoundMusicPlaybackFailurePacket) name() string {
	return 'ClientBoundMusicPlaybackFailurePacket'
}

pub fn (p &ClientBoundMusicPlaybackFailurePacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ClientBoundMusicPlaybackFailurePacket) encode_payload(mut w serializer.Writer) {
	w.write_varuint32(u32(p.failures.len))
	for e in p.failures {
		e.encode(mut w)
	}
}

pub fn (mut p ClientBoundMusicPlaybackFailurePacket) decode_payload(mut r serializer.Reader) ! {
	count := r.read_count()!
	p.failures = []MusicPlaybackFailure{cap: serializer.prealloc(count)}
	for _ in 0 .. count {
		p.failures << MusicPlaybackFailure.decode(mut r)!
	}
}
