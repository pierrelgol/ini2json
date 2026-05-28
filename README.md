# ini2json

C++23 INI parser that outputs JSON.

## Build

This project uses CMake, Clang, and `nlohmann/json` fetched at configure time.

```bash
just build
```

## Run

```bash
just run path/to/file.ini
```

```bash
./build/src/ini2json --compact path/to/file.ini
./build/src/ini2json --indent 4 path/to/file.ini
./build/src/ini2json --tab path/to/file.ini
```

Formatting options:

- `--compact`, `-c`: output single-line JSON.
- `--indent N`, `-i N`: set pretty-print indentation width from `0` to `32` spaces. Default is `2`.
- `--tab`, `-t`: use tabs for pretty-print indentation.
