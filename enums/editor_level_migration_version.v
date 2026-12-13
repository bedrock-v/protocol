module enums

import protocol.serializer

pub enum EditorLevelMigrationVersion as i8 {
	legacy              = 0
	editor_achievements = 1
}

pub fn (e EditorLevelMigrationVersion) encode(mut w serializer.Writer) {
	w.i8(i8(e))
}

pub fn EditorLevelMigrationVersion.decode(mut r serializer.Reader) !EditorLevelMigrationVersion {
	return unsafe { EditorLevelMigrationVersion(r.i8()!) }
}
