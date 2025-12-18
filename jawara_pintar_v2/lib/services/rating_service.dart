import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/rating.dart';

class RatingService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Tambah rating untuk produk
  Future<bool> addRating(Rating rating) async {
    try {
      await _supabase.from('mp_reviews').insert(rating.toMap());
      return true;
    } catch (e) {
      throw Exception('Gagal menyimpan rating: $e');
    }
  }

  // Ambil rating produk
  Future<List<Rating>> getProductRatings(int productId) async {
    try {
      final response = await _supabase
          .from('mp_reviews')
          .select()
          .eq('product_id', productId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((item) => Rating.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil rating: $e');
    }
  }

  // Hitung rata-rata rating
  Future<double> getAverageRating(int productId) async {
    try {
      final response = await _supabase
          .from('mp_reviews')
          .select('rating')
          .eq('product_id', productId);

      if (response.isEmpty) return 0.0;

      final ratings = (response as List)
          .map((item) => (item as Map<String, dynamic>)['rating'] as int)
          .toList();

      final average = ratings.reduce((a, b) => a + b) / ratings.length;
      return double.parse(average.toStringAsFixed(1));
    } catch (e) {
      return 0.0;
    }
  }

  // Cek apakah user sudah rating produk
  Future<bool> hasUserRated(int productId, String reviewerNik) async {
    try {
      final response = await _supabase
          .from('mp_reviews')
          .select()
          .eq('product_id', productId)
          .eq('reviewer_nik', reviewerNik)
          .maybeSingle();

      return response != null;
    } catch (e) {
      return false;
    }
  }
}
