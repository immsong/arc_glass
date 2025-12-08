# Arc Glass

A Flutter widget for visualizing distance sensor data in an arc-shaped LiDAR display.

## Features

- 📊 Arc-shaped radar visualization for distance sensors
- 🎨 Color-coded distance display (red to purple gradient)
- 🔍 Built-in zoom in/out controls
- 📐 Customizable detection ranges (A/B types)
- 🎯 Configurable section count and angle

## Installation
```yaml
dependencies:
  arc_glass: ^0.1.0
```
  
## Usage
```dart
import 'package:arc_glass/arc_glass.dart';

ArcGlassViewer(
  viewContext: viewContext,
  bgColor: Colors.black,
  maxDistance: 15,
  detectionRange: [2, 13],
  arcTotalAngle: 100,
  arcSectionCount: 16,
  distanceInfos: [...],
  detectionRangeA: [...],
  detectionRangeB: [...],
)
```

## Example

See the `/example` folder for a complete example.