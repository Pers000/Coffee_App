import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color color;
  final Color textColor;
  final EdgeInsetsGeometry? padding; // New parameter for padding
  final Size? minSize; // New parameter for minimum size

  const CustomButton({
    required this.text,
    required this.onPressed,
    this.color = const Color(0xFF6F4E37), // Coffee brown
    this.textColor = Colors.white,
    this.padding,
    this.minSize,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: padding ??
            const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12), // Default padding if not provided
        minimumSize: minSize ??
            const Size(100, 40), // Default minimum size if not provided
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}
