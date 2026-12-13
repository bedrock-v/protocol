module packets

import protocol.serializer

pub struct PlayerToggleArmorVisibilityRequestPacket {
pub mut:
	hide_armor bool
}

pub fn (p &PlayerToggleArmorVisibilityRequestPacket) pid() u16 {
	return 364
}

pub fn (p &PlayerToggleArmorVisibilityRequestPacket) name() string {
	return 'PlayerToggleArmorVisibilityRequestPacket'
}

pub fn (p &PlayerToggleArmorVisibilityRequestPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &PlayerToggleArmorVisibilityRequestPacket) encode_payload(mut w serializer.Writer) {
	w.bool(p.hide_armor)
}

pub fn (mut p PlayerToggleArmorVisibilityRequestPacket) decode_payload(mut r serializer.Reader) ! {
	p.hide_armor = r.bool()!
}
