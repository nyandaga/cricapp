class BlockedSession {
  const BlockedSession({
    required this.id,
    required this.groundId,
    required this.date,
    required this.reason,
    this.sessionTemplateId,
  });

  final String id;
  final String groundId;
  final DateTime date;

  /// null = the whole day is blocked.
  final String? sessionTemplateId;
  final String reason;

  bool get isWholeDay => sessionTemplateId == null;
}
