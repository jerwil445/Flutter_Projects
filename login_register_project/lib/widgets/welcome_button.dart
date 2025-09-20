import 'package:flutter/material.dart';

class WelcomeButton extends StatelessWidget {
  const WelcomeButton({
    super.key,
    this.textColor,
    this.color,
    this.buttonText,
    this.ontop,
  });
  final String? buttonText;
  final Widget? ontop;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (e) => ontop!));
        // handle tap action here
      },
      child: Container(
        height: 70,

        decoration: BoxDecoration(
          color: color!,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(30)),
        ),
        child: Center(
          // centers horizontally + vertically
          child: Text(
            buttonText!,
            style: TextStyle(
              color: textColor!,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
