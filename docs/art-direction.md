# Art direction

## Look

- **Background:** near black for scenes, so images blend into X's dark page. Light may glow in haze, but the edges and most of the frame stay black.
- **Cutouts:** objects and the avatar for light pages are transparent, in soft daylight with a contact shadow. Check them on white and on near black.
- **Light:** warm orange rims and a soft key. Mood comes from visible sources such as a lamp or a screen.
- **Material:** smooth matte clay with rounded edges.
- **Palette:** orange, cream, rust and coal.

## Character

- Dark brown hair: short faded sides and a few chunky locks on top, swept back to his left with volume at the forehead. A full beard that tapers to the chin. Both are smooth clay like everything else, without fur, and fade into stubble at the edge.
- Eyes are dark ovals about two eye-widths apart, with lids and one catch-light, on the same side of both. The nose is round. Cheekbones and eye sockets give the face planes, and the bare skin round the mouth hugs the smile. The expression fits the scene: `smirk`, `puzzled` or `focused` in [shared/figure.blood](../shared/figure.blood).
- Skin lets in a little light and is warmer at the nose, ears, knuckles and elbows.
- Broad build: sturdy neck, full chest and middle, thick arms. Never slim.
- The neck is short and narrower than the head, and slopes into round shoulders about twice as wide as the head. Its muscles twist when the head turns.
- Plain black short-sleeved shirt with a collar. The collar is a thin flat band, not a tube. The cloth is smooth clay: it sags and the sleeves stand open, but it has no wrinkles.
- Black open-ear, bone-conduction headset: pads on the cheekbones, hooks over the ears, a band behind the neck and a boom microphone. The ears stay visible. No logo.
- Poses are relaxed and asymmetric: leaning, resting on an elbow, head slightly tilted. When he faces the viewer he looks at them.
- Weight shows. Whatever carries the body rests on something and is flattened by it, and the centre of mass stays over the supports.
- Hands touch what they hold. Close them with `Grip.closed` or `Grip.resting`, never by eye.

## Modelling

- Build real 3D forms that hold up from every angle. Check the front, side, back and three-quarter views.
- Each asset shows something new. The header shares the character with the portrait, but not its pose or framing.

## Process

When a request is about mood or taste, show a draft and name your reading of it before the final render.

## X header

3000×1000. X's desktop layout trims the sides to about the middle 83%, and the avatar covers the bottom left. Keep the subject inside the crop and that corner quiet, then check with `./scripts/preview-x.sh`.
