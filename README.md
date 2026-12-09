# Iride

The icon format of Sinty OS. An icon is written as flat SVG layers with a
manifest for shadows, rims and small-size retouches, and compiled into a
`.iride` file of bitmaps for each size in pixels. An icon can also carry a short
motion of its own pieces that ends on the still icon.

Drawing happens at build time with GtkSvg, the renderer of the toolkit, so a
device does not need to support SVG filters to show an icon.

## Status

In development, the format can change without notice. SIT, the toolkit, shows an
`.iride` file installed next to the SVG of the same name and libsingularity plays
its motion. One file can carry light, dark and accent variants.

## Components

- `iride/`: the compiler, `build`, `check` and `export` to a freedesktop icon theme
- `sinty.iride/`: the format in Foundation, reader, motion compositor and writer over caller-owned buffers, no dependencies, also builds for wasm32
- `sinty.iride.data/`: the same reader over owned bytes, for hosted Foundation programs
- `sinty.iride.abi/`: `libiride`, the C ABI over `sinty.iride` with header and Vala binding, also builds for wasm32
- `pixbuf/`: gdk-pixbuf loader and MIME type, for thumbnails and previews of `.iride` files
- `testdata/`: a source icon for trying the compiler and a compiled icon for the tests

## Usage

```sh
iride build testdata/ring ring.iride
iride check ring.iride
iride export ring.iride icons/hicolor apps
```

The source and file layouts are in [SPEC.md](SPEC.md).

## Build

The Foundation SDK 1.0.1, Foundation Build, a C compiler and Make.
The icon compiler needs GTK 4.22 or later, Cairo and zlib.
`make lib` builds the library alone, `make pixbuf` adds the gdk-pixbuf loader,
and `make wasm` builds the wasm32 library with Clang and wasm-ld.

```sh
make
make check check-cli
make install PREFIX=/usr/local
```

## License

GPL-3.0-only, see [LICENSE](LICENSE). Contributions under the [CLA](CLA.md).

## Use of Generative AI

Maintainers may use generative AI tools as assistants while working on iride. Non-trivial assisted commits disclose the tool, model, and scope of the work.

AI tools may assist with code comments, documentation, repetitive code, and issue triage. Maintainers make project decisions and review every assisted change before it is merged.

Use these trailers for non-trivial assisted commits:

```plain
Assisted-by: <tool>:<model-version>
AI-Scope: <what the tool generated and the prompt or a short prompt summary>
```

Single-line completions, renames, and formatting changes do not need trailers.

Coding agents must also follow [AGENTS.md](AGENTS.md) before changing files,
creating commits, or opening pull requests.
