import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_delivery_app/core/models/food_model.dart';
import 'package:food_delivery_app/core/models/product_model.dart' hide FoodModel;
import 'package:food_delivery_app/core/provider/cart_provider.dart';
import 'package:food_delivery_app/core/provider/favorite_provider.dart';
import 'package:food_delivery_app/pages/screen/onboarding_screen.dart';
import 'package:food_delivery_app/service/snack_bar.dart';
import 'package:readmore/readmore.dart';

class FoodDetailScreen extends ConsumerStatefulWidget {
  final FoodModel product;
  const FoodDetailScreen({super.key, required this.product});
  @override
  ConsumerState<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends ConsumerState<FoodDetailScreen> {
  int quantity = 1;
  bool isFavorite = false;

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;


    return Scaffold(
    appBar: appbarParts(context),
    extendBodyBehindAppBar: true,


      body: Stack(
        alignment: AlignmentDirectional.bottomCenter,
        children: [
          Container(
            width: size.width,
            height:size.height,
            color: imageBackground2,
            child: Image.asset(
              "assets/food_delivery/food_pattern.png",
              repeat: ImageRepeat.repeatY,
              color: imageBackground2,
              ),
          ),

        Container(
          width: size.width,
          height: size.height * 0.75,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
        ),

        Container(
          width: size.width,
          height: size.height,
          padding: EdgeInsets.symmetric(horizontal: 25),
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(height: 90),
                Center(
                  child: Hero(
                    tag: widget.product.imageCard,

                  
                  child: Stack(
                     children: [
                          Image.network(
                      widget.product.imageDetail,
                      height: 320,
                      fit: BoxFit.fill,
                      ),
                          Positioned(
                            top: 40, 
                            right: 25,
                            child: Consumer(
                              builder: (context, ref, _) {
                                final provider = ref.watch(favoriteProvider);
                                final isFav = provider.isExist(widget.product.name);

                                return GestureDetector(
                                  onTap: () {
                                    ref.read(favoriteProvider).toggleFavorite(widget.product.name);
                                    //SnackBar Added
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          isFav
                                              ? "${widget.product.name} removed from favorites ❌"
                                              : "${widget.product.name} added to favorites 🔥",
                                        ),
                                        duration: Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                  child: CircleAvatar(
                                    radius: 20,
                                    backgroundColor: isFav ? Colors.red[100] : Colors.white,
                                    child: Icon(
                                      isFav ? Icons.favorite : Icons.favorite_border,
                                      color: Colors.red,
                                      size: 22,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                SizedBox(height: 30),
                Center(
                  child: Container(
                    height: 45,
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(30),
                    ),

                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () => setState(() {
                            if (quantity > 1) quantity--;
                             }),
                            child: Icon(
                              Icons.remove, 
                              color: Colors.white,
                              ),
                          ),
                           SizedBox(width: 15),
                          Text(
                            quantity.toString(), 
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),

                          SizedBox(width: 15),

                          GestureDetector(
                            onTap: () => setState(() {
                              quantity++;
                             }),
                            child: Icon(
                              Icons.add, 
                              color: Colors.white,
                              ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.product.name,
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          widget.product.specialItems,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w300,
                            color: Colors.black,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),

                    RichText(
                      text: TextSpan(
                        style: TextStyle(fontWeight: FontWeight.bold),
                        children: [
                          TextSpan(
                            text: "\$",
                            style: TextStyle(color: Colors.red, fontSize: 14),
                          ),

                          TextSpan(
                            text: "${widget.product.price}",
                            style: TextStyle(
                              fontSize: 30,
                              color: Colors.black,
                              ),
                          ),
                        ],
                      ),
                      ),
                  ],
                ),

                SizedBox(height: 35),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      foodInfo(
                        "assets/food_delivery/icon/star.png", 
                        widget.product.rate.toString(),
                        ),

                        foodInfo(
                        "assets/food_delivery/icon/fire.png", 
                        "${widget.product.rate.toString()} Kcal",
                        ),

                        foodInfo(
                        "assets/food_delivery/icon/time.png", 
                        "${widget.product.rate.toString()} Min",
                       ),
                    ],
                  ),

                  SizedBox(height: 25),
                  ReadMoreText(
                    desc,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w300,
                      height: 1.5,
                      color: Colors.black,
                    ),
                    trimLength: 110,
                    trimCollapsedText: "Read More!",
                    trimExpandedText: "Read Less!",
                    colorClickableText: Colors.red,
                    moreStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  SizedBox(height:100 ),
              ],
            ),
          ),
        ),
        ],
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
        }, 
        elevation: 0,
        backgroundColor: Colors.transparent,
        label: MaterialButton(
          onPressed: () async {
            await ref
            .read(cartProvider)
            .addCart(widget.product.name, widget.product.toMap(), quantity);
            showSnackBar(context, "${widget.product.name} added to cart!", Colors.green);
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(40),
          ),
          height: 65,
          color: Colors.red,
          minWidth: 350,
          child: Text(
            "Add to Cart",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              letterSpacing: 1.3,
            ),
          ),
        ),
        ),
    );
  }
    //2nd Helper method
  Row foodInfo( image,  value) {
    return Row(
      children: [
        Image.asset(image, width: 25),
         SizedBox(width: 10),
        Text(
          value,
          style:  TextStyle(fontWeight: FontWeight.w500, color: Colors.black),
        ),
      ],
    );
  }

  AppBar appbarParts(BuildContext context) {
    return AppBar(
    backgroundColor: Colors.transparent,
    leadingWidth: 80,
    forceMaterialTransparency: true,
    actions: [

          SizedBox(width: 27),  
      GestureDetector(
        onTap: () {
          Navigator.pop(context);
        },
        child: Container(
          height: 40,
          width: 40,
          padding: EdgeInsets.all(7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
          ),
        
          child: Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 18,
          ),
        ),
      ),

      Spacer(),
      Container(
        height: 40,
        width: 40,
        padding: EdgeInsets.all(7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.white,
        ),

        child: Icon(
          Icons.more_horiz_rounded,
          color: Colors.black,
          size: 18,
        ),
      ),
      SizedBox(width: 27),
    ],
    
  );
  }
 }