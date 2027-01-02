# Art direction

## Look

- **Background:** near black for scenes, so images blend into X's dark page. Light may glow in haze, but the edges and most of the frame stay black.
- **Cutouts:** objects and the avatar for light pages are transparent, in soft daylight with a contact shadow. Check them on white and on near black.
- **Light:** warm orange rims and a soft key. Mood comes from visible sources such as a lamp or a screen.
- **Material:** smooth matte clay with rounded edges.
- **Palette:** orange, cream, rust and coal.

## Character

- Dark brown cropped hair with a fade, and a full beard.
- Broad build: sturdy neck, full chest and middle, thick arms. Never slim.
- The neck is short and narrower than the head. It bends at its base (`bloodshot.body.nod`), so it stays inside the collar.
- Plain black short-sleeved shirt with a collar.
- Black open-ear, bone-conduction headset: pads on the cheekbones, hooks over the ears, a band behind the neck and a boom microphone. The ears stay visible. No logo. It is a flag on the head (`Figure.sculpt`): on in the scenes, off in the portrait and the favicon.
- Poses are relaxed and asymmetric: leaning, resting on an elbow, head slightly tilted.

### Shapes

These are the defaults for the character in every scene. [avatar.png](../avatar/avatar.png) shows them best.

- **Few and soft:** each part is one simple clay form that still reads at avatar size. Add no muscles, joints, wrinkles or other anatomy. If something looks off, make a shape simpler or softer, not more detailed.
- **Arms:** one soft tube with an even taper. It bends in an arc, never in a pointed elbow, and has no bulges.
- **Shoulders:** low and close to the body, about twice as wide as the head. They flow out of the collar in one round slope and never stand up like pads.
- **Hands:** small and simple, with short, thick fingers.
- **Edges of the shirt:** thick and round, with a rolled collar and rolled sleeve hems.
- **Head:** the head, hair, beard and face are settled. Change them only when asked for that exact part.
- **One body:** sizes and bone lengths live in `shared/body.blood`. A scene sets the pose, never the body.

The way the body is built follows the figure on [joshwcomeau.com](https://www.joshwcomeau.com/). Borrow only the construction. The face, the proportions and the palette are our own.

## Modelling

- Build real 3D forms that hold up from every angle. Check the front, side, back and three-quarter views.
- Each asset shows something new. The header shares the character with the portrait, but not its pose or framing.

## Icons

An icon is a `bloodshot.studio.Model`. It appears at 24px beside a name and at 64px on the projects page.

- **One idea:** one big shape and one accent that still read at 24px, on white and on near black. Coal alone disappears on black.
- **View:** turn the object by about -0.4, so its front faces left and its right side shows. Torbit and the handbook are older and keep their own views.
- **Size:** it fills about 70% of the frame at rest, with its middle near the middle of the frame, and no frame of the loop touches the edge. Check both, because a jump needs room.
- **Edges:** round every edge, and the outline of flat parts too. `bloodshot.desk.plate` does both.
- **Contact:** parts touch or keep a clear gap. They never cut into each other, at rest or in motion.
- **Motion:** one small story that ends where it starts. Wind up before a big move, squash on landing and keep the volume, and let parts follow one after another.

## Process

When a request is about mood or taste, show a draft and name your reading of it before the final render.

For a change to the character:

1. Change one thing at a time and render a draft of the avatar.
2. Look at it from all sides, for example with `./scripts/render.sh --draft avatar 72` for the back. Frames 48 to 95 are one full turn.
3. Show the draft beside the committed image and wait for approval.
4. Render every scene with a body: avatar, card, header, 404 page, writing, cover and portrait, with `portrait/turnaround.png` from frames 218, 188, 158 and 98. Then run `./scripts/stickers.sh`, `./scripts/animate.sh avatar notfound` and `./scripts/web.sh`.

## X header

3000×1000. X's desktop layout trims the sides to about the middle 83%, and the avatar covers the bottom left. Keep the subject inside the crop and that corner quiet, then check with `./scripts/preview-x.sh`.
