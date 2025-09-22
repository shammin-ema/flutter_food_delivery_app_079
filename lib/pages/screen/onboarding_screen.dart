//Final 2 
import 'package:flutter/material.dart';
import 'package:food_delivery_app/core/models/on_boarding_model.dart';
import 'package:food_delivery_app/pages/auth/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color imageBackground2 = Color(0xFFEFEFEF);

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int currentPage = 0;
  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("onboarding_seen", true);
  }


  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: size.height,
            width: size.width,
            color: const Color.fromARGB(171, 236, 221, 144),
            child: Image.asset(
              "assets/food_delivery/food_pattern.png",
              color: const Color.fromARGB(204, 216, 203, 161),
              colorBlendMode: BlendMode.srcATop,
              repeat: ImageRepeat.repeatY,
              fit: BoxFit.cover,
            ),
          ),

          // chef image
          Positioned(
            top: 0,
            left: 0,
            right: 0,
             bottom: size.height * 0.42,
            child: Image.asset(
              "assets/food_delivery/chef.png",
              width: size.width * 0.9,
              height: size.height * 0.55,
              fit: BoxFit.contain,
            ),
          ),

          // decorative images
          Positioned(
            top: 120,
            right: 50,
            child: Image.asset("assets/food_delivery/leaf.png", width: 60),
          ),
          Positioned(
            top: 300,
            right: 40,
            child: Image.asset("assets/food_delivery/chili.png", width: 60),
          ),
          Positioned(
            top: 220,
            left: 20,
            child: Image.asset("assets/food_delivery/ginger.png", width: 60),
          ),

          // bottom section
          Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: 0.42, // responsive bottom height
              child: ClipPath(
                clipper: CustomClip(),
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                  
                   child: SingleChildScrollView(  
                    child: Column(
                      mainAxisSize: MainAxisSize.min,  
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // PageView
                        SizedBox(
                          height: 150, 
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: onBoardingData.length,
                            onPageChanged: (value) {
                              setState(() {
                                currentPage = value;
                              });
                            },
                            itemBuilder: (context, index) {
                              return Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  RichText(
                                    textAlign: TextAlign.center,
                                    text: TextSpan(
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: "${onBoardingData[index]['title']!} ",
                                          style: const TextStyle(color: Colors.black),
                                        ),
                                        TextSpan(
                                          text: onBoardingData[index]['subtitle']!,
                                          style: const TextStyle(color: Colors.red),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 15),
                                  Text(
                                    onBoardingData[index]["description"]!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w300,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                    const SizedBox(height: 10),

                    // dot indicators
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        onBoardingData.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: currentPage == index ? 20 : 10,
                          height: 10,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            color: currentPage == index
                                ? Colors.orangeAccent
                                : Colors.grey[300],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                      SizedBox(height: 10),

                    // Arrow buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios),
                          onPressed: () {
                            _pageController.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward_ios),
                          onPressed: () {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },
                        ),
                      ],
                    ),

                    SizedBox(height: 10),

                    // Get Started button
                    MaterialButton(
                      onPressed: ()  async {

                         await _completeOnboarding(); //Set flag

                        Navigator.pushReplacement(
                          context, 
                          MaterialPageRoute(
                           builder: (context)=>LoginScreen(),
                        ),
                        );           
                      },
                      color: Colors.red,
                      height: 50,
                      minWidth: 200,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text(
                        "Get Started!",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ),
          ),
        ],
      ),
    );
  }
}

class CustomClip extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    path.lineTo(0, 30);
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, 30);
    path.quadraticBezierTo(size.width / 2, -30, 0, 30);

    return path;
  }

  @override
  bool shouldReclip(CustomClip oldClipper) => false;
}
