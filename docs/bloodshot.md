# Bloodshot notes

What the engine does that its signatures don't show. The pinned version is in [scripts/render.sh](../scripts/render.sh).

## Light

- Area light panels are invisible to the camera but still cast shadows. A panel between a light and a visible surface leaves a square shadow.
- Area lights emit from both sides unless `one_sided` is set. `bloodshot.figure.light` sets it.
- In `Air3D` haze, only `spot` and `haze_light` show by default. Area lights leave the air dark.
- `environment` is also the background colour. To brighten the scene and keep the background black, add lights.

## Transforms

- `Transform3D.pitch(a)` with a positive `a` tips +Y toward +Z. For the character, that is a forward lean.
- `figure.turned(a, origin)` turns local +Z to face `(sin a, 0, cos a)`.

## Blood

- A closure that captures variables can't be stored in a `let`. Use a function.
- `priv` stops at the namespace. Anything an asset uses from `shared/` needs `pub`.
