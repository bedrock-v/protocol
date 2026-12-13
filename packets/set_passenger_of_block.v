module packets

import protocol.serializer
import protocol.types

pub struct SetPassengerOfBlockPacket {
pub mut:
	passenger          types.ActorUniqueID
	passenger_of_block ?types.PassengerOfBlockArguments
}

pub fn (p &SetPassengerOfBlockPacket) pid() u16 {
	return 357
}

pub fn (p &SetPassengerOfBlockPacket) name() string {
	return 'SetPassengerOfBlockPacket'
}

pub fn (p &SetPassengerOfBlockPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &SetPassengerOfBlockPacket) encode_payload(mut w serializer.Writer) {
	p.passenger.encode(mut w)
	if v := p.passenger_of_block {
		w.bool(true)
		v.encode(mut w)
	} else {
		w.bool(false)
	}
}

pub fn (mut p SetPassengerOfBlockPacket) decode_payload(mut r serializer.Reader) ! {
	p.passenger = types.ActorUniqueID.decode(mut r)!
	if r.bool()! {
		p.passenger_of_block = types.PassengerOfBlockArguments.decode(mut r)!
	}
}
