# Primitive and paint-order exercises

I ran `flutter run -t lib/primitives_demo.dart` on the Pixel 7 emulator.

The bullseye uses three `drawCircle` calls with one center and radii of
`r`, `0.67r`, and `0.33r`. Drawing from largest to smallest leaves all
three colors visible.

With the hat drawn after the face, the rectangle covers the overlapping
part of the face. When I switched the hat to draw first, the filled face
covered the lower part of the hat because later canvas operations paint over
earlier ones.

- [Hat drawn last](primitives-hat-front.png)
- [Hat drawn first](paint-order-reversed.png)
