import 'package:hive/hive.dart';
import 'package:quiz_crash/domain/entities/game_result.dart';

/// Modelo Hive para [GameResult].
///
/// TypeAdapter escrito manualmente (sem codegen) conforme política do projeto.
@HiveType(typeId: 0)
class HiveGameResult extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String playerId;

  @HiveField(2)
  String playerName;

  @HiveField(3)
  DateTime playedAt;

  @HiveField(4)
  int durationSeconds;

  @HiveField(5)
  int phaseReached;

  @HiveField(6)
  int correctAnswers;

  @HiveField(7)
  int wrongAnswers;

  @HiveField(8)
  int score;

  @HiveField(9)
  double accuracy;

  /// Flag de sincronização: true se já foi enviado ao Supabase.
  @HiveField(10)
  bool synced;

  HiveGameResult({
    required this.id,
    required this.playerId,
    required this.playerName,
    required this.playedAt,
    required this.durationSeconds,
    required this.phaseReached,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.score,
    required this.accuracy,
    this.synced = false,
  });

  factory HiveGameResult.fromDomain(GameResult result) {
    return HiveGameResult(
      id: result.id ?? '',
      playerId: result.playerId,
      playerName: result.playerName,
      playedAt: result.playedAt,
      durationSeconds: result.durationSeconds,
      phaseReached: result.phaseReached,
      correctAnswers: result.correctAnswers,
      wrongAnswers: result.wrongAnswers,
      score: result.score,
      accuracy: result.accuracy,
    );
  }

  GameResult toDomain() {
    return GameResult(
      id: id,
      playerId: playerId,
      playerName: playerName,
      playedAt: playedAt,
      durationSeconds: durationSeconds,
      phaseReached: phaseReached,
      correctAnswers: correctAnswers,
      wrongAnswers: wrongAnswers,
      score: score,
      accuracy: accuracy,
    );
  }
}

/// TypeAdapter manual para [HiveGameResult].
class HiveGameResultAdapter extends TypeAdapter<HiveGameResult> {
  @override
  final int typeId = 0;

  @override
  HiveGameResult read(BinaryReader reader) {
    return HiveGameResult(
      id: reader.readString(),
      playerId: reader.readString(),
      playerName: reader.readString(),
      playedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      durationSeconds: reader.readInt(),
      phaseReached: reader.readInt(),
      correctAnswers: reader.readInt(),
      wrongAnswers: reader.readInt(),
      score: reader.readInt(),
      accuracy: reader.readDouble(),
      synced: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, HiveGameResult obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.playerId);
    writer.writeString(obj.playerName);
    writer.writeInt(obj.playedAt.millisecondsSinceEpoch);
    writer.writeInt(obj.durationSeconds);
    writer.writeInt(obj.phaseReached);
    writer.writeInt(obj.correctAnswers);
    writer.writeInt(obj.wrongAnswers);
    writer.writeInt(obj.score);
    writer.writeDouble(obj.accuracy);
    writer.writeBool(obj.synced);
  }
}
