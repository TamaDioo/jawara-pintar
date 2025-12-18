import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/produk.dart';
import '../services/marketplace_service.dart';

class ProdukProvider with ChangeNotifier {
  final MarketplaceService _service = MarketplaceService();

  List<Produk> _produkList = [];
  List<Produk> _filteredProdukList = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _activeCategory = "Semua";
  String? _lastDetectedKeyword;

  List<Produk> get produkList =>
      _activeCategory == "Semua" ? _produkList : _filteredProdukList;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get activeCategory => _activeCategory;
  String? get lastDetectedKeyword => _lastDetectedKeyword;

  Future<void> loadProduk() async {
    _setLoading(true);
    try {
      final data = await _service.getProduk();
      _produkList = data.map((e) => Produk.fromMap(e)).toList();
      _lastDetectedKeyword = null;
      _applyLocalFilter();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // Load produk dengan filter owner (untuk halaman manajemen produk)
  // Admin tetap bisa melihat semua produk
  Future<void> loadProdukByOwner() async {
    _setLoading(true);
    try {
      final data = await _service.getProduk();
      List<Produk> allProduk = data.map((e) => Produk.fromMap(e)).toList();

      // Filter berdasarkan role dan NIK user
      _produkList = await _filterByUserRole(allProduk);
      _lastDetectedKeyword = null;
      _applyLocalFilter();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> tambahProduk(
    Map<String, dynamic> data, {
    File? imageFile,
  }) async {
    _setLoading(true);
    _errorMessage = null; // Reset error lama
    try {
      await _service.tambahProduk(data, imageFile);
      await loadProduk();
      return true;
    } catch (e) {
      // Hilangkan teks "Exception:" agar pesan lebih bersih di UI
      _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateProduk(
    int id,
    Map<String, dynamic> data, {
    File? imageFile,
  }) async {
    _setLoading(true);
    try {
      await _service.updateProduk(id, data, imageFile);
      await loadProduk();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteProduk(int id) async {
    _setLoading(true);
    try {
      await _service.deleteProduk(id);
      await loadProduk();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<void> searchProduk(String query) async {
    if (query.trim().isEmpty) {
      await loadProduk();
      return;
    }

    _setLoading(true);
    try {
      final data = await _service.searchProduk(query);
      _produkList = data.map((e) => Produk.fromMap(e)).toList();
      _applyLocalFilter();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> searchProdukByImage(File image) async {
    _setLoading(true);
    try {
      final keyword = await _service.searchProdukByImage(image);

      if (keyword == null || keyword.isEmpty) {
        _errorMessage = "Motif batik tidak dapat dikenali";
        return;
      }

      _lastDetectedKeyword = keyword;

      final data = await _service.searchProduk(keyword);

      _produkList = data.map((e) => Produk.fromMap(e)).toList();
      _applyLocalFilter();
    } catch (e) {
      _errorMessage = "Gagal memproses gambar: $e";
    } finally {
      _setLoading(false);
    }
  }

  void filterByCategory(String category) {
    _activeCategory = category;
    _applyLocalFilter();
    notifyListeners();
  }

  void _applyLocalFilter() {
    if (_activeCategory == "Semua") {
      _filteredProdukList = _produkList;
    } else {
      _filteredProdukList = _produkList
          .where(
            (p) => p.kategori.toLowerCase() == _activeCategory.toLowerCase(),
          )
          .toList();
    }
  }

  void _setLoading(bool val) {
    _isLoading = val;
    if (val) _errorMessage = null;
    notifyListeners();
  }

  // Filter produk berdasarkan role user (untuk halaman manajemen produk)
  Future<List<Produk>> _filterByUserRole(List<Produk> produkList) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) {
        return []; // User belum login
      }

      // Cek role user dari database
      final response = await Supabase.instance.client
          .from('warga')
          .select('role')
          .eq('user_id', user.id)
          .maybeSingle();

      final String? userRole = response?['role'] as String?;

      // Admin bisa melihat semua produk
      if (userRole == 'admin') {
        return produkList;
      }

      // User biasa hanya melihat produk mereka sendiri
      final userNik = user.userMetadata?['nik']?.toString();

      if (userNik == null || userNik.isEmpty) {
        _errorMessage = 'NIK tidak ditemukan. Silakan lengkapi profil Anda.';
        return [];
      }

      // Filter produk berdasarkan seller_nik
      return produkList.where((produk) => produk.sellerNik == userNik).toList();
    } catch (e) {
      debugPrint('Error filtering by user role: $e');
      return produkList; // Jika error, tampilkan semua (fallback)
    }
  }
}
