module packets

import protocol.serializer
import protocol.enums

pub struct MatchmakingStateOptions {
pub mut:
	triggering_player_name    ?string
	triggered_by_local_player ?bool
}

pub fn (t MatchmakingStateOptions) encode(mut w serializer.Writer) {
	if v := t.triggering_player_name {
		w.bool(true)
		w.write_string(v)
	} else {
		w.bool(false)
	}
	if v := t.triggered_by_local_player {
		w.bool(true)
		w.bool(v)
	} else {
		w.bool(false)
	}
}

pub fn MatchmakingStateOptions.decode(mut r serializer.Reader) !MatchmakingStateOptions {
	mut t := MatchmakingStateOptions{}
	if r.bool()! {
		t.triggering_player_name = r.read_string()!
	}
	if r.bool()! {
		t.triggered_by_local_player = r.bool()!
	}
	return t
}

pub struct ClientBoundMatchmakingStatePacket {
pub mut:
	state            enums.MatchmakingState
	destination_name string
	options          ?MatchmakingStateOptions
}

pub fn (p &ClientBoundMatchmakingStatePacket) pid() u16 {
	return 353
}

pub fn (p &ClientBoundMatchmakingStatePacket) name() string {
	return 'ClientBoundMatchmakingStatePacket'
}

pub fn (p &ClientBoundMatchmakingStatePacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ClientBoundMatchmakingStatePacket) encode_payload(mut w serializer.Writer) {
	p.state.encode(mut w)
	w.write_string(p.destination_name)
	if v := p.options {
		w.bool(true)
		v.encode(mut w)
	} else {
		w.bool(false)
	}
}

pub fn (mut p ClientBoundMatchmakingStatePacket) decode_payload(mut r serializer.Reader) ! {
	p.state = enums.MatchmakingState.decode(mut r)!
	p.destination_name = r.read_string()!
	if r.bool()! {
		p.options = MatchmakingStateOptions.decode(mut r)!
	}
}
