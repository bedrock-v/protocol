module packets

import protocol.serializer

pub struct SignedChat {
pub mut:
	key_id        string
	sender_id     string
	message_id    string
	scan_text     string
	redacted_text string
	author_name   string
	signature     string
}

pub fn (t SignedChat) encode(mut w serializer.Writer) {
	w.write_string(t.key_id)
	w.write_string(t.sender_id)
	w.write_string(t.message_id)
	w.write_string(t.scan_text)
	w.write_string(t.redacted_text)
	w.write_string(t.author_name)
	w.write_string(t.signature)
}

pub fn SignedChat.decode(mut r serializer.Reader) !SignedChat {
	return SignedChat{
		key_id:        r.read_string()!
		sender_id:     r.read_string()!
		message_id:    r.read_string()!
		scan_text:     r.read_string()!
		redacted_text: r.read_string()!
		author_name:   r.read_string()!
		signature:     r.read_string()!
	}
}

pub struct ChatFormatting {
pub mut:
	name_prefix     ?string
	name_postfix    ?string
	message_prefix  ?string
	message_postfix ?string
}

pub fn (t ChatFormatting) encode(mut w serializer.Writer) {
	encode_opt_string(mut w, t.name_prefix)
	encode_opt_string(mut w, t.name_postfix)
	encode_opt_string(mut w, t.message_prefix)
	encode_opt_string(mut w, t.message_postfix)
}

pub fn ChatFormatting.decode(mut r serializer.Reader) !ChatFormatting {
	mut t := ChatFormatting{}
	if r.bool()! {
		t.name_prefix = r.read_string()!
	}
	if r.bool()! {
		t.name_postfix = r.read_string()!
	}
	if r.bool()! {
		t.message_prefix = r.read_string()!
	}
	if r.bool()! {
		t.message_postfix = r.read_string()!
	}
	return t
}

pub struct ChatPacket {
pub mut:
	signed_chat SignedChat
	room_id     ?string
	formatting  ?ChatFormatting
}

pub fn (p &ChatPacket) pid() u16 {
	return 361
}

pub fn (p &ChatPacket) name() string {
	return 'ChatPacket'
}

pub fn (p &ChatPacket) can_be_sent_before_login() bool {
	return false
}

pub fn (p &ChatPacket) encode_payload(mut w serializer.Writer) {
	p.signed_chat.encode(mut w)
	encode_opt_string(mut w, p.room_id)
	if v := p.formatting {
		w.bool(true)
		v.encode(mut w)
	} else {
		w.bool(false)
	}
}

pub fn (mut p ChatPacket) decode_payload(mut r serializer.Reader) ! {
	p.signed_chat = SignedChat.decode(mut r)!
	if r.bool()! {
		p.room_id = r.read_string()!
	}
	if r.bool()! {
		p.formatting = ChatFormatting.decode(mut r)!
	}
}
