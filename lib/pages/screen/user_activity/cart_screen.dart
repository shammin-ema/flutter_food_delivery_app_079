import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_delivery_app/core/provider/cart_provider.dart';
import 'package:food_delivery_app/pages/auth/order_confirmed_splash_screen.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);

    var discountPrice = cart.totalPrice * 0.1;
    var grandTotal =
        (cart.totalPrice - discountPrice + 2.99).toStringAsFixed(2,);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
       forceMaterialTransparency: true,
        title: Text(
          "Your Cart",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: cart.items.isEmpty
          ? Center(child: Text("Your cart is empty"))
          : Column(
              children: [
                // Cart Item List
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final items = cart.items[index];

                  
                        print("🖼️ imageCard path: ${items.productData['imageCard']}");

                      return Dismissible(
                        key: Key(items.id), 
                        onDismissed: (_) => cart.removeItem(items.id),
                        background: Container(color: Colors.red),
                        child: ListTile(
                          leading:items.productData['imageCard'] != null &&
                          items.productData['imageCard'].toString().isNotEmpty
                       ? Image.asset(
                             items.productData['imageCard'],
                                 width: 60,
                                height: 60,
                               fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
            Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
                                       )

                                       : (items.productData['image_card'] != null &&
       items.productData['image_card'].toString().isNotEmpty)
        ? Image.network(
            items.productData['image_card'],
            width: 60,
            height: 60,
            fit: BoxFit.cover,
          )
                  : Icon(
                     Icons.fastfood,
                         size: 40,
                       color: Colors.grey,
                      ),
                          title: Text(
                            items.productData['name'],
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                            ),
                            subtitle: Text("\$${(items.productData['price'])}"),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: items.quantity>1?
                                  () { 

                                    cart.addCart(
                                      items.productId,
                                      items.productData,
                                      -1
                                      );
                                  }:null,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(),
                                      borderRadius: BorderRadius.horizontal(
                                        left: Radius.circular(8),
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.remove,
                                      size: 15,
                                      color: Colors.black,
                                      ),
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.symmetric(
                                      horizontal: BorderSide(),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10
                                      ),
                                      child: Text(
                                        "${items.quantity}",
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          color: Colors.black,
                                        ),
                                        ),
                                        ),
                                ),

                                 GestureDetector(
                                  onTap: () { 
                                     cart.addCart(
                                      items.productId,
                                      items.productData,
                                      1
                                     );
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(),
                                      borderRadius: BorderRadius.horizontal(
                                        right: Radius.circular(8),
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.add,
                                       color: Colors.black,
                                      size: 15,
                                     
                                      ),
                                  ),
                                ),
                              ],
                            ),
                        ),
                        );
                    },
                  ),
                ),
 
                Padding( 
                  padding:EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ListTile(
                        title: Text(
                          "Title",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                        ),
                        trailing: Text(
                          "\$${cart.totalPrice.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      ListTile(
                        title: Text(
                          "Shipping Charge!",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                        ),
                        trailing: Text(
                          "(+) \$2.99",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ListTile(
                        title:  Text(
                          "Discount",
                          style: TextStyle(
                              fontSize: 18, 
                              fontWeight: FontWeight.w500,
                              ),
                        ),
                        trailing: Text(
                          "(-) 10% = \$${discountPrice.toStringAsFixed(2)}",
                          style:  TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            ),
                        ),
                      ),
                       Divider(),
                      ListTile(
                        title: Text(
                          "GrandTotal",
                          style: TextStyle(
                              fontSize: 18, 
                              fontWeight: FontWeight.w500, color:Colors.red,
                              ),
                        ),
                        trailing: Text(
                          "\$$grandTotal",
                          style:  TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                               color: Colors.red
                               ),
                        ),
                      ),

                      const SizedBox(height: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightGreen,
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {

                             Navigator.push(
                                context,
                                  MaterialPageRoute(builder: (_) => const OrderConfirmedSplashScreen()),
                                 );
                        },
                        child: const Text(
                          "Checkout",
                          style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
