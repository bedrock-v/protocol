module packets

import protocol.serializer

pub struct ClientBoundAttributeLayerSyncPacket {
pub mut:
	data ClientBoundAttributeLayerSyncData = UpdateAttributeLayersData{}
}

pub fn (p &ClientBoundAttributeLayerSyncPacket) pid() u16 {
	return 345
}

pub fn (p &ClientBoundAttributeLayerSyncPacket) name() string {
	return 'ClientBoundAttributeLayerSyncPacket'
}

pub fn (p &ClientBoundAttributeLayerSyncPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ClientBoundAttributeLayerSyncPacket) encode_payload(mut w serializer.Writer) {
	p.data.encode(mut w)
}

pub fn (mut p ClientBoundAttributeLayerSyncPacket) decode_payload(mut r serializer.Reader) ! {
	p.data = ClientBoundAttributeLayerSyncData.decode(mut r)!
}

pub struct UpdateAttributeLayersData {
pub mut:
	layers []AttributeLayerData
}

pub struct UpdateAttributeLayerSettingsData {
pub mut:
	name      string
	dimension i32
	settings  AttributeLayerSettings
}

pub struct UpdateEnvironmentAttributesData {
pub mut:
	name       string
	dimension  i32
	attributes []EnvironmentAttributeData
}

pub struct RemoveEnvironmentAttributesData {
pub mut:
	name       string
	dimension  i32
	attributes []string
}

pub type ClientBoundAttributeLayerSyncData = RemoveEnvironmentAttributesData
	| UpdateAttributeLayerSettingsData
	| UpdateAttributeLayersData
	| UpdateEnvironmentAttributesData

fn write_environment_attribute_list(mut w serializer.Writer, list []EnvironmentAttributeData) {
	w.write_varuint32(u32(list.len))
	for e in list {
		e.encode(mut w)
	}
}

fn read_environment_attribute_list(mut r serializer.Reader) ![]EnvironmentAttributeData {
	count := r.read_count()!
	mut out := []EnvironmentAttributeData{cap: serializer.prealloc(count)}
	for _ in 0 .. count {
		out << EnvironmentAttributeData.decode(mut r)!
	}
	return out
}

pub fn (t ClientBoundAttributeLayerSyncData) encode(mut w serializer.Writer) {
	match t {
		UpdateAttributeLayersData {
			w.write_varuint32(0)
			w.write_varuint32(u32(t.layers.len))
			for l in t.layers {
				l.encode(mut w)
			}
		}
		UpdateAttributeLayerSettingsData {
			w.write_varuint32(1)
			w.write_string(t.name)
			w.write_varint32(t.dimension)
			t.settings.encode(mut w)
		}
		UpdateEnvironmentAttributesData {
			w.write_varuint32(2)
			w.write_string(t.name)
			w.write_varint32(t.dimension)
			write_environment_attribute_list(mut w, t.attributes)
		}
		RemoveEnvironmentAttributesData {
			w.write_varuint32(3)
			w.write_string(t.name)
			w.write_varint32(t.dimension)
			w.write_varuint32(u32(t.attributes.len))
			for s in t.attributes {
				w.write_string(s)
			}
		}
	}
}

pub fn ClientBoundAttributeLayerSyncData.decode(mut r serializer.Reader) !ClientBoundAttributeLayerSyncData {
	kind := r.read_varuint32()!
	match kind {
		0 {
			count := r.read_count()!
			mut layers := []AttributeLayerData{cap: serializer.prealloc(count)}
			for _ in 0 .. count {
				layers << AttributeLayerData.decode(mut r)!
			}
			return UpdateAttributeLayersData{
				layers: layers
			}
		}
		1 {
			return UpdateAttributeLayerSettingsData{
				name:      r.read_string()!
				dimension: r.read_varint32()!
				settings:  AttributeLayerSettings.decode(mut r)!
			}
		}
		2 {
			return UpdateEnvironmentAttributesData{
				name:       r.read_string()!
				dimension:  r.read_varint32()!
				attributes: read_environment_attribute_list(mut r)!
			}
		}
		3 {
			name := r.read_string()!
			dimension := r.read_varint32()!
			count := r.read_count()!
			mut attributes := []string{cap: serializer.prealloc(count)}
			for _ in 0 .. count {
				attributes << r.read_string()!
			}
			return RemoveEnvironmentAttributesData{
				name:       name
				dimension:  dimension
				attributes: attributes
			}
		}
		else {
			return error('unknown attribute layer sync data type ${kind}')
		}
	}
}

pub struct AttributeLayerData {
pub mut:
	name       string
	dimension  i32
	settings   AttributeLayerSettings
	attributes []EnvironmentAttributeData
}

