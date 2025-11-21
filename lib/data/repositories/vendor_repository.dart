import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:streetbite/data/models/vendor_model.dart';
import 'package:streetbite/data/models/review_model.dart';
import 'package:geolocator/geolocator.dart';

class VendorRepository {
  final SupabaseClient _supabaseClient;

  VendorRepository({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  Future<List<VendorModel>> getVendors() async {
    try {
      final data = await _supabaseClient.from('vendors').select();
      // Note: In a real app, we might want to join with reviews to get average rating
      // Or use a database view. For now, we fetch raw vendor data.
      return (data as List).map((e) => VendorModel.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load vendors: $e');
    }
  }

  // Simple radius calculation helper
  double _calculateDistance(double startLat, double startLng, double endLat, double endLng) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
  }

  Future<List<VendorModel>> getNearbyVendors(double latitude, double longitude, {double radiusInMeters = 5000}) async {
      // Supabase PostGIS extension would be better, but for simplicity and SRS constraints,
      // we can fetch all and filter, or use RPC if defined.
      // Assuming standard table for now.
      // Optimisation: We can use .rpc('nearby_vendors', params: {'lat': latitude, 'long': longitude}) if the function existed.

      // Fetching all for client side filtering (Caution: Not scalable for millions of rows)
      final vendors = await getVendors();

      List<VendorModel> nearby = [];
      for (var vendor in vendors) {
        double distance = _calculateDistance(latitude, longitude, vendor.latitude, vendor.longitude);
        if (distance <= radiusInMeters) {
          nearby.add(vendor.copyWith(distance: distance));
        }
      }

      nearby.sort((a, b) => (a.distance ?? 0).compareTo(b.distance ?? 0));
      return nearby;
  }

  Future<List<ReviewModel>> getVendorReviews(String vendorId) async {
     try {
      final data = await _supabaseClient
          .from('reviews')
          .select()
          .eq('vendor_id', vendorId)
          .order('created_at', ascending: false);
      return (data as List).map((e) => ReviewModel.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load reviews: $e');
    }
  }

  Future<void> addReview(String vendorId, int rating, String comment) async {
    final user = _supabaseClient.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    await _supabaseClient.from('reviews').insert({
      'user_id': user.id,
      'vendor_id': vendorId,
      'rating': rating,
      'comment': comment,
    });

    // Optionally update vendor average rating if not handled by DB triggers
  }

  Future<List<VendorModel>> searchVendors(String query) async {
     try {
      final data = await _supabaseClient
          .from('vendors')
          .select()
          .ilike('name', '%$query%');
      return (data as List).map((e) => VendorModel.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to search vendors: $e');
    }
  }
}
