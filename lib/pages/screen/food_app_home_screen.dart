
import 'package:flutter/material.dart';
import 'package:food_delivery_app/core/models/categories_model.dart';
import 'package:food_delivery_app/core/models/food_model.dart';
import 'package:food_delivery_app/pages/screen/view_all_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:food_delivery_app/pages/screen/food_detail_screen.dart';

// Main Screen 
class FoodAppHomeScreen extends StatefulWidget {
  const FoodAppHomeScreen({super.key});

  @override
  State<FoodAppHomeScreen> createState() => _FoodAppHomeScreenState();
}

class _FoodAppHomeScreenState extends State<FoodAppHomeScreen> {
  final ScrollController _scrollController = ScrollController(); 
  late Future<List<CategoryModel>> futureCategories = fetchCategories();
  late Future<List<FoodModel>> futureFoodProducts = Future.value([]);

  List<CategoryModel> categories = [];
  String? selectedCategory;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  //  Initialize Data 
  void _initializeData() async {
    try {
      final fetchedCategories = await futureCategories;
      if (fetchedCategories.isNotEmpty) {

        setState(() {

           categories = fetchedCategories; 
          selectedCategory = categories.first.name;
          futureFoodProducts = fetchFoodProduct(selectedCategory!);
        });
      }
    } catch (error) {
      print("Initialization Error : $error");
    }
  }

Future<List<FoodModel>> fetchFoodProduct(String category) async {
  try {
    final response = await Supabase.instance.client
        .from("food_product")
        .select()
        .eq("category", category);
     return (response as List)
        .map((json) => FoodModel.fromJson(json))
        .toList();
  } catch (error) {
    print("Error fetching products: $error");
    return [];
  }
}

Future<List<CategoryModel>> fetchCategories() async {
  try {
    final response =
        await Supabase.instance.client.from("category_items").select();
        
        return (response as List)
        .map((json) => CategoryModel.fromJson(json))
        .toList();

  } catch (error) {
    print("Error fetching categories: $error");
    return [];
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: appbarParts(),
       body: SingleChildScrollView( 
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding:  EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                appBanners(),
                const SizedBox(height: 25),
                 Text(
                  "Categories",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // - Category List 
          _buildCategoryList(), 
                  SizedBox(height: 30),
           viewAll(),
              SizedBox(height: 30),
    
          SizedBox(
              height: 300, 
              child:
          _buildProductSection(),
          ),
        ],
      ),
       ),
    );
  }

  Widget _buildProductSection() {
      return FutureBuilder<List<FoodModel>>(
        future: futureFoodProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return  Center(child: CircularProgressIndicator());
          }
       
          if(snapshot.hasError)
          {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          final products = snapshot.data ?? [];
       if(products.isEmpty)
       {
        return Center(child: Text("No products found"));
       }

        return SizedBox(             
          height: 260,                
        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: true, 
          child: SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(products.length, (index) {
                return Padding(
                  padding: EdgeInsets.only(
                    left: 25,
                    right: index == products.length - 1 ? 25 : 0,
                  ),
                  child: ProductsItemsDisplay(foodModel: products[index]),
                );
              }),
            ),
            ),
          ),
        );
      },
  );
}

  Padding viewAll() {
    return Padding(
          padding: EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Popular Now!!",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: (){
                    Navigator.push(
                      context,
                       MaterialPageRoute(builder: (_) => ViewAllProductScreen()),
                       );  
                  },
                  child: Row(
                    children: [
                      Text("View All!", style: TextStyle(color: Colors.orange),),
                      SizedBox(width: 5),
                      Container(
                        padding: EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white,
                          size:10,  
                        ),
                      ),
                    ],
                    ),
                ),
            ],
          ),
       );
  }

  //  Category List Builder
  Widget _buildCategoryList() {
     return FutureBuilder(
      future: futureCategories,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return  Center(child: CircularProgressIndicator());
        }

        if ( snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return  SizedBox.shrink();
        }

        final categoriesList = snapshot.data!;

        return SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: categoriesList.length,
            itemBuilder: (context, index) {
              final category = categoriesList[index];

              return Padding(
                padding:
                    EdgeInsets.only(left: index == 0 ? 15 : 0, right: 15),
                child: GestureDetector(
                  onTap: () =>handleCategoryTap(category.name),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: selectedCategory == category.name
                          ? Colors.red
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: selectedCategory == category.name
                                ? Colors.white
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                          // child: Image.asset(
                          child: Image.network(
                            category.image,
                            width: 20,
                            height: 20,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.fastfood),
                          ),
                        ),

                        SizedBox(width:15,),
                        Text(
                          category.name,
                          style: TextStyle(
                            color: 
                            selectedCategory == category.name
                            ? Colors.white: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void handleCategoryTap(String category) {
    if (selectedCategory == category) return;
    setState(() {
      selectedCategory = category;
      futureFoodProducts = fetchFoodProduct(category);
    });
  }
  //Banner 
  Container appBanners() {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: const Color.fromARGB(248, 221, 201, 195),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.only(top: 25, right: 25, left: 25),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 SizedBox(height: 10),
                RichText(
                  text:  TextSpan(
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                    children: [
                      TextSpan(
                        text: "The Fastest In Delivery. ",
                        style: TextStyle(color: Colors.black),
                      ),
                      TextSpan(
                        text: "Food",
                        style: TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
                 SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding:
                       EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                  child:  Text(
                    "Order Now",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Image.asset("assets/food_delivery/courier.png")
        ],
      ),
    );
  }

  //AppBar
  AppBar appbarParts() {
    return AppBar(
      backgroundColor: Colors.white,
      centerTitle: true,
      actions: [
        const SizedBox(width: 25),
        Container(
          height: 45,
          width: 45,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Image.asset("assets/food_delivery/icon/dash.png"),
        ),
         Spacer(),
        Row(
          children: const [
            Icon(Icons.location_on_outlined,
                size: 18, color: Colors.redAccent),
            SizedBox(width: 5),
            Text(
              "Kathmandu, Nepal",
              style: TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 5),
            Icon(Icons.keyboard_arrow_down_rounded,
                size: 18,
                 color: Colors.orange),
          ],
        ),
         Spacer(),
        Container(
          height: 45,
          width: 45,
          padding:  EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Image.asset("assets/food_delivery/profile.png"),
        ),
         SizedBox(width: 25),
      ],
    );
  }
}

//Product Card Widget
class ProductsItemsDisplay extends StatelessWidget {
  final FoodModel foodModel;
  const ProductsItemsDisplay({super.key, required this.foodModel});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FoodDetailScreen(product: foodModel),
          ),
        );
      },
      child: Container(
        width: 130,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20), 
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.3),

              spreadRadius: 2,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                foodModel.imageCard,
                height: 60,
                width: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.fastfood, size: 50, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 10),

            // Product Name
            Text(
              foodModel.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 5),

            // Price
            Text(
              "\$${foodModel.price.toStringAsFixed(2)}",
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}




