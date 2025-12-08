import 'package:flutter/material.dart';
import 'package:arc_glass/arc_glass.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arc Glass Viewer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Arc Glass Viewer'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final ValueNotifier<ViewContext> viewContext = ValueNotifier(
    ViewContext(canvasCenter: Offset(0, 0), scale: 1),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: SizedBox.expand(
        child: ClipRRect(
          child: Container(
            color: Colors.black,
            child: ArcGlassViewer(
              viewContext: viewContext,
              bgColor: Colors.black,
              maxDistance: 15,
              detectionRange: [2, 13],
              arcTotalAngle: 100,
              arcSectionCount: 16,
              distanceInfos: List.generate(
                16,
                (index) => DistanceInfo(
                  distance: index.toDouble(),
                  isDetectA: index % 2 == 0,
                  isDetectB: index % 2 == 1,
                ),
              ),
              detectionRangeA: List.generate(
                16,
                (index) => DetectionRange(startDistance: 2.0, endDistance: 3.0),
              ),
              detectionRangeB: List.generate(
                16,
                (index) => DetectionRange(startDistance: 5.0, endDistance: 7.0),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
