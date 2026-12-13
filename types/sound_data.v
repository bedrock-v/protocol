module types

import protocol.serializer

pub struct SoundDataStop {}

pub struct SoundDataSetVolume {
pub mut:
	volume f32
}

pub struct SoundDataSetPitch {
pub mut:
	pitch f32
}

pub struct SoundDataFade {
pub mut:
	duration      f32
	target_volume f32
}

pub struct SoundDataSeekTo {
pub mut:
	seconds f32
}

pub struct SoundDataPause {}

pub struct SoundDataResume {}

pub type SoundData = SoundDataFade
	| SoundDataPause
	| SoundDataResume
	| SoundDataSeekTo
	| SoundDataSetPitch
	| SoundDataSetVolume
	| SoundDataStop

// type_id is the update's place in the variant. The wire carries it twice: as
// the variant index and again as the update's own type byte.
pub fn (t SoundData) type_id() u8 {
	return match t {
		SoundDataStop { 0 }
		SoundDataSetVolume { 1 }
		SoundDataSetPitch { 2 }
		SoundDataFade { 3 }
		SoundDataSeekTo { 4 }
		SoundDataPause { 5 }
		SoundDataResume { 6 }
	}
}

pub fn (t SoundData) encode(mut w serializer.Writer) {
	w.write_varuint32(t.type_id())
	w.u8(t.type_id())
	match t {
		SoundDataStop {}
		SoundDataSetVolume {
			w.le_f32(t.volume)
		}
		SoundDataSetPitch {
			w.le_f32(t.pitch)
		}
		SoundDataFade {
			w.le_f32(t.duration)
			w.le_f32(t.target_volume)
		}
		SoundDataSeekTo {
			w.le_f32(t.seconds)
		}
		SoundDataPause {}
		SoundDataResume {}
	}
}

pub fn SoundData.decode(mut r serializer.Reader) !SoundData {
	d := r.read_varuint32()!
	inner := r.u8()!
	if u32(inner) != d {
		return error('sound data update ${d} names itself ${inner}')
	}
	match d {
		0 {
			return SoundDataStop{}
		}
		1 {
			return SoundDataSetVolume{
				volume: r.le_f32()!
			}
		}
		2 {
			return SoundDataSetPitch{
				pitch: r.le_f32()!
			}
		}
		3 {
			return SoundDataFade{
				duration:      r.le_f32()!
				target_volume: r.le_f32()!
			}
		}
		4 {
			return SoundDataSeekTo{
				seconds: r.le_f32()!
			}
		}
		5 {
			return SoundDataPause{}
		}
		6 {
			return SoundDataResume{}
		}
		else {
			return error('invalid SoundData ${d}')
		}
	}
}
