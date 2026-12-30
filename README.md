# assets

3D assets modelled in code with [Bloodshot](https://github.com/anomalyco/bloodshot).

| Asset | Render | Source |
|---|---|---|
| Portrait | <img src="portrait/portrait.png" width="240" alt="Bearded character bust in a black shirt"> | [portrait.blood](portrait/portrait.blood) |
| X header, 3000×1000 | <img src="header/header.png" width="480" alt="The character from behind, coding at a desk at night while clay shapes drift out of the monitor"> | [header.blood](header/header.blood) |

![Portrait from the front, three-quarter, side and back](portrait/turnaround.png)

## Render

Needs an Apple Silicon Mac with macOS 15 or later and the Xcode Command Line Tools.

```sh
./scripts/render.sh portrait      # hero view, writes portrait/portrait.png
./scripts/render.sh header        # X header, writes header/header.png
./scripts/render.sh portrait 158  # any frame of the 240-frame turntable
```

The first run downloads a pinned Bloodshot version and its toolchain into `.bloodshot/`.

## Check

```sh
./scripts/render.sh --draft header  # fast draft, writes preview/header.png
./scripts/preview-x.sh              # header and avatar on an X profile, writes preview/x.png
./scripts/check.sh                  # lint, and compare fresh renders with the committed images
git config core.hooksPath .githooks # once per clone: check affected assets before each push
```

`preview-x.sh` and `check.sh` need ImageMagick 7 (`brew install imagemagick`).

## Add an asset

Create `<name>/<name>.blood` with `namespace bloodshot.<name>`, then run `./scripts/render.sh <name>`.
The character lives in [shared/figure.blood](shared/figure.blood); use `bloodshot.figure` to place them in a new scene.
