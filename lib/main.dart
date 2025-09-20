import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Graduate Flutter Task',
      theme: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: CounterScreen(onToggleTheme: _toggleTheme),
    );
  }
}

class CounterScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;

  CounterScreen({required this.onToggleTheme});

  @override
  _CounterScreenState createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen>
    with SingleTickerProviderStateMixin {
  int _counter = 0;
  bool _isImage1 = true;
  late SharedPreferences _prefs;

  // Animation controller for fade transition
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _loadState();

    _controller =
        AnimationController(vsync: this, duration: Duration(milliseconds: 600));
    _animation =
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  Future<void> _loadState() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      _counter = _prefs.getInt('counter') ?? 0;
      _isImage1 = _prefs.getBool('isImage1') ?? true;
    });
  }

  Future<void> _saveState() async {
    await _prefs.setInt('counter', _counter);
    await _prefs.setBool('isImage1', _isImage1);
  }

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
    _saveState();
  }

  void _toggleImage() {
    setState(() {
      _isImage1 = !_isImage1;
    });
    _controller.forward(from: 0); // start animation
    _saveState();
  }

  void _resetApp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Confirm Reset"),
        content: Text("Are you sure you want to reset the app?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Cancel")),
          TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                setState(() {
                  _counter = 0;
                  _isImage1 = true;
                });
                await _prefs.clear(); // clear all saved state
              },
              child: Text("Reset")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Graduate Flutter Task")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Counter Display
            Text(
              'Counter Value:',
              style: TextStyle(fontSize: 22),
            ),
            Text(
              '$_counter',
              style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 20),

            // Image Toggle with Animation
            FadeTransition(
              opacity: _animation,
              child: Image.asset(
                _isImage1 ? 'assets/image1.jpg' : 'assets/image2.jpg',
                height: 200,
                width: 200,
              ),
            ),

            SizedBox(height: 30),

            // Buttons
            ElevatedButton(
              onPressed: _incrementCounter,
              child: Text("Increment"),
            ),
            ElevatedButton(
              onPressed: _toggleImage,
              child: Text("Toggle Image"),
            ),
            ElevatedButton(
              onPressed: widget.onToggleTheme,
              child: Text("Toggle Theme"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: _resetApp,
              child: Text("Reset"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
