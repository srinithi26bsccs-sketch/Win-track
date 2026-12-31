enum EvidenceReviewStatus {
  notReviewed('not_reviewed', 'Not reviewed'),
  reviewed('reviewed', 'Reviewed'),
  needsAttention('needs_attention', 'Needs attention');

  const EvidenceReviewStatus(this.value, this.label);

  final String value;
  final String label;

  static EvidenceReviewStatus fromValue(String? raw) {
    return EvidenceReviewStatus.values.firstWhere(
      (s) => s.value == raw,
      orElse: () => EvidenceReviewStatus.notReviewed,
    );
  }
}

/// Metadata for an uploaded evidence artifact linked to an achievement.
class EvidenceItem {
  const EvidenceItem({
    required this.id,
    required this.achievementId,
    required this.fileName,
    required this.mimeType,
    this.reviewStatus = EvidenceReviewStatus.notReviewed,
  });

  final String id;
  final String achievementId;
  final String fileName;
  final String mimeType;
  final EvidenceReviewStatus reviewStatus;

  factory EvidenceItem.fromJson(Map<String, dynamic> json) {
    return EvidenceItem(
      id: json['id'] as String,
      achievementId: json['achievementId'] as String,
      fileName: json['fileName'] as String,
      mimeType: json['mimeType'] as String,
      reviewStatus:
          EvidenceReviewStatus.fromValue(json['reviewStatus'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'achievementId': achievementId,
        'fileName': fileName,
        'mimeType': mimeType,
        'reviewStatus': reviewStatus.value,
      };
}