pub fn (t AttributeLayerData) encode(mut w serializer.Writer) {
	w.write_string(t.name)
	w.write_varint32(t.dimension)
	t.settings.encode(mut w)
	write_environment_attribute_list(mut w, t.attributes)
}

pub fn AttributeLayerData.decode(mut r serializer.Reader) !AttributeLayerData {
	return AttributeLayerData{
		name:       r.read_string()!
		dimension:  r.read_varint32()!
		settings:   AttributeLayerSettings.decode(mut r)!
		attributes: read_environment_attribute_list(mut r)!
	}
}

pub struct AttributeLayerSettings {
pub mut:
	priority           i32
	weight             f32
	enabled            bool
	transitions_paused bool
}

pub fn (t AttributeLayerSettings) encode(mut w serializer.Writer) {
	w.le_i32(t.priority)
	w.le_f32(t.weight)
	w.bool(t.enabled)
	w.bool(t.transitions_paused)
}

pub fn AttributeLayerSettings.decode(mut r serializer.Reader) !AttributeLayerSettings {
	return AttributeLayerSettings{
		priority:           r.le_i32()!
		weight:             r.le_f32()!
		enabled:            r.bool()!
		transitions_paused: r.bool()!
	}
}

// EnvironmentAttributeData sets one environment attribute of a layer to a
// constant or as a transition between two values.
pub struct EnvironmentAttributeData {
pub mut:
	attribute_name string
	payload        EnvironmentAttributePayload = AttributeConstant{}
}

pub fn (t EnvironmentAttributeData) encode(mut w serializer.Writer) {
	w.write_string(t.attribute_name)
	t.payload.encode(mut w)
}

pub fn EnvironmentAttributeData.decode(mut r serializer.Reader) !EnvironmentAttributeData {
	return EnvironmentAttributeData{
		attribute_name: r.read_string()!
		payload:        EnvironmentAttributePayload.decode(mut r)!
	}
}

pub struct AttributeConstant {
pub mut:
	value EnvironmentAttributeValue = AttributeDataBool{}
}

pub struct AttributeTransition {
pub mut:
	from     EnvironmentAttributeValue = AttributeDataBool{}
	to       EnvironmentAttributeValue = AttributeDataBool{}
	settings AttributeTransitionSettings
}

pub struct AttributeNoiseTransition {
pub mut:
	from     EnvironmentAttributeValue = AttributeDataBool{}
	to       EnvironmentAttributeValue = AttributeDataBool{}
	settings AttributeNoiseTransitionSettings
}

pub type EnvironmentAttributePayload = AttributeConstant
	| AttributeNoiseTransition
	| AttributeTransition

pub fn (t EnvironmentAttributePayload) encode(mut w serializer.Writer) {
	match t {
		AttributeConstant {
			w.write_varuint32(0)
			t.value.encode(mut w)
		}
		AttributeTransition {
			w.write_varuint32(1)
			t.from.encode(mut w)
			t.to.encode(mut w)
			t.settings.encode(mut w)
		}
		AttributeNoiseTransition {
			w.write_varuint32(2)
			t.from.encode(mut w)
			t.to.encode(mut w)
			t.settings.encode(mut w)
		}
	}
}

pub fn EnvironmentAttributePayload.decode(mut r serializer.Reader) !EnvironmentAttributePayload {
	kind := r.read_varuint32()!
	match kind {
		0 {
			return AttributeConstant{
				value: EnvironmentAttributeValue.decode(mut r)!
			}
		}
		1 {
			return AttributeTransition{
				from:     EnvironmentAttributeValue.decode(mut r)!
				to:       EnvironmentAttributeValue.decode(mut r)!
				settings: AttributeTransitionSettings.decode(mut r)!
			}
		}
		2 {
			return AttributeNoiseTransition{
				from:     EnvironmentAttributeValue.decode(mut r)!
				to:       EnvironmentAttributeValue.decode(mut r)!
				settings: AttributeNoiseTransitionSettings.decode(mut r)!
			}
		}
		else {
			return error('unknown environment attribute payload type ${kind}')
		}
	}
}

pub struct AttributeTransitionSettings {
pub mut:
	total_transition_ticks   u32
	current_transition_ticks u32
	easing                   i32
	clock_name               string
}

pub fn (t AttributeTransitionSettings) encode(mut w serializer.Writer) {
	w.write_varuint32(t.total_transition_ticks)
	w.write_varuint32(t.current_transition_ticks)
	w.write_varint32(t.easing)
	w.write_string(t.clock_name)
}

pub fn AttributeTransitionSettings.decode(mut r serializer.Reader) !AttributeTransitionSettings {
	return AttributeTransitionSettings{
		total_transition_ticks:   r.read_varuint32()!
		current_transition_ticks: r.read_varuint32()!
		easing:                   r.read_varint32()!
		clock_name:               r.read_string()!
	}
}

