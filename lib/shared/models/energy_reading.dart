import 'package:freezed_annotation/freezed_annotation.dart';

part 'energy_reading.freezed.dart';
part 'energy_reading.g.dart';

@freezed
class EnergyReading with _$EnergyReading {
  const factory EnergyReading({
    required String roomId,
    required double currentKw,
    required double todayKwh,
    required int deviceCount,
    required double usagePercent,     // 0.0 – 1.0
    required DateTime timestamp,
    @Default(EnergyStatus.low) EnergyStatus status,
  }) = _EnergyReading;

  factory EnergyReading.fromJson(Map<String, dynamic> json) =>
      _$EnergyReadingFromJson(json);
}

enum EnergyStatus { low, mid, high }

extension EnergyStatusX on EnergyStatus {
  bool get isCritical => this == EnergyStatus.high;
}