# editor-defaults

Portable editor defaults for indentation, final newlines, and trailing whitespace. The canonical file is `.editorconfig`; `install.sh` links it into place; `scripts/audit-whitespace.sh` catches drift.

## Quick start

```sh
git clone https://github.com/bone0705/editor-defaults ~/src/editor-defaults
cd ~/src/editor-defaults
./install.sh --dry-run
./install.sh
```

Dry run prints the planned target and leaves the filesystem alone:

```text
editor-defaults: source /home/me/src/editor-defaults/.editorconfig
editor-defaults: would link /home/me/.editorconfig
```

## How it works

`install.sh` sources `lib/editor.sh`, validates `.editorconfig`, and links it to `~/.editorconfig` by default. Existing regular files are moved to a timestamped backup before replacement. Use `--copy` when symlinks do not survive your sync tool.

The audit script reads the final tree and reports line-based whitespace issues. It skips `.git` and common binary extensions. It does not reformat files.

## Options

| Flag | Default | Behaviour |
| --- | --- | --- |
| `--target PATH` | `$HOME/.editorconfig` | Destination file |
| `--copy` | off | Copy instead of symlink |
| `--dry-run` | off | Print actions only |
| `--help` | off | Show usage |

Exit codes: `0` success, `1` install or audit issue, `2` bad arguments.

## Audit

```sh
./scripts/audit-whitespace.sh .
```

Sample output:

```text
trailing whitespace at line 12: src/zonefile.zone
missing final newline: Makefile
audit-whitespace: 41 file(s) checked, issues found
```

## Language overrides

Python uses four spaces and an 88 column guide. Go uses tabs. Rust uses four spaces and a 100 column guide. Shell and DNS zone files use two spaces. Markdown keeps trailing whitespace off the trim list.

## Layout

```text
.editorconfig
install.sh
lib/editor.sh
scripts/audit-whitespace.sh
config/editor-defaults.json
```

## Development

```sh
bash -n install.sh lib/editor.sh scripts/audit-whitespace.sh
shellcheck -S error install.sh lib/editor.sh scripts/audit-whitespace.sh
python3 -m json.tool config/editor-defaults.json >/dev/null
```

## Limitations and license

The audit is intentionally line-based: it does not parse editorconfig sections or infer language from file contents. Released under the MIT license; see `LICENSE`.
