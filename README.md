# protocol

A Minecraft: Bedrock Edition network protocol implementation in V.


## Dependency: nbt

This project consumes the standalone network-NBT codec from
[bedrock-v/nbt](https://github.com/bedrock-v/nbt). Install it into your V module
path before building:

```bash
v install bedrock-v.nbt
```

## Tests

```bash
v test .                  # includes serializer tests
v run examples/roundtrip.v
```

## Usage

```v
import protocol
import protocol.serializer
import protocol.packets

mut pool := protocol.new_pool()
println('proto=${protocol.protocol_id} mc=${protocol.minecraft_version}')

packet := &packets.RequestNetworkSettingsPacket{
	client_network_version: i32(protocol.protocol_id)
}
bytes := protocol.encode_packet_to_bytes(packet)

// decode straight from bytes
mut r := serializer.new_reader(bytes)
decoded := pool.decode(mut r)!
if decoded is packets.RequestNetworkSettingsPacket {
	println('decoded=${decoded.name()} client_network_version=${decoded.client_network_version}')
}
```
