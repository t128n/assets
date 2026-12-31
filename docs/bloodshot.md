# Bloodshot notes

What the engine does that its signatures don't show. The pinned version is in [scripts/render.sh](../scripts/render.sh).

## Light

- Area light panels are invisible to the camera but still cast shadows. A panel between a light and a visible surface leaves a square shadow.
- Area lights emit from both sides unless `one_sided` is set. `bloodshot.figure.light` sets it.
- In `Air3D` haze, only `spot` and `haze_light` show by default. Area lights leave the air dark.
- `environment` is also the background colour. To brighten the scene and keep the background black, add lights.

## Transparency

- `--transparent` keeps alpha for 2D only; a 3D scene comes out opaque. `shared/studio.blood` shoots a beauty, a matte and a shadow pass, and `scripts/cutout.sh` joins them.
- The matte must share the sky of the beauty. Otherwise the tone curve bends their edges differently and leaves a dark outline.

## Transforms

- `Transform3D.pitch(a)` with a positive `a` tips +Y toward +Z. For the character, that is a forward lean.
- `figure.turned(a, origin)` turns local +Z to face `(sin a, 0, cos a)`.

## Posing the character

- The joints live in `shared/body.blood`. `bent` leans the chest at the hips, `nod` turns the head at the base of the neck, and `Arm.reach` places the elbow from the hand and a hint of where it points.
- `UPPER_ARM` and `FOREARM` are the same in every pose. If a hand is out of reach, the build stops. Move the hand or the chest, not the bones.
- The arm is one soft tube that cuts the corner at the elbow, so an arm that rests on a surface needs its elbow joint only about 0.4 above it. `--lint` does not see a floating or sunken arm, so look at the draft.
- `Arm.at` takes an elbow as it is. The card, the header and the 404 page still use it, and their bone lengths differ. Use `Arm.reach` in new scenes.
- The header draws its own simpler body in `header/header.blood`, so a change to the shirt, arms or hands in `shared/body.blood` does not reach it.
- `bent` keeps the hips in place, so the neck axis sits at z = `HIPS.z`. Move the figure forward by that much to turn it round its neck, as the portrait does.
- After a change to `joint`, run its tests inside `.bloodshot/`: `./scripts/bloodshot test src/examples/studies/body.blood`. `check.sh` does not run them.

## Blood

- A closure that captures variables can't be stored in a `let`. Use a function.
- `priv` stops at the namespace. Anything an asset uses from `shared/` needs `pub`.
