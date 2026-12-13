module packets

import protocol.serializer
import protocol.enums

pub struct CameraSplineProgressKeyFrame {
pub mut:
	progress f32
	time     f32
	easing   ?enums.CameraSplineEaseType
}

pub fn (t CameraSplineProgressKeyFrame) encode(mut w serializer.Writer) {
	w.le_f32(t.progress)
	w.le_f32(t.time)
	encode_opt_easing(mut w, t.easing)
}

pub fn CameraSplineProgressKeyFrame.decode(mut r serializer.Reader) !CameraSplineProgressKeyFrame {
	mut t := CameraSplineProgressKeyFrame{
		progress: r.le_f32()!
		time:     r.le_f32()!
	}
	if r.bool()! {
		t.easing = enums.CameraSplineEaseType.decode(mut r)!
	}
	return t
}

pub struct CameraSplineRotationKeyFrame {
pub mut:
	rotation [3]f32
	time     f32
	easing   ?enums.CameraSplineEaseType
}

pub fn (t CameraSplineRotationKeyFrame) encode(mut w serializer.Writer) {
	w.le_f32(t.rotation[0])
	w.le_f32(t.rotation[1])
	w.le_f32(t.rotation[2])
	w.le_f32(t.time)
	encode_opt_easing(mut w, t.easing)
}

pub fn CameraSplineRotationKeyFrame.decode(mut r serializer.Reader) !CameraSplineRotationKeyFrame {
	mut t := CameraSplineRotationKeyFrame{
		rotation: [r.le_f32()!, r.le_f32()!, r.le_f32()!]!
		time:     r.le_f32()!
	}
	if r.bool()! {
		t.easing = enums.CameraSplineEaseType.decode(mut r)!
	}
	return t
}

pub struct CameraSplineDefinition {
pub mut:
	name                string
	total_time          f32
	spline_type         string
	control_points      [][3]f32
	progress_key_frames []CameraSplineProgressKeyFrame
	rotation_key_frames []CameraSplineRotationKeyFrame
}

pub fn (t CameraSplineDefinition) encode(mut w serializer.Writer) {
	w.write_string(t.name)
	w.le_f32(t.total_time)
	w.write_string(t.spline_type)
	w.write_varuint32(u32(t.control_points.len))
	for e in t.control_points {
		w.le_f32(e[0])
		w.le_f32(e[1])
		w.le_f32(e[2])
	}
	w.write_varuint32(u32(t.progress_key_frames.len))
	for e in t.progress_key_frames {
		e.encode(mut w)
	}
	w.write_varuint32(u32(t.rotation_key_frames.len))
	for e in t.rotation_key_frames {
		e.encode(mut w)
	}
}

pub fn CameraSplineDefinition.decode(mut r serializer.Reader) !CameraSplineDefinition {
	mut t := CameraSplineDefinition{
		name:        r.read_string()!
		total_time:  r.le_f32()!
		spline_type: r.read_string()!
	}
	point_count := r.read_count()!
	t.control_points = [][3]f32{cap: serializer.prealloc(point_count)}
	for _ in 0 .. point_count {
		t.control_points << [r.le_f32()!, r.le_f32()!, r.le_f32()!]!
	}
	progress_count := r.read_count()!
	t.progress_key_frames = []CameraSplineProgressKeyFrame{cap: serializer.prealloc(progress_count)}
	for _ in 0 .. progress_count {
		t.progress_key_frames << CameraSplineProgressKeyFrame.decode(mut r)!
	}
	rotation_count := r.read_count()!
	t.rotation_key_frames = []CameraSplineRotationKeyFrame{cap: serializer.prealloc(rotation_count)}
	for _ in 0 .. rotation_count {
		t.rotation_key_frames << CameraSplineRotationKeyFrame.decode(mut r)!
	}
	return t
}

fn encode_opt_easing(mut w serializer.Writer, v ?enums.CameraSplineEaseType) {
	if e := v {
		w.bool(true)
		e.encode(mut w)
	} else {
		w.bool(false)
	}
}

pub struct CameraSplinePacket {
pub mut:
	splines []CameraSplineDefinition
}

pub fn (p &CameraSplinePacket) pid() u16 {
	return 338
}

pub fn (p &CameraSplinePacket) name() string {
	return 'CameraSplinePacket'
}

pub fn (p &CameraSplinePacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &CameraSplinePacket) encode_payload(mut w serializer.Writer) {
	w.write_varuint32(u32(p.splines.len))
	for e in p.splines {
		e.encode(mut w)
	}
}

pub fn (mut p CameraSplinePacket) decode_payload(mut r serializer.Reader) ! {
	count := r.read_count()!
	p.splines = []CameraSplineDefinition{cap: serializer.prealloc(count)}
	for _ in 0 .. count {
		p.splines << CameraSplineDefinition.decode(mut r)!
	}
}
