import 'dart:math' as math;
import 'dart:typed_data';

/// Observations acoustiques purement factuelles et non jugeantes calculées
/// 100 % localement sur une prise WAV PCM16 mono (16 kHz).
class LocalVoiceObservation {
  const LocalVoiceObservation({
    required this.durationSeconds,
    required this.pauseCount,
    required this.longSilenceCount,
    required this.speechRatio,
    required this.dynamicRangeDb,
    required this.expectedCues,
  });

  final double durationSeconds;

  /// Pauses nettes détectées (≥ 0,55 s) entre la première et la dernière parole.
  final int pauseCount;

  /// Silences appuyés détectés (≥ 1,4 s) au cœur de la prise.
  final int longSilenceCount;

  /// Part de la prise contenant de la voix (0..1).
  final double speechRatio;

  /// Écart dynamique entre passages calmes et appuis vocaux (en dB).
  final double dynamicRangeDb;

  /// Nombre de repères `[pause]` et `[silence]` dans le texte du discours.
  final int expectedCues;

  /// Libellé qualitatif bienveillant décrivant le relief vocal (sans note).
  String get reliefLabel {
    if (dynamicRangeDb >= 11.0) return 'Belles nuances d’intensité';
    if (dynamicRangeDb >= 6.0) return 'Relief vocal présent';
    return 'Voix posée et régulière';
  }
}

/// Analyseur acoustique léger en Dart pur, sans dépendance externe ni réseau.
abstract final class LocalVoiceAnalyzer {
  static const int _wavHeaderBytes = 44;
  static const double _voiceThresholdRms = 0.010; // ~ -40 dBFS

  /// Retourne `null` si le buffer est trop court ou ne contient pas de parole.
  static LocalVoiceObservation? analyzeWav(
    Uint8List? wav, {
    int sampleRate = 16000,
    int expectedCues = 0,
  }) {
    if (wav == null || wav.length <= _wavHeaderBytes + sampleRate) {
      return null;
    }

    final frameSamples = math.max(1, sampleRate ~/ 50); // trames de 20 ms
    final pcmBytes = wav.length - _wavHeaderBytes;
    final totalSamples = pcmBytes ~/ 2;
    if (totalSamples < frameSamples * 10) return null;

    final data = ByteData.sublistView(wav, _wavHeaderBytes);
    final frameRms = <double>[];
    final voiced = <bool>[];

    for (var start = 0; start + frameSamples <= totalSamples; start += frameSamples) {
      var sumSq = 0.0;
      for (var i = 0; i < frameSamples; i++) {
        final s = data.getInt16((start + i) * 2, Endian.little) / 32768.0;
        sumSq += s * s;
      }
      final rms = math.sqrt(sumSq / frameSamples);
      frameRms.add(rms);
      voiced.add(rms > _voiceThresholdRms);
    }

    final firstVoiced = voiced.indexOf(true);
    final lastVoiced = voiced.lastIndexOf(true);
    if (firstVoiced < 0 || lastVoiced <= firstVoiced) {
      return null;
    }

    // Compte les pauses à l'intérieur de la prise vocale (hors silence avant/après).
    var pauseCount = 0;
    var longSilenceCount = 0;
    var voicedCount = 0;
    var silentRun = 0;
    const minPauseFrames = 28; // 560 ms
    const longSilenceFrames = 70; // 1,4 s
    final voicedLevelsDb = <double>[];

    for (var i = firstVoiced; i <= lastVoiced; i++) {
      if (voiced[i]) {
        voicedCount++;
        final db = 20.0 * math.log(math.max(frameRms[i], 1e-6)) / math.ln10;
        voicedLevelsDb.add(db);
        if (silentRun >= minPauseFrames) {
          pauseCount++;
          if (silentRun >= longSilenceFrames) {
            longSilenceCount++;
          }
        }
        silentRun = 0;
      } else {
        silentRun++;
      }
    }

    if (voicedLevelsDb.length < 5) return null;
    voicedLevelsDb.sort();
    final p25 = voicedLevelsDb[(voicedLevelsDb.length * 0.25).floor()];
    final p90 = voicedLevelsDb[
        math.min(voicedLevelsDb.length - 1, (voicedLevelsDb.length * 0.90).floor())];
    final dynamicRange = math.max(0.0, p90 - p25);

    final activeFrames = lastVoiced - firstVoiced + 1;
    final speechRatio = (voicedCount / activeFrames).clamp(0.0, 1.0);
    final durationSeconds = totalSamples / sampleRate;

    return LocalVoiceObservation(
      durationSeconds: durationSeconds,
      pauseCount: pauseCount,
      longSilenceCount: longSilenceCount,
      speechRatio: speechRatio,
      dynamicRangeDb: dynamicRange,
      expectedCues: expectedCues,
    );
  }
}
