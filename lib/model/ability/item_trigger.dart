enum ItemTriggerType {
  always,
  hpBelow,
  survivalTimeAtLeast,
  scoreAtLeast,
}

class ItemTrigger {
  const ItemTrigger({
    this.type = ItemTriggerType.always,
    this.threshold = 0,
    this.maxActivations,
  });

  factory ItemTrigger.fromJson(Map<String, dynamic>? json) {
    if (json == null) return always;
    return ItemTrigger(
      type: ItemTriggerType.values.byName(
        json['type'] as String? ?? ItemTriggerType.always.name,
      ),
      threshold: (json['threshold'] as num?)?.toDouble() ?? 0,
      maxActivations: (json['maxActivations'] as num?)?.toInt(),
    );
  }

  final ItemTriggerType type;
  final double threshold;
  final int? maxActivations;

  static const always = ItemTrigger();

  String get description {
    switch (type) {
      case ItemTriggerType.always:
        return '항상 적용';
      case ItemTriggerType.hpBelow:
        return 'HP ${(threshold * 100).round()}% 이하';
      case ItemTriggerType.survivalTimeAtLeast:
        return '${threshold.round()}초 이상 생존';
      case ItemTriggerType.scoreAtLeast:
        return '점수 ${threshold.round()} 이상';
    }
  }
}
