import 'package:flutter/material.dart';

class ResponsiveVerticalSpace extends StatelessWidget {
  final double height;
  const ResponsiveVerticalSpace(this.height, {super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return SizedBox(height: screenHeight * height);
  }
}

class ResponsiveInputContainer extends StatelessWidget {
  final Widget child;
  final double horizontalPadding;
  final double verticalPadding;

  const ResponsiveInputContainer({
    super.key,
    required this.child,
    this.horizontalPadding = 0.04, 
    this.verticalPadding = 0.015, 
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * horizontalPadding,
        vertical: screenHeight * verticalPadding,
      ),
      margin: EdgeInsets.symmetric(vertical: screenHeight * 0.008),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class ResponsiveButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final double heightFactor;
  final double fontSizeFactor;

  const ResponsiveButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.heightFactor = 0.065,
    this.fontSizeFactor = 0.045,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      height: screenHeight * heightFactor,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: TextStyle(fontSize: screenWidth * fontSizeFactor),
        ),
      ),
    );
  }
}
