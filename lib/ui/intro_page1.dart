import 'package:flutter/material.dart';

class IntroPage1 extends StatelessWidget {
  const IntroPage1({super.key});

  @override
  Widget build(BuildContext context) {
    // return Container(
    //   color: Colors.purpleAccent,
    //   child: Center(child: Text('Page 1')),
    // );
    return Scaffold(
      backgroundColor: Colors.purple[100],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: 70,),
                Center(
                  child: Image.asset(
                    "assets/on-boarding/Welcome.png",
                    fit: BoxFit.contain,
                  ),
                ),

              const SizedBox(height: 25),

              // Title
              const Text(
                "Welcome On-Boarding",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              // Subtitle
              const Text(
                "Search and choose the services you like."
                "Explore the services you like and place the orders.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
