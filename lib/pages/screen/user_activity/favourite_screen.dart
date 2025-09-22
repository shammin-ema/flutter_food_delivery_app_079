import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_delivery_app/core/models/food_model.dart';
import 'package:food_delivery_app/core/provider/favorite_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class FavoriteScreen extends ConsumerStatefulWidget {
  const FavoriteScreen({super.key});

  @override
  ConsumerState<FavoriteScreen> createState() => _FavoriteScreenState();
}
class _FavoriteScreenState extends ConsumerState<FavoriteScreen> {
  @override
  Widget build(BuildContext context) {
    final userId = supabase.auth.currentUser?.id;
    final provider = ref.watch(favoriteProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          "Favorites",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: userId == null
          ?  Center(
              child: Text("Please login to view favorites"),
            )
          : StreamBuilder<List<Map<String, dynamic>>>(
              stream: supabase
                  .from("favorites")
                  .stream(primaryKey: ['id'])
                  .eq("user_id", userId)
                  .map((data) => data.cast<Map<String, dynamic>>()),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return  Center(child: CircularProgressIndicator());
                }

                final favorites = snapshot.data!;
                if (favorites.isEmpty) {
                  return  Center(child: Text("No favorites yet"));
                }

                return FutureBuilder(
                  future: _fetchFavoriteItems(favorites),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final favoriteItems = snapshot.data!;
                    if (favoriteItems.isEmpty) {
                      return  Center(child: Text("No favorites yet"));
                    }

                    return ListView.builder(
                      itemCount: favoriteItems.length,
                      itemBuilder: (context, index) {
                        final FoodModel items = favoriteItems[index];

                        return Stack(
                          children: [
                            Padding(
                              padding:  EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 5,
                              ),
                              child: Container(
                                padding:  EdgeInsets.all(10),
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  
                                ),

                                child: Row(
                                  children: [
                                    Container(
                                      width: 90,
                                      height: 90,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          20
                                          ),
                                          image: DecorationImage(
                                            image: NetworkImage(
                                              items.imageCard
                                            ),
                                            fit: BoxFit.fill,
                                            ),
                                      ),
                                    ),

                                     SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(
                                                  right: 20
                                                  ),
                                            child: Text(
                                              items.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style:  TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 17,
                                              ),
                                            ),
                                          ),
                                          Text(items.category),
                                          Text(
                                            "\$${items.price}.00",
                                            style:  TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: Colors.pink,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Remove from favorites
                            Positioned(
                              top: 50,
                              right: 35,
                              child: GestureDetector(
                                onTap: () {
                                  provider.toggleFavorite(items.name);

                               //added SnackBar on delete
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          "${items.name} removed from favorites"),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                },
                                child:  Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                  size: 25,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
    );
  }

  //Fetch favorite product details from `food_product` table
  Future<List<FoodModel>> _fetchFavoriteItems(
      List<Map<String, dynamic>> favorites,
      ) async {
    final List<String> productNames= 
    favorites.map((fav) => fav['product_id'].toString()).toList();
     
    if (productNames.isEmpty) return [];

    try {
      final response = await supabase
          .from("food_product")
          .select()
          .inFilter('name', productNames);

      if (response.isEmpty) {
        return [];
      }
      return response.map<FoodModel>((data) => FoodModel.fromJson(data)).toList();
    } catch (e) {
      debugPrint('Error fetching favorite items: $e');
      return [];
    }
  }
}

