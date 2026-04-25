class HairJourneyResult {
  const HairJourneyResult({
    required this.sessionId,
    required this.originalImageUrl,
    required this.finalResultUrl,
    required this.stages,
    required this.totalProcessingTimeMs,
    required this.viewType,
  });

  final String sessionId;
  final String originalImageUrl;
  final String finalResultUrl;
  final List<HairJourneyStage> stages;
  final double totalProcessingTimeMs;
  final String viewType;

  factory HairJourneyResult.fromJson(Map<String, dynamic> json) {
    final result = json['result'] as Map<String, dynamic>?;
    if (result == null) {
      throw StateError('Missing result payload');
    }

    final iterations = (result['iterations'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();

    return HairJourneyResult(
      sessionId: (json['session_id'] ?? result['session_id'] ?? '').toString(),
      originalImageUrl: (result['original_image_url'] ?? '').toString(),
      finalResultUrl: (result['final_result_url'] ?? '').toString(),
      stages: iterations.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        return HairJourneyStage.fromJson(
          item,
          fallbackLabel: _fallbackLabel(index),
        );
      }).toList(),
      totalProcessingTimeMs: (result['total_processing_time_ms'] ??
              json['processing_time_ms'] ??
              0)
          .toDouble(),
      viewType: (result['view_type'] ?? 'front').toString(),
    );
  }

  HairJourneyResult withFourMonthTimeline() {
    final monthStages =
        stages.where((stage) => stage.monthNumber >= 1).toList();
    final selected = monthStages.take(4).toList();
    return HairJourneyResult(
      sessionId: sessionId,
      originalImageUrl: originalImageUrl,
      finalResultUrl: finalResultUrl,
      stages: selected,
      totalProcessingTimeMs: totalProcessingTimeMs,
      viewType: viewType,
    );
  }

  static String _fallbackLabel(int index) {
    switch (index) {
      case 0:
        return '15 Days';
      case 1:
        return 'Month 1';
      case 2:
        return 'Month 2';
      case 3:
        return 'Month 3';
      case 4:
        return 'Month 4';
      case 5:
        return 'Month 5';
      case 6:
        return 'Month 6';
      default:
        return 'Stage ${index + 1}';
    }
  }
}

class HairJourneyStage {
  const HairJourneyStage({
    required this.iterationNumber,
    required this.imageUrl,
    required this.processingTimeMs,
    required this.timestamp,
    required this.label,
    required this.monthNumber,
  });

  final int iterationNumber;
  final String imageUrl;
  final double processingTimeMs;
  final DateTime timestamp;
  final String label;
  final int monthNumber;

  factory HairJourneyStage.fromJson(
    Map<String, dynamic> json, {
    required String fallbackLabel,
  }) {
    final label = fallbackLabel;
    return HairJourneyStage(
      iterationNumber: (json['iteration_number'] ?? 0) as int,
      imageUrl: (json['image_url'] ?? '').toString(),
      processingTimeMs: (json['processing_time_ms'] ?? 0).toDouble(),
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()) ??
          DateTime.now(),
      label: label,
      monthNumber: _parseMonthNumber(label),
    );
  }

  static int _parseMonthNumber(String label) {
    final normalized = label.toLowerCase();
    if (normalized.contains('month 1')) return 1;
    if (normalized.contains('month 2')) return 2;
    if (normalized.contains('month 3')) return 3;
    if (normalized.contains('month 4')) return 4;
    if (normalized.contains('month 5')) return 5;
    if (normalized.contains('month 6')) return 6;
    return 0;
  }
}
