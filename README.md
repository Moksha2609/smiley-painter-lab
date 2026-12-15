# Smiley Painter

A solo Flutter drawing lab for In-Class Activity 06. Explore how a
`CustomPainter` turns mood and face settings into responsive canvas drawings.

## Run

Install Flutter and the Android SDK, then connect an Android device or start an
emulator.

```sh
flutter pub get
flutter devices
flutter run
```

## Explore

- Drag Mood to change the expression and automatic face color.
- Choose Classic, Sleepy, or Surprised, or tap the drawing to cycle faces.
- Long-press the drawing to randomize mood and color.
- Adjust eye size and spacing, toggle blush and accessories, and use Undo to
  restore the previous configuration.
- Choose a color preset or select Auto to follow the mood.

## Verify and build

```sh
flutter analyze
flutter test
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.
The generated Android project uses the Flutter template's debug signing key for
local installation. Configure a private release key before distributing a
production app.

See [critical thinking](docs/critical_thinking.md) for the geometry and repaint
analysis, and [device evidence](docs/device_testing.md) for testing details.