pub struct AttributeNoiseTransitionSettings {
pub mut:
	total_transition_ticks   u32
	current_transition_ticks u32
	easing                   i32
	clock_name               string
	local_transition_ticks   u32
	noise_name               string
	noise_alignment          NoiseAlignment
}

pub fn (t AttributeNoiseTransitionSettings) encode(mut w serializer.Writer) {
	w.write_varuint32(t.total_transition_ticks)
	w.write_varuint32(t.current_transition_ticks)
	w.write_varint32(t.easing)
	w.write_string(t.clock_name)
	w.write_varuint32(t.local_transition_ticks)
	w.write_string(t.noise_name)
	t.noise_alignment.encode(mut w)
}

pub fn AttributeNoiseTransitionSettings.decode(mut r serializer.Reader) !AttributeNoiseTransitionSettings {
	return AttributeNoiseTransitionSettings{
		total_transition_ticks:   r.read_varuint32()!
		current_transition_ticks: r.read_varuint32()!
		easing:                   r.read_varint32()!
		clock_name:               r.read_string()!
		local_transition_ticks:   r.read_varuint32()!
		noise_name:               r.read_string()!
		noise_alignment:          NoiseAlignment.decode(mut r)!
	}
}

// The operations travel as their names such as override or alpha_blend.
pub struct AttributeDataBool {
pub mut:
	value     bool
	operation string
}

pub struct AttributeDataFloat {
pub mut:
	value          f32
	operation      string
	constraint_min ?f32
	constraint_max ?f32
}

pub struct AttributeDataColor {
pub mut:
	value     [4]i32
	operation string
}

pub struct AttributeDataString {
pub mut:
	value     string
	operation string
}

pub type EnvironmentAttributeValue = AttributeDataBool
	| AttributeDataColor
	| AttributeDataFloat
	| AttributeDataString

pub fn (t EnvironmentAttributeValue) encode(mut w serializer.Writer) {
	match t {
		AttributeDataBool {
			w.write_varuint32(0)
			w.bool(t.value)
			w.write_string(t.operation)
		}
		AttributeDataFloat {
			w.write_varuint32(1)
			w.le_f32(t.value)
			w.write_string(t.operation)
			write_optional_f32(mut w, t.constraint_min)
			write_optional_f32(mut w, t.constraint_max)
		}
		AttributeDataColor {
			w.write_varuint32(2)
			for c in t.value {
				w.le_i32(c)
			}
			w.write_string(t.operation)
		}
		AttributeDataString {
			w.write_varuint32(3)
			w.write_string(t.value)
			w.write_string(t.operation)
		}
	}
}

pub fn EnvironmentAttributeValue.decode(mut r serializer.Reader) !EnvironmentAttributeValue {
	kind := r.read_varuint32()!
	match kind {
		0 {
			return AttributeDataBool{
				value:     r.bool()!
				operation: r.read_string()!
			}
		}
		1 {
			value := r.le_f32()!
			operation := r.read_string()!
			mut t := AttributeDataFloat{
				value:     value
				operation: operation
			}
			if r.bool()! {
				t.constraint_min = r.le_f32()!
			}
			if r.bool()! {
				t.constraint_max = r.le_f32()!
			}
			return t
		}
		2 {
			return AttributeDataColor{
				value:     [r.le_i32()!, r.le_i32()!, r.le_i32()!, r.le_i32()!]!
				operation: r.read_string()!
			}
		}
		3 {
			return AttributeDataString{
				value:     r.read_string()!
				operation: r.read_string()!
			}
		}
		else {
			return error('unknown environment attribute value type ${kind}')
		}
	}
}

fn write_optional_f32(mut w serializer.Writer, value ?f32) {
	if v := value {
		w.bool(true)
		w.le_f32(v)
	} else {
		w.bool(false)
	}
}

pub enum NoiseAlignmentType as u8 {
	min_local_transition_end = 0
}

pub fn (e NoiseAlignmentType) encode(mut w serializer.Writer) {
	w.u8(u8(e))
}

pub fn NoiseAlignmentType.decode(mut r serializer.Reader) !NoiseAlignmentType {
	return unsafe { NoiseAlignmentType(r.u8()!) }
}

pub struct NoiseAlignment {
pub mut:
	alignment_type NoiseAlignmentType
	value          u32
}

pub fn (t NoiseAlignment) encode(mut w serializer.Writer) {
	t.alignment_type.encode(mut w)
	w.write_varuint32(t.value)
}

pub fn NoiseAlignment.decode(mut r serializer.Reader) !NoiseAlignment {
	return NoiseAlignment{
		alignment_type: NoiseAlignmentType.decode(mut r)!
		value:          r.read_varuint32()!
	}
}
