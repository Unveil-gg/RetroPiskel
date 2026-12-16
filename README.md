RetroPiskel
===========

[![Discord](https://img.shields.io/badge/discord-join%20server-5865F2.svg?logo=discord&logoColor=white)](https://discord.gg/gaZ5XuPhz)
![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)

Retro console sprite editor - Based on [Piskel](https://github.com/piskelapp/piskel)

![RetroPiskel Screenshot](docs/screenshot.png)

RetroPiskel is a fork of Piskel enhanced for creating sprites targeting retro
game consoles. It keeps the full Piskel drawing workflow (layers, frames, onion
skin, preview, palettes, transforms) and adds console-aware palettes, tile
validation, and native asset exports.

## Retro Console Support

Choose a target in **Preferences → Misc → Console Target**. The active mode
checks colors and tile alignment and adds its export tab in **Settings → Export**.

| Mode | Palette | Colors per tile | Exports | Tile size |
|------|---------|-----------------|---------|-----------|
| Standard (Original Piskel) | Unrestricted | Unlimited | Base tabs only | None |
| NES / Famicom | Fixed 54-color NES palette | 3 + transparent | `.chr` (2BPP planar) | 8×8 |
| Game Boy (DMG) | Fixed 4-shade green palette | 3 + transparent | `.2bpp` | 8×8 |
| Game Boy Color | RGB555 (32,768 colors) | 3 + transparent | `.2bpp`, `.pal` | 8×8 |
| SNES / Super Famicom | RGB555 (32,768 colors) | 15 + transparent | `.4bpp`, `.pal` | 8×8 |
| Sega Genesis / Mega Drive | RGB333 (512 colors) | 15 + transparent | `.4bpp`, `.pal` (CRAM) | 8×8 |
| Sega Master System | Fixed RGB222 (64 colors) | 15 + transparent | `.4bpp`, `.pal` (CRAM) | 8×8 |
| Sega Game Gear | RGB444 (4,096 colors) | 15 + transparent | `.4bpp`, `.pal` (12-bit CRAM) | 8×8 |
| GBA (4bpp) | RGB555 (32,768 colors) | 15 + transparent | `.4bpp`, `.pal` | 8×8 |
| GBA (8bpp) | RGB555 (32,768 colors) | 255 + transparent | `.8bpp`, `.pal` | 8×8 |
| Sega Dreamcast | ARGB1555 / RGB565 / ARGB4444 | No limit | `.pvr` (twiddled), raw `.bin` | Power-of-two, up to 1024 |
| MSX (TMS9918) | Fixed 15-color TMS9918 palette | 1 + transparent | `.1bpp`, `.clr` | 8×8 or 16×16 |
| MSX2 (V9938) | RGB333 (512 colors) | 15 + transparent | `.4bpp`, `.pal` | 8×8 or 16×16 |
| MSX2+ (V9958) | RGB333 (512 colors) | 15 + transparent | `.4bpp`, `.pal` | 8×8 or 16×16 |

Notes:

- Fixed-palette modes validate colors against the console palette. RGB555,
  RGB333 and RGB444 modes snap colors to the console color space on export.
- Console modes validate color count and tile alignment and show soft warnings
  when switching modes or resizing a non-empty sprite.
- Console-specific exports render at 1:1 pixel scale and concatenate every frame
  into one file. Scale and layout controls apply to the PNG, GIF and ZIP tabs.
- Dreamcast textures must be power-of-two dimensions up to 1024 and support
  twiddled PVR output (optionally with a GBIX header) or raw 16-bit pixel data.
- MSX sprites support 8×8 or 16×16 sizes; MSX1 exports use a 1BPP pattern file
  plus a `.clr` color table.

Base export tabs are always available: PNG sprite sheet and individual frames,
animated GIF, ZIP of PNG frames, BMP, C array, SVG (animated when multiple
frames are enabled), plus data-URI export.

## Development

### Getting started

```bash
git clone https://github.com/Unveil-gg/RetroPiskel.git
cd RetroPiskel
npm install
npm run dev     # serves the debug build at http://localhost:9901/?debug
```

`npm run prod` serves the production build at http://localhost:9001.

### Tests

```bash
npm run unit-tests   # Karma + Jasmine
npm run e2e          # Playwright (run npx playwright install once)
npm run test         # unit tests, then end-to-end tests
```

CI runs `npm run test-ci` on pushes to `master` through GitHub Actions.

### Desktop builds

Desktop apps are built with NW.js through Grunt. Outputs are written under
`dest/desktop/<platform>-<arch>/`:

```bash
npm run build:win         # Windows x64
npm run build:mac         # macOS Intel
npm run build:mac-arm     # macOS Apple Silicon
npm run build:mac-all     # macOS Intel + Apple Silicon
npm run build:desktop     # Windows + Linux
npm run build:all         # Windows, Linux, macOS Intel + Apple Silicon
```

Pushing a `v*` tag runs the tag-gated Desktop Release workflow: it runs the
test suite, builds Windows x64 and macOS x64/arm64, and attaches the zipped
builds to the GitHub release.

Standalone `.piskel` files stay compatible with original Piskel.

### Browser support

RetroPiskel supports the following browsers:

- **Chrome** (latest)
- **Firefox** (latest)
- **Edge** (latest)
- **Brave** (latest) but **only if canvas fingerprinting is disabled**
  ([more info](https://github.com/piskelapp/piskel/wiki/About-canvas%E2%80%90based-browser-fingerprinting-and-Brave-browser))

### Mobile/Tablets

There is no support for mobile or tablets.

## Contributing

Help is always welcome!

- **Issues**: Found a problem or want to request a feature?
  [Open an issue](https://github.com/Unveil-gg/RetroPiskel/issues).
- **Pull requests**: Fork the repository, make your change, and run the test
  suites before opening a pull request.

RetroPiskel is an independent fork; report RetroPiskel issues in this
repository. Original [Piskel](https://github.com/piskelapp/piskel) issues that
apply to the shared editor may still be useful background. The app still reads
and writes standard `.piskel` files and keeps Piskel's core features intact.

## Credits

RetroPiskel is based on [Piskel](https://github.com/piskelapp/piskel) by Julian
Descottes and contributors, and is built with **JavaScript, HTML and CSS**.

Libraries and tools:

- [spectrum](https://github.com/bgrins/spectrum): standalone color picker
- [gif.js](https://github.com/jnordberg/gif.js): animated GIFs with web workers
- [libgif-js](https://github.com/buzzfeed/libgif-js): GIF parsing and import
- [JSZip](https://github.com/Stuk/jszip): create and edit ZIP files
- [jQuery](https://jquery.com/): used in the application UI
- [Bootstrap tooltips](https://getbootstrap.com/docs/3.4/javascript/#tooltips)
- [Playwright](https://playwright.dev/): end-to-end testing

Some **icons** come from the [Noun Project](https://thenounproject.com/):

- Folder by Simple Icons from The Noun Project
- (and probably one or two others)

## License

Copyright 2025 Unveil | Copyright 2017 Julian Descottes

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
