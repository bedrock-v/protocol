module enums

import protocol.serializer

pub enum MatchmakingState as u8 {
	idle               = 0
	matchmaking        = 1
	match_found        = 2
	canceled           = 3
	player_left_party  = 4
	player_left_server = 5
	server_shutdown    = 6
	timed_out          = 7
	requeue_as_party   = 8
}

pub fn (e MatchmakingState) encode(mut w serializer.Writer) {
	w.u8(u8(e))
}

pub fn MatchmakingState.decode(mut r serializer.Reader) !MatchmakingState {
	return unsafe { MatchmakingState(r.u8()!) }
}
