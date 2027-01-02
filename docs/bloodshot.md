# Bloodshot notes

What the engine does that its signatures don't show. The pinned version is in [scripts/build.sh](../scripts/build.sh).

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

- The joints live in `shared/body.blood`. `bent` leans the chest at the hips, `nod` turns the head at the base of the neck, and `Arm.reach` places the elbow from the hand and a hint of where it points. `Leg.reach` does the same for a knee.
- `UPPER_ARM`, `FOREARM`, `THIGH` and `SHIN` are the same in every pose. If a hand is out of reach, the build stops. Move the hand or the chest, not the bones.
- The arm is one soft tube that cuts the corner at the elbow, so an arm that rests on a surface needs its elbow joint only about 0.4 above it. `--lint` does not see a floating or sunken arm, so look at the draft.
- An arm that carries weight should look nearly straight to the camera. Turn the elbow hint toward or away from the camera, not sideways.
- When the character stands on hands and knees, check that the centre of mass lies between the points that touch the floor.
- `bent` keeps the hips in place, so the neck axis sits at z = `HIPS.z`. Move the figure forward by that much to turn it round its neck, as the portrait does.
- `check.sh` runs the tests of `joint` when it checks several assets.
- A head, a page or a torch can move without a new mesh. A moving arm needs its own mesh for each step, as in the avatar.

## Linux

- Without a GPU the engine traces on the CPU. A still takes minutes instead of seconds.
- `BLOODSHOT_DENOISE=oidn` works only on a Mac. `scripts/stills.sh` runs the OIDN command line tool on the finished frames instead. It skips scenes with the character, because without the engine's guides OIDN smears the hair. The images differ from those of a Mac only in noise, which `check.sh` ignores.

## Blood

- A closure that captures variables can't be stored in a `let`. Use a function.
- `scope` is a reserved word.
- A function type can't declare `needs` or `fails`, so each asset has its own `main`.
- `priv` stops at the namespace. Anything an asset uses from `shared/` needs `pub`.
