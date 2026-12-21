class Review {
  const Review({
    required this.id,
    required this.groundId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.bookingId,
  });

  final String id;
  final String groundId;
  final String userId;
  final String userName;
  final String? bookingId;
  final int rating;
  final String comment;
  final DateTime createdAt;
}
