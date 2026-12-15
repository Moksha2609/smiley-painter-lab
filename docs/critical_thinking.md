# Critical thinking

## Geometry sketch

```text
           face boundary
        .----------------.
      /     o      o       \
     |         C            |
     |      [ mouth ]       |
      \       \__/         /
        '----------------'

C = (width / 2, height / 2)
r = 0.38 × min(width, height)
Classic mouth rectangle center = C + (0, 0.27r)
Classic mouth width = 0.95r
Classic mouth height = r × (0.10 + 0.56 × |mood − 0.5| × 2)
Smile start = 0.08π, sweep = 0.84π radians
Frown start = 1.08π, sweep = 0.84π radians
```

## Undergraduate response

I centered the face at `(width / 2, height / 2)` and used `r = 0.38 × min(width, height)` for its radius. The classic mouth uses a rectangle centered at `C + (0, 0.27r)`, with width `0.95r` and a height that grows as mood moves away from 0.5. I used a start angle of `0.08π` and a sweep of `0.84π` for the smile, and on the Pixel emulator the face stayed centered in portrait and landscape. Using the shorter side for the radius keeps the face and its proportional features inside both layouts. `shouldRepaint` returns true when a drawing input such as mood changes and false when the inputs remain the same, avoiding unnecessary painting.
