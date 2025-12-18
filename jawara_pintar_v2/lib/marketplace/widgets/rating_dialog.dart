import 'package:flutter/material.dart';
import '../../models/produk.dart';
import '../../models/rating.dart';
import '../../services/rating_service.dart';
import '../../services/toast_service.dart';

class RatingDialog extends StatefulWidget {
  final Produk produk;
  final String reviewerNik;
  final VoidCallback? onSuccess;

  const RatingDialog({
    Key? key,
    required this.produk,
    required this.reviewerNik,
    this.onSuccess,
  }) : super(key: key);

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  int _rating = 0;
  late TextEditingController _reviewController;
  bool _isSubmitting = false;
  final RatingService _ratingService = RatingService();

  @override
  void initState() {
    super.initState();
    _reviewController = TextEditingController();
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _submitRating() async {
    if (_rating == 0) {
      ToastService.showWarning(context, "Silakan pilih rating terlebih dahulu");
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final rating = Rating(
        productId: widget.produk.id,
        reviewerNik: widget.reviewerNik,
        rating: _rating,
        komentar: _reviewController.text.trim().isEmpty
            ? null
            : _reviewController.text.trim(),
      );

      final success = await _ratingService.addRating(rating);

      if (success && mounted) {
        ToastService.showSuccess(context, "Rating berhasil disimpan");
        widget.onSuccess?.call();
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ToastService.showError(context, "Gagal menyimpan rating: $e");
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Berikan Rating"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.produk.namaProduk,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            const Text("Berapa bintang rating Anda?"),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (index) => GestureDetector(
                  onTap: () => setState(() => _rating = index + 1),
                  child: Icon(
                    Icons.star,
                    size: 40,
                    color: index < _rating ? Colors.amber : Colors.grey[300],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _reviewController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Tulis ulasan Anda (opsional)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text("Lewati"),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submitRating,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
          child: _isSubmitting
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                )
              : const Text(
                  "Kirim Rating",
                  style: TextStyle(color: Colors.white),
                ),
        ),
      ],
    );
  }
}
