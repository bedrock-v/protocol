module main

import protocol
import protocol.enums
import protocol.packets
import protocol.serializer

fn test_pool_registers_the_whole_manifest() {
	pool := protocol.new_pool()
	inactive := [20, 23, 24, 37, 53, 55, 57, 71, 116, 117, 120, 126, 127, 128, 134, 163, 166,
		167, 173, 197, 301, 311, 319]
	assert pool.factories.len == 244
	for id in 1 .. 368 {
		active := (id < 200 || id > 299) && id !in inactive
		assert (u16(id) in pool.factories) == active, 'packet ${id}'
		if active {
			assert i32(enums.MinecraftPacketIds.from(i32(id))!) == id
		}
	}
}

fn test_every_registered_packet_round_trips() ! {
	pool := protocol.new_pool()
	for id, factory in pool.factories {
		original := factory()
		bytes := protocol.encode_packet_to_bytes(original)
		mut r := serializer.new_reader(bytes)
		decoded := pool.decode(mut r) or { return error('${original.name()}: ${err}') }
		assert decoded.pid() == id
		assert r.remaining() == 0, original.name()
		assert protocol.encode_packet_to_bytes(decoded) == bytes, original.name()
		mut expected := factory()
		// An empty bitset encodes as one zero group, which the decoder preserves.
		if mut expected is packets.MovementPredictionSyncPacket {
			expected.flags.raw_groups = [u8(0)]
		}
		assert '${expected}' == '${decoded}'
	}
}
