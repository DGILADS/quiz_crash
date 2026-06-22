import 'package:hive/hive.dart';
import 'package:quiz_crash/domain/entities/player_profile.dart';

/// Modelo Hive para [PlayerProfile].
///
/// TypeAdapter escrito manualmente (sem codegen).
@HiveType(typeId: 1)
class HivePlayerProfile extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? email;

  @HiveField(3)
  DateTime createdAt;

  HivePlayerProfile({
    required this.id,
    required this.name,
    this.email,
    required this.createdAt,
  });

  factory HivePlayerProfile.fromDomain(PlayerProfile profile) {
    return HivePlayerProfile(
      id: profile.id,
      name: profile.name,
      email: profile.email,
      createdAt: profile.createdAt,
    );
  }

  PlayerProfile toDomain() {
    return PlayerProfile(
      id: id,
      name: name,
      email: email,
      createdAt: createdAt,
    );
  }
}

/// TypeAdapter manual para [HivePlayerProfile].
class HivePlayerProfileAdapter extends TypeAdapter<HivePlayerProfile> {
  @override
  final int typeId = 1;

  @override
  HivePlayerProfile read(BinaryReader reader) {
    return HivePlayerProfile(
      id: reader.readString(),
      name: reader.readString(),
      email: reader.readBool() ? reader.readString() : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, HivePlayerProfile obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeBool(obj.email != null);
    if (obj.email != null) writer.writeString(obj.email!);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}
