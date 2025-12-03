import 'package:flutter/material.dart';
import 'login_screen.dart';

class GetStartedScreen extends StatefulWidget {
  @override
  _GetStartedScreenState createState() => _GetStartedScreenState();
}

class _GetStartedScreenState extends State<GetStartedScreen>
    with TickerProviderStateMixin {

  late AnimationController logoController;
  late AnimationController textController;
  late AnimationController buttonController;

  late Animation<double> logoOpacity;
  late Animation<Offset> textSlide;
  late Animation<double> buttonScale;

  @override
  void initState() {
    super.initState();

    // LOGO ANIMATION
    logoController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1200),
    );

    logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: logoController, curve: Curves.easeOut),
    );

    // TEXT ANIMATION
    textController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 900),
    );

    textSlide = Tween<Offset>(
      begin: Offset(0, 0.4),
      end: Offset(0, 0),
    ).animate(
      CurvedAnimation(parent: textController, curve: Curves.easeOut),
    );

    // BUTTON ANIMATION
    buttonController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );

    buttonScale = Tween<double>(begin: 0.7, end: 1).animate(
      CurvedAnimation(parent: buttonController, curve: Curves.elasticOut),
    );

    // Start animations in sequence
    Future.delayed(Duration(milliseconds: 300), () => logoController.forward());
    Future.delayed(Duration(milliseconds: 900), () => textController.forward());
    Future.delayed(Duration(milliseconds: 1500), () => buttonController.forward());
  }

  @override
  void dispose() {
    logoController.dispose();
    textController.dispose();
    buttonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1565C0),
              Color(0xFF0D47A1),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // LOGO ANIMATION
              FadeTransition(
                opacity: logoOpacity,
                child:Text("ताजा न्यूज़",style:TextStyle(color: Colors.white,fontSize: 55,fontWeight: FontWeight.bold),)),

              SizedBox(height: 50),

              // TEXT SLIDE ANIMATION
              SlideTransition(
                position: textSlide,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Stay Updated\nWith Tazaa News",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        height: 1.2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 15),
                    Text(
                      "Fast • Reliable • Real-Time\nLatest headlines at your fingertips",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 60),

              // BUTTON SCALE ANIMATION
              ScaleTransition(
                scale: buttonScale,
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => LoginScreen()),
                      );
                    },
                    child: Text(
                      "Get Started",
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20),

              FadeTransition(
                opacity: logoOpacity,
                child: Text(
                  "Powered by Tazaa Media",
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
