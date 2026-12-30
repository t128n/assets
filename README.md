# assets

3D assets modelled in code with [Bloodshot](https://github.com/anomalyco/bloodshot).

| Asset | Render | Source |
|---|---|---|
| Portrait | <img src="portrait/portrait.png" width="240" alt="Bearded character bust in a black shirt"> | [portrait.blood](portrait/portrait.blood) |

![Portrait from the front, three-quarter, side and back](portrait/turnaround.png)

## Render

Needs an Apple Silicon Mac with macOS 15 or later and the Xcode Command Line Tools.

```sh
./scripts/render.sh portrait      # hero view, writes portrait/portrait.png
./scripts/render.sh portrait 158  # any frame of the 240-frame turntable
```

The first run downloads a pinned Bloodshot version and its toolchain into `.bloodshot/`.

## Add an asset

Create `<name>/<name>.blood` with `namespace bloodshot.<name>`, then run `./scripts/render.sh <name>`.
