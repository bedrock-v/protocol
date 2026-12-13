module types

import protocol.serializer

pub struct GatheringsConfig {
pub mut:
	experience_id   Uuid
	experience_name string
	world_id        ?Uuid
	world_name      ?string
	creator_id      string
	target_id       ?Uuid
	scenario_id     ?string
	server_id       ?string
}

pub fn (t GatheringsConfig) encode(mut w serializer.Writer) {
	t.experience_id.encode(mut w)
	w.write_string(t.experience_name)
	encode_opt_uuid(mut w, t.world_id)
	encode_opt_str(mut w, t.world_name)
	w.write_string(t.creator_id)
	encode_opt_uuid(mut w, t.target_id)
	encode_opt_str(mut w, t.scenario_id)
	encode_opt_str(mut w, t.server_id)
}

pub fn GatheringsConfig.decode(mut r serializer.Reader) !GatheringsConfig {
	mut t := GatheringsConfig{
		experience_id:   Uuid.decode(mut r)!
		experience_name: r.read_string()!
	}
	if r.bool()! {
		t.world_id = Uuid.decode(mut r)!
	}
	if r.bool()! {
		t.world_name = r.read_string()!
	}
	t.creator_id = r.read_string()!
	if r.bool()! {
		t.target_id = Uuid.decode(mut r)!
	}
	if r.bool()! {
		t.scenario_id = r.read_string()!
	}
	if r.bool()! {
		t.server_id = r.read_string()!
	}
	return t
}

fn encode_opt_uuid(mut w serializer.Writer, v ?Uuid) {
	if id := v {
		w.bool(true)
		id.encode(mut w)
	} else {
		w.bool(false)
	}
}

fn encode_opt_str(mut w serializer.Writer, v ?string) {
	if s := v {
		w.bool(true)
		w.write_string(s)
	} else {
		w.bool(false)
	}
}
