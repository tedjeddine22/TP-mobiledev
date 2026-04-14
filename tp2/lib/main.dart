import 'dart:math';

import 'package:flutter/material.dart';

/*void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Image Gallery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: const MyHomePage(title: 'Image Gallery'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({Key? key, required this.title}): super(key: key);
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _deg = 0;
  final _image = 'images/bale.png';

  void _rotateImage() {
    _deg += 45;
    setState(() {
      if (_deg == 360) {
        _deg = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final angle = _deg * pi / 180;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('Images : \n\n\n\n'),
            Transform.rotate(angle: angle, child: Image.asset(_image)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _rotateImage,
        tooltip: 'Rotate',
        child: const Text('Rotate'),
      ),
    );
  }
}*/

void main() async {
runApp(
      MaterialApp(
          debugShowCheckedModeBanner: false,
          initialRoute: 'first',
          routes: {
            'first': (context) => FirstScreen(),
            'second': (context) => SecondScreen(),
          }
      )
  );
}

class FirstScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            title: Text("First Screen")
        ),
        body: Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, 'second');
              },
              child: Text('Next'),
            )
        )
    );
  }
}

class SecondScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            title: Text("Second Screen")
        ),
        body: Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Go Back'),
            )
        )
    );
  }
}