
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_delivery_app/core/models/food_model.dart';
import 'package:food_delivery_app/core/provider/cart_provider.dart';
import 'package:food_delivery_app/core/provider/favorite_provider.dart';
import 'package:food_delivery_app/pages/screen/food_detail_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductsItemsDisplay extends ConsumerWidget {
  final FoodModel foodModel;
  const ProductsItemsDisplay({super.key, required this.foodModel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = ref.watch(favoriteProvider);
    Size size = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 800),
            pageBuilder: (_, __, ___) =>
                FoodDetailScreen(product: foodModel),
          ),
        );
      },
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Background card
          Positioned(
            bottom: 35,
            child: Container(
              height: 250,
              width: size.width * 0.5,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(10),
                    spreadRadius: 10,
                    blurRadius: 20,
                  ),
                ],
              ),
            ),
          ),

          // Favorite icon
          Positioned(
            top: 10,
            right: 10,
            child: GestureDetector(
              onTap: () {
                final userId =
                    Supabase.instance.client.auth.currentUser?.id;
                if (userId != null) {
                  ref
                      .read(favoriteProvider)
                      .toggleFavorite(foodModel.name);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        provider.isExist(foodModel.name)
                            ? "${foodModel.name} added to Favorites 🔥"
                            : "${foodModel.name} removed from Favorites ❌",
                      ),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                }
              },
              child: CircleAvatar(
                radius: 15,
                backgroundColor: provider.isExist(foodModel.name)
                    ? Colors.red[100]
                    : Colors.transparent,
                child: provider.isExist(foodModel.name)
                    ? Image.asset(
                        "assets/food_delivery/icon/fire.png",
                        height: 22,
                      )
                    : const Icon(
                        Icons.local_fire_department,
                        color: Colors.red,
                        size: 22,
                      ),
              ),
            ),
          ),

          // Food content
          Container(
            width: size.width * 0.5,
            height: 250, // 🔥 Fixed height
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Hero(
                    tag: foodModel.imageCard,
                    child: Image.network(
                      foodModel.imageCard,
                      height: 90,
                      width: 120,
                      fit: BoxFit.fill,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.image, size: 40),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    child: Text(
                      foodModel.name,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Text(
                    foodModel.specialItems,
                    style: const TextStyle(
                      height: 0.1,
                      letterSpacing: 0.5,
                      fontSize: 15,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star,
                          size: 16, color: Colors.amber),
                      const SizedBox(width: 3),
                      Text(
                        foodModel.rate.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        foodModel.category,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                          fontWeight: FontWeight.bold),
                      children: [
                        const TextSpan(
                          text: "\$",
                          style:
                              TextStyle(fontSize: 14, color: Colors.red),
                        ),
                        TextSpan(
                          text: "${foodModel.price}",
                          style: const TextStyle(
                              fontSize: 22, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(cartProvider).addCart(
                        foodModel.name,
                        {
                          "name": foodModel.name,
                          "price": foodModel.price,
                          "imageCard": foodModel.imageCard,
                          "category": foodModel.category,
                          "rate": foodModel.rate,
                          "kcal": foodModel.kcal,
                          "time": foodModel.time,
                          "description": foodModel.description,
                        },
                        1,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              '${foodModel.name} added to cart'),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text("Add to Cart"),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
