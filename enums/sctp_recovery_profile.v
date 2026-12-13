module enums

import protocol.serializer

// SctpRecoveryProfile tells the client how to time retries of data it sent that
// was lost. default keeps its usual timing; fast and balanced allow shorter
// delays. A client refuses a value it doesn't know, which decode does not check.
pub enum SctpRecoveryProfile as u8 {
	default  = 0
	fast     = 1
	balanced = 2
}

pub fn (e SctpRecoveryProfile) encode(mut w serializer.Writer) {
	w.u8(u8(e))
}

pub fn SctpRecoveryProfile.decode(mut r serializer.Reader) !SctpRecoveryProfile {
	return unsafe { SctpRecoveryProfile(r.u8()!) }
}
