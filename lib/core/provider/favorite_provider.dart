import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final favoriteProvider =
    ChangeNotifierProvider<FavoriteProvider>(
      (ref) => FavoriteProvider(),
    );

class FavoriteProvider extends ChangeNotifier {
  List<String> _favoriteIds = [];
  final SupabaseClient _supabaseClient = Supabase.instance.client;

  List<String> get favorite => _favoriteIds;
  String? get userId => _supabaseClient.auth.currentUser?.id;

  FavoriteProvider() {
    loadFavorites();
  }
  void reset() {

    _favoriteIds = [];
    notifyListeners();
  }


  Future<void> toggleFavorite(String productId) async {
     final exists = _favoriteIds.contains(productId);
      if (exists) {

      _favoriteIds.remove(productId);
        notifyListeners();
         // Remove from Supabase
          try {
        await _removeFavorites(productId);
      } catch (e) {
        debugPrint("Error removing favorite: $e");
        // rollback if failed
        _favoriteIds.add(productId);
        notifyListeners();
      }

    } else {
      _favoriteIds.add(productId);
      notifyListeners();

       // Add to Supabase
      try {
        await _addFavorites(productId);
      } catch (e) {
        debugPrint("Error adding favorite: $e");
        // rollback if failed
        _favoriteIds.remove(productId);
        notifyListeners();
      }
    }
    notifyListeners();
  }
  bool isExist(String productId) 
{
    return _favoriteIds.contains(productId);
}

  /// Add to favorites (Supabase insert)
  Future<void> _addFavorites(String productId) async {
    if(userId == null) return;
    try
    {
          await _supabaseClient.from("favorites").insert({
      "user_id": userId,
      "product_id": productId,
    });
    }
    catch(e)
    {
       debugPrint("Error adding favorite: $e");
      rethrow;
    }

  }

  /// Remove from favorites (Supabase delete)
  Future<void> _removeFavorites(String productId) async {
    if(userId == null) return;
      try{
            await _supabaseClient.from("favorites").delete().match({
      "user_id": userId!,
      "product_id": productId,
    });
  }
      catch(e)
      {
      debugPrint("Error removing favorite: $e");
      rethrow;
      }
  }

  /// Load all favorites from DB
  Future<void> loadFavorites() async {
    if (userId == null) return;

    try {
      final data = await _supabaseClient
          .from("favorites")
          .select("product_id")
          .eq("user_id", userId!);

      _favoriteIds =
              (data as List).map<String>((row) => row['product_id'] as String).toList();

    } catch (e) {
      debugPrint("Error loading favorites: $e");
    }
    notifyListeners();
  }
}













