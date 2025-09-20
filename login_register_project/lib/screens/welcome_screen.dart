import 'package:flutter/material.dart';
import 'package:login_register_project/screens/signin_screen.dart';
import 'package:login_register_project/screens/signup_screen.dart';
import 'package:login_register_project/widgets/customer_scaffold.dart';
import 'package:login_register_project/widgets/welcome_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      title: 'Welcome',
      body: Center(
        child: Column(
          children: [
            Flexible(
              flex: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: 40.0,
                ),
                child: Center(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: 'Welcome Back\n',
                          style: TextStyle(
                            fontSize: 40,
                            color: Color.fromARGB(255, 255, 255, 255),
                          ),
                        ),
                        WidgetSpan(child: SizedBox(height: 50)),
                        TextSpan(
                          text:
                              'Enter personal details and start journey with us',
                          style: TextStyle(
                            fontSize: 20,
                            color: Color.fromARGB(255, 255, 255, 255),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Flexible(
              flex: 1,
              child: Align(
                alignment: Alignment.bottomRight,
                child: Row(
                  children: [
                    Expanded(
                      child: WelcomeButton(
                        buttonText: 'Sign in',
                        ontop: SignInScreen(),
                        color: Colors.transparent,
                        textColor: Colors.white, // ✅ fixed
                      ),
                    ),
                    Expanded(
                      child: WelcomeButton(
                        buttonText: 'Sign up',
                        ontop: SignUpScreen(),
                        color: Colors.white,
                        textColor: Color.fromARGB(255, 0, 0, 0),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
