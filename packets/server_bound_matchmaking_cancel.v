module packets

import protocol.serializer

pub struct ServerBoundMatchmakingCancelPacket {}

pub fn (p &ServerBoundMatchmakingCancelPacket) pid() u16 {
	return 356
}

pub fn (p &ServerBoundMatchmakingCancelPacket) name() string {
	return 'ServerBoundMatchmakingCancelPacket'
}

pub fn (p &ServerBoundMatchmakingCancelPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ServerBoundMatchmakingCancelPacket) encode_payload(mut w serializer.Writer) {
}

pub fn (mut p ServerBoundMatchmakingCancelPacket) decode_payload(mut r serializer.Reader) ! {
}
