# Device testing

## Pixel 7 Android emulator

The app ran on the Pixel 7 AVD in portrait and landscape. The classic face
remained centered as the available drawing area changed. I moved the mood
slider to its low end, tapped the canvas to switch to Sleepy, and long-pressed
to randomize the mood and color. The long press displayed one feedback message.

- [Portrait classic face](portrait.png)
- [Low mood and Sleepy face](sleepy-cool.png)
- [Long-press feedback](long-press.png)
- [Landscape layout](landscape.png)
- [Surprised face in the installed release APK](release-surprised.png)

I installed `submission/app-release.apk` with ADB, launched it, selected
Surprised, and moved the mood slider. The release screenshot shows the larger
eyes, open mouth, and updated mood value of 0.95. Android installation reported
success. The release uses the template debug signing key for local testing.

I also pressed `r` in a running debug session. Flutter reported a successful
hot reload and reassembled the app with zero changed libraries. Moving the mood
slider afterward changed the face to a cool-colored frown.

[After hot reload](hot-reload.png)

## Repaint comparison

I ran `flutter run -t lib/repaint_probe.dart` on the same emulator. Both
painters used the same smiley and mood value. Pressing **Rebuild unchanged**
produced `decide always true`, `decide compare false`, and a paint message
for the always-true painter. Moving the slider produced true decisions for
both painters and paint messages for both. The field comparison avoids the
extra paint on an unchanged rebuild while still responding to mood changes.
The production painter also compares color, eye scale, eye spacing, blush,
face type, and accessories.

[Comparison screen](repaint-comparison.png)

## Automated checks

`flutter analyze` completed without issues and `flutter test` passed four
tests covering color bands, repaint decisions, gallery and gesture behavior,
undo, and portrait and landscape viewport layouts. Device checks here used
Android emulation. An iPhone simulator was not available on this
Windows machine.
