module packets

import protocol.serializer
import protocol.types

pub struct TransferPlayerPacket {
pub mut:
	server_address    string
	server_port       u16
	reload_world      bool
	gatherings_config ?types.GatheringsConfig
	ui_options        ?TransferPlayerUIOptions
}

pub fn (p &TransferPlayerPacket) pid() u16 {
	return 85
}

pub fn (p &TransferPlayerPacket) name() string {
	return 'TransferPlayerPacket'
}

pub fn (p &TransferPlayerPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &TransferPlayerPacket) encode_payload(mut w serializer.Writer) {
	w.write_string(p.server_address)
	w.le_u16(p.server_port)
	w.bool(p.reload_world)
	if v := p.gatherings_config {
		w.bool(true)
		v.encode(mut w)
	} else {
		w.bool(false)
	}
	if v := p.ui_options {
		w.bool(true)
		v.encode(mut w)
	} else {
		w.bool(false)
	}
}

// TransferPlayerUIOptions sets up the loading screen of a transfer to another
// server. It has no effect when the transfer only reloads the world.
pub struct TransferPlayerUIOptions {
pub mut:
	title_text                  ?string
	body_text                   ?string
	title_visible               ?bool
	body_visible                ?bool
	cancel_button_text          ?string
	cancel_button_visible       ?bool
	cancel_button_delay_seconds ?f32
}

pub fn (t TransferPlayerUIOptions) encode(mut w serializer.Writer) {
	encode_opt_string(mut w, t.title_text)
	encode_opt_string(mut w, t.body_text)
	encode_opt_bool(mut w, t.title_visible)
	encode_opt_bool(mut w, t.body_visible)
	encode_opt_string(mut w, t.cancel_button_text)
	encode_opt_bool(mut w, t.cancel_button_visible)
	if v := t.cancel_button_delay_seconds {
		w.bool(true)
		w.le_f32(v)
	} else {
		w.bool(false)
	}
}

pub fn TransferPlayerUIOptions.decode(mut r serializer.Reader) !TransferPlayerUIOptions {
	mut t := TransferPlayerUIOptions{}
	if r.bool()! {
		t.title_text = r.read_string()!
	}
	if r.bool()! {
		t.body_text = r.read_string()!
	}
	if r.bool()! {
		t.title_visible = r.bool()!
	}
	if r.bool()! {
		t.body_visible = r.bool()!
	}
	if r.bool()! {
		t.cancel_button_text = r.read_string()!
	}
	if r.bool()! {
		t.cancel_button_visible = r.bool()!
	}
	if r.bool()! {
		t.cancel_button_delay_seconds = r.le_f32()!
	}
	return t
}

pub fn (mut p TransferPlayerPacket) decode_payload(mut r serializer.Reader) ! {
	p.server_address = r.read_string()!
	p.server_port = r.le_u16()!
	p.reload_world = r.bool()!
	if r.bool()! {
		p.gatherings_config = types.GatheringsConfig.decode(mut r)!
	}
	if r.bool()! {
		p.ui_options = TransferPlayerUIOptions.decode(mut r)!
	}
}

fn encode_opt_bool(mut w serializer.Writer, v ?bool) {
	if val := v {
		w.bool(true)
		w.bool(val)
	} else {
		w.bool(false)
	}
}
