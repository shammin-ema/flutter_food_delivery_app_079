
import 'package:flutter/material.dart';
void showSnackBar(BuildContext context, String message, MaterialColor green, {Color color = Colors.black}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: color,
    ),
  );
}
