# kompas.yazi

A [Yazi](https://yazi-rs.github.io/) previewer for KOMPAS-3D documents. It extracts the embedded TIFF from the document's `Preview` entry and displays it through Yazi's image preview system.

## Requirements

- Yazi 26.5.6 or newer
- `7z` available in `PATH`
- A working Yazi image preview backend

## Installation

```sh
ya pkg add Mamadsho/kompas
```

Add the following to `yazi.toml`:

```toml
[plugin]
prepend_preloaders = [
	{ url = "*.{a3d,m3d,spw,p3d,cdw}", run = "kompas" },
]
prepend_previewers = [
	{ url = "*.{a3d,m3d,spw,p3d,cdw}", run = "kompas" },
]
```

Restart Yazi after changing the configuration.

## License

MIT
