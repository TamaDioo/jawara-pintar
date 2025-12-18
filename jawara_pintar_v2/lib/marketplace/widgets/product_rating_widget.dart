import 'package:flutter/material.dart';
import '../../services/rating_service.dart';

class ProductRatingWidget extends StatelessWidget {
  final int productId;
  final double size;
  final bool showCount;

  const ProductRatingWidget({
    Key? key,
    required this.productId,
    this.size = 16,
    this.showCount = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ratingService = RatingService();

    return FutureBuilder<double>(
      future: ratingService.getAverageRating(productId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            height: size,
            child: Row(
              children: [
                SizedBox(
                  width: size,
                  height: size,
                  child: CircularProgressIndicator(strokeWidth: 1),
                ),
              ],
            ),
          );
        }

        final avgRating = snapshot.data ?? 0.0;
        final stars = avgRating.toStringAsFixed(1);

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Stars
            Row(
              children: List.generate(
                5,
                (index) => Icon(
                  index < avgRating.toInt()
                      ? Icons.star
                      : (index < avgRating
                            ? Icons.star_half
                            : Icons.star_outline),
                  color: Colors.amber,
                  size: size,
                ),
              ),
            ),
            const SizedBox(width: 6),
            // Rating text
            Text(
              stars,
              style: TextStyle(
                fontSize: size * 0.9,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            if (showCount)
              Text(
                '/5',
                style: TextStyle(fontSize: size * 0.8, color: Colors.grey[500]),
              ),
          ],
        );
      },
    );
  }
}
