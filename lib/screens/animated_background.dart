import 'package:flutter/material.dart';
import 'dart:async';

class AnimatedBackground extends StatefulWidget {
  @override
  _AnimatedBackgroundState createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground> {
  bool isDayTime = true;

  @override
  void initState() {
    super.initState();
    _startAnimation();
  }

  void _startAnimation() {
    Timer.periodic(Duration(seconds: 5), (timer) {
      if (mounted) {
        setState(() {
          isDayTime = !isDayTime;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(seconds: 2),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDayTime
              ? [Colors.blue.shade300, Colors.yellow.shade300]
              : [Colors.deepPurple.shade900, Colors.black87],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: Duration(seconds: 2),
            top: isDayTime ? 50 : 600,
            left: isDayTime ? 100 : 200,
            child: Icon(
              Icons.wb_sunny,
              size: 80,
              color: Colors.orangeAccent,
            ),
          ),
          AnimatedPositioned(
            duration: Duration(seconds: 2),
            top: isDayTime ? 600 : 50,
            right: isDayTime ? 200 : 100,
            child: Icon(
              Icons.nightlight_round,
              size: 80,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
