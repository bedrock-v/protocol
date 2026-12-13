module packets

import protocol.serializer
import protocol.types

pub struct PlaySoundPacket {
pub mut:
	name                        string
	position                    types.NetworkBlockPosition
	volume                      f32
	pitch                       f32
	loop_count                  i32
	bypass_listener_range_check bool
	server_sound_handle         ?i64
	playback_position_seconds   ?f32
	start_delay_seconds         ?f32
	attach_options              ?SoundAttachOptions
}

pub fn (p &PlaySoundPacket) pid() u16 {
	return 86
}

pub fn (p &PlaySoundPacket) name() string {
	return 'PlaySoundPacket'
}

pub fn (p &PlaySoundPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &PlaySoundPacket) encode_payload(mut w serializer.Writer) {
	w.write_string(p.name)
	p.position.encode(mut w)
	w.le_f32(p.volume)
	w.le_f32(p.pitch)
	w.write_varint32(p.loop_count)
	w.bool(p.bypass_listener_range_check)
	if v := p.server_sound_handle {
		w.bool(true)
		w.le_i64(v)
	} else {
		w.bool(false)
	}
	if v := p.playback_position_seconds {
		w.bool(true)
		w.le_f32(v)
	} else {
		w.bool(false)
	}
	if v := p.start_delay_seconds {
		w.bool(true)
		w.le_f32(v)
	} else {
		w.bool(false)
	}
	if v := p.attach_options {
		w.bool(true)
		v.encode(mut w)
	} else {
		w.bool(false)
	}
}

// SoundAttachOptions ties a sound to an entity, whose position it then follows.
pub struct SoundAttachOptions {
pub mut:
	entity_runtime_id types.ActorRuntimeID
}

pub fn (t SoundAttachOptions) encode(mut w serializer.Writer) {
	t.entity_runtime_id.encode(mut w)
}

pub fn SoundAttachOptions.decode(mut r serializer.Reader) !SoundAttachOptions {
	return SoundAttachOptions{
		entity_runtime_id: types.ActorRuntimeID.decode(mut r)!
	}
}

pub fn (mut p PlaySoundPacket) decode_payload(mut r serializer.Reader) ! {
	p.name = r.read_string()!
	p.position = types.NetworkBlockPosition.decode(mut r)!
	p.volume = r.le_f32()!
	p.pitch = r.le_f32()!
	p.loop_count = r.read_varint32()!
	p.bypass_listener_range_check = r.bool()!
	if r.bool()! {
		p.server_sound_handle = r.le_i64()!
	}
	if r.bool()! {
		p.playback_position_seconds = r.le_f32()!
	}
	if r.bool()! {
		p.start_delay_seconds = r.le_f32()!
	}
	if r.bool()! {
		p.attach_options = SoundAttachOptions.decode(mut r)!
	}
}
