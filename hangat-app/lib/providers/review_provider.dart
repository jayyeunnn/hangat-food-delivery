import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReviewData {
  const ReviewData({required this.rating, this.comment});
  final int rating;
  final String? comment;
}

/// Review per order (in-memory, mode portofolio). Key = orderId.
class ReviewsNotifier extends StateNotifier<Map<String, ReviewData>> {
  ReviewsNotifier() : super(const {});

  void submit(String orderId, int rating, String? comment) {
    state = {...state, orderId: ReviewData(rating: rating, comment: comment)};
  }

  ReviewData? forOrder(String orderId) => state[orderId];
  bool hasReviewed(String orderId) => state.containsKey(orderId);
}

final reviewsProvider =
    StateNotifierProvider<ReviewsNotifier, Map<String, ReviewData>>((ref) => ReviewsNotifier());
