# Bloodshot notes

What the engine does that its signatures don't show. The pinned version is in [scripts/render.sh](../scripts/render.sh).

## Light

- Area light panels are invisible to the camera but still cast shadows. A panel between a light and a visible surface leaves a square shadow.
- Area lights emit from both sides unless `one_sided` is set. `bloodshot.figure.light` sets it.
- In `Air3D` haze, only `spot` and `haze_light` show by default. Area lights leave the air dark.
- A `spot` inside solid geometry, or on a face of the box that holds a `Medium3D`, lights nothing. Put it in the open and inside the box.
- Dust dims a beam on its way. Thin it out along the beam, or the light never reaches the floor.
- `environment` is also the background colour. To brighten the scene and keep the background black, add lights.

## Transparency

- `--transparent` keeps alpha for 2D only; a 3D scene comes out opaque. `shared/studio.blood` shoots a beauty, a matte and a shadow pass, and `scripts/cutout.sh` joins them.
- A `Medium3D` works in a cutout: scatter in the beauty, absorb as much in the matte. Keep the beam below white, or it turns grey on a dark page.
- The floor is not in the cutout. A pool of light needs its own patch with an `alpha_map`.
- The matte must share the sky of the beauty. Otherwise the tone curve bends their edges differently and leaves a dark outline.

## Transforms

- `Transform3D.pitch(a)` with a positive `a` tips +Y toward +Z. For the character, that is a forward lean.
- `figure.turned(a, origin)` turns local +Z to face `(sin a, 0, cos a)`.

## Meshing

- `lipschitz` in `SdfGrid` is the steepest slope of the field. Too low a value drops surface without an error. `figure.mesh` uses 1.5, which fits fields close to a distance.
- An empty mesh gives `invalid Scene3D mesh id` when the frame is drawn, not when it is built.

## Blood

- A closure that captures variables can't be stored in a `let`. Use a function.
- Work passed to `par_map` can't capture a closure. Pass a struct with a trait instead, as `figure.Tint` does.
- `priv` stops at the namespace. Anything an asset uses from `shared/` needs `pub`.
