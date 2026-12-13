module enums

import protocol.serializer

// SctpRecoveryProfile tells the client how soon to retry data it sent that was
// lost. default keeps the client's own timing; fast and balanced retry sooner.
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
