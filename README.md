# assets

3D assets modelled in code with [Bloodshot](https://github.com/anomalyco/bloodshot).

| Asset | Render | Source |
|---|---|---|
| Portrait | <img src="portrait/portrait.png" width="240" alt="Bearded character bust in a black shirt"> | [portrait.blood](portrait/portrait.blood) |
| X header, 3000×1000 | <img src="header/header.png" width="480" alt="The character from behind, coding at a desk at night while clay shapes drift out of the monitor"> | [header.blood](header/header.blood) |
| Link preview, 1200×630 | <img src="card/card.png" width="360" alt="The character typing on a laptop beside the name Torben Haack"> | [card.blood](card/card.blood) |
| 404 page, 1600×900 | <img src="notfound/notfound.png" width="360" alt="The character under a desk with a torch, looking away from the missing page"> | [notfound.blood](notfound/notfound.blood) |
| Writing, for the blog, 1600×900 | <img src="writing/writing.png" width="360" alt="The character writes in a notebook beside a stack of books and crumpled paper"> | [writing.blood](writing/writing.blood) |
| Avatar, with a hover gesture | <img src="avatar/avatar.png" width="160" alt="The character leaning on a ledge with a mug"> | [avatar.blood](avatar/avatar.blood) |
| Favicon | <img src="favicon/favicon.png" width="96" alt="The character's head from the front"> | [favicon.blood](favicon/favicon.blood) |
| packy | <img src="packy/packy.png" width="120" alt="Parcel with an unplugged cable"> | [packy.blood](packy/packy.blood) |
| opencode-shelves | <img src="shelves/shelves.png" width="120" alt="Shelf of message cards"> | [shelves.blood](shelves/shelves.blood) |
| opencode-concise | <img src="concise/concise.png" width="120" alt="Speech bubble in a clamp"> | [concise.blood](concise/concise.blood) |
| torbit | <img src="torbit/torbit.png" width="120" alt="Ringed planet with a window in orbit"> | [torbit.blood](torbit/torbit.blood) |
| rel | <img src="rel/rel.png" width="120" alt="Rubber stamp on a tag, beside a print of three bars"> | [rel.blood](rel/rel.blood) |
| dep | <img src="dep/dep.png" width="120" alt="Server with an orange tray sliding in"> | [dep.blood](dep/dep.blood) |
| doomlog | <img src="doomlog/doomlog.png" width="120" alt="Phone with story cards running over its top"> | [doomlog.blood](doomlog/doomlog.blood) |
| tabletop | <img src="tabletop/tabletop.png" width="120" alt="Two cards and a die"> | [tabletop.blood](tabletop/tabletop.blood) |
| tiles | <img src="tiles/tiles.png" width="120" alt="Board of four tiles, the last about to drop in"> | [tiles.blood](tiles/tiles.blood) |
| theobromine | <img src="theobromine/theobromine.png" width="120" alt="Chocolate bar with one open eye"> | [theobromine.blood](theobromine/theobromine.blood) |
| msoutlook-mcp | <img src="msoutlook/msoutlook.png" width="120" alt="Envelope sealed with a command prompt"> | [msoutlook.blood](msoutlook/msoutlook.blood) |
| tech-radar-template | <img src="radar/radar.png" width="120" alt="Round radar with a sweep and four blips"> | [radar.blood](radar/radar.blood) |
| pele-x | <img src="pele/pele.png" width="120" alt="Three blocks joined by a forked pipe"> | [pele.blood](pele/pele.blood) |
| starlight-material-theme | <img src="material/material.png" width="120" alt="Paint roller on a page"> | [material.blood](material/material.blood) |
| skills | <img src="skills/skills.png" width="120" alt="Toolbox with a hammer, a screwdriver and a spanner"> | [skills.blood](skills/skills.blood) |
| prompts | <img src="prompts/prompts.png" width="120" alt="Toolbox with speech bubbles and a pencil"> | [prompts.blood](prompts/prompts.blood) |
| conventional-workflows | <img src="workflows/workflows.png" width="120" alt="Gear with a check mark"> | [workflows.blood](workflows/workflows.blood) |
| conventional-workspace | <img src="workspace/workspace.png" width="120" alt="Folder with three sections"> | [workspace.blood](workspace/workspace.blood) |
| Handbook icon | <img src="handbook/handbook.png" width="120" alt="Orange book with a slash and three bars on the cover"> | [handbook.blood](handbook/handbook.blood) |
| Cover for articles and talks, 1200×630 | <img src="cover/cover.png" width="360" alt="The character peeks over a large blank page"> | [cover.blood](cover/cover.blood) |
| Stickers: thumbs up, wave, think, facepalm, cheer, ship it, looks good to me, on fire | <img src="stickers/thumbs-up.png" width="72" alt="Thumbs up"> <img src="stickers/wave.png" width="72" alt="Wave"> <img src="stickers/think.png" width="72" alt="Think"> <img src="stickers/facepalm.png" width="72" alt="Facepalm"> <img src="stickers/cheer.png" width="72" alt="Cheer"> <img src="stickers/ship-it.png" width="72" alt="Ship it"> <img src="stickers/lgtm.png" width="72" alt="Looks good to me"> <img src="stickers/on-fire.png" width="72" alt="On fire"> | [stickers.blood](stickers/stickers.blood) |

![Portrait from the front, three-quarter, side and back](portrait/turnaround.png)

## Render

Needs an Apple Silicon Mac with macOS 15 or later and the Xcode Command Line Tools. Ubuntu 24.04 works too, without a GPU but slowly: run `./scripts/setup-linux.sh` first.

```sh
./scripts/render.sh portrait      # hero view, writes portrait/portrait.png
./scripts/render.sh header        # X header, writes header/header.png
./scripts/render.sh portrait 158  # any frame of the 240-frame turntable
```

The first run downloads a pinned Bloodshot version and its toolchain into `.bloodshot/`.

## Website

`web/` holds the files a site embeds. After changing an asset, export them again:

```sh
./scripts/animate.sh           # all animations: <name>/<name>-hover.webp and notfound/notfound-loop.webp
./scripts/animate.sh torbit    # one of them
./scripts/stickers.sh          # the stickers: stickers/<mood>.png
./scripts/web.sh               # everything a site embeds, writes web/
```

`animate.sh` needs libwebp (`brew install webp`). Each animation loops and starts on the view of its still image, so a page can swap one for the other. Show only the still to readers who prefer reduced motion.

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
Their body is in [shared/body.blood](shared/body.blood): set a pose with `bent`, `nod` and `Arm.reach`, and see [docs/art-direction.md](docs/art-direction.md#character) for how they should look. Desk props and colours are in [shared/desk.blood](shared/desk.blood).
For an object on a transparent background, build a `bloodshot.studio.Model`; [torbit.blood](torbit/torbit.blood) is a short example. Each part names the piece it belongs to, and the `motion` function moves the pieces for the hover animation. The scripts find every model by themselves; add it to the table above by hand.
