
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_delivery_app/core/models/food_model.dart';
import 'package:food_delivery_app/core/provider/favorite_provider.dart';
import 'package:food_delivery_app/pages/screen/food_detail_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ViewAllProductScreen extends StatefulWidget {
const ViewAllProductScreen({super.key});

  @override
  State<ViewAllProductScreen> createState() => _ViewAllProductScreenState();
}

class _ViewAllProductScreenState extends State<ViewAllProductScreen> {
  final supabase = Supabase.instance.client;
  List<FoodModel> products = [];
  bool isLoading = true;

  // ScrollController added
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchFoodProduct();
  }


  @override
  void dispose() {
    _scrollController.dispose(); 
    super.dispose();
  }

  Future<void> fetchFoodProduct() async {
    try {
     final response =
     await supabase.from("food_product").select();

      final data = response as List;
      setState(() {
        products = data
            .map((json) => FoodModel.fromJson(json))
            .toList();
        isLoading = false;
      });
    } catch (error) {
      debugPrint("Error fetching Product: $error");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        backgroundColor: Colors.blue[50],
        elevation: 0,
        centerTitle: true,
        title:  Text(
          "All Products",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: isLoading
          ?  Center(child: CircularProgressIndicator())
          : products.isEmpty
              ? const Center(child: Text("No products found"))
              : Scrollbar(
                  controller: _scrollController, 
                  thumbVisibility: true, 

                  child: GridView.builder(
                    controller: _scrollController, 
                    padding:  EdgeInsets.all(10),
                    itemCount: products.length,
                    gridDelegate:
                         SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.59,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 10,
                    ),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                          context,
                          MaterialPageRoute(
                          builder: (_) =>
                          FoodDetailScreen(product: product)),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                              color: Colors.grey.withValues(),
                                blurRadius: 5,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(15),
                                      topRight: Radius.circular(15),
                                    ),
                                    child: AspectRatio(
                                      aspectRatio: 1,
                                      child: Image.network(
                                        product.imageCard,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const Icon(Icons.image,
                                                    size: 40),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.orange,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.local_fire_department,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                               top: 8,
                             left: 8,
                            child: Consumer(
                           builder: (context, ref, _) {
                              final provider = ref.watch(favoriteProvider);
          final isFav = provider.isExist(product.name);
          return GestureDetector(
            onTap: () {
              ref.read(favoriteProvider).toggleFavorite(product.name);
            },
            child: CircleAvatar(
              radius: 15,
              backgroundColor: isFav ? Colors.red[100] : Colors.white,
              child: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: Colors.red,
                size: 18,
              ),
            ),
          );
        },
      ),
    ),
   ],
 ),

  const SizedBox(height: 6),
       Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 8.0),
                 child: Text(
                   product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                            maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              ),
                              ),
                              const SizedBox(height: 2),
                              Padding(
                                padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  product.specialItems,
                                  style: const TextStyle(
                                  fontSize: 11, color: Colors.grey),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Spacer(),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 6),
                                child: Text(
                                  "\$${product.price.toStringAsFixed(2)}",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}





