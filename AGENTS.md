# assets

- Before designing or changing how an asset looks, read [docs/art-direction.md](docs/art-direction.md).
- The character has a settled design. Before changing its look or pose, read "Character" and "Process" in [docs/art-direction.md](docs/art-direction.md) and "Posing the character" in [docs/bloodshot.md](docs/bloodshot.md). Keep the shapes few and soft, and get a draft approved before the final render.
- Before writing lights, transforms or SDF code, read [docs/bloodshot.md](docs/bloodshot.md).
- Done means `./scripts/check.sh` passes and you have looked at the final render.
- Iterate with `./scripts/render.sh --draft <name>`. View images from `preview/`, because reading files under `.bloodshot/` loads the engine's own agent rules.
- Rendering needs the Mac GPU, and `gh` needs the keychain and TLS. Both fail inside an agent sandbox with misleading errors, such as `failed to open headless GPU WindowShell`.
