import 'package:flutter/material.dart';
import 'package:food_delivery_app/pages/screen/app_main_screen.dart';
import 'package:lottie/lottie.dart';
import 'dart:math';


class OrderConfirmedSplashScreen extends StatefulWidget {
  const OrderConfirmedSplashScreen({super.key});

  @override
  State<OrderConfirmedSplashScreen> createState() => _OrderConfirmedSplashScreenState();
}

class _OrderConfirmedSplashScreenState extends State<OrderConfirmedSplashScreen> {
  late final String _orderId;

  @override
  void initState() {
    super.initState();
    _generateOrderId();

    Future.delayed(const Duration(seconds: 4), () {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AppMainScreen()),
        (route) => false,
      );
    });
  }

  void _generateOrderId() {
    const chars = 'ABCDEF1234567890';
    final rand = Random();
    _orderId = '#${List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join()}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              SizedBox(
                height: 250,
                child: Lottie.asset("assets/lottie/order_confirmed.json"),
              ),
              const SizedBox(height: 20),
              const Text(
                "Order Confirmed!",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Order ID: $_orderId",
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),
              const CircularProgressIndicator(color: Colors.green),
              const SizedBox(height: 10),
              const Text("Redirecting...", style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}