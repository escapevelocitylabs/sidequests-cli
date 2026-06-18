# sidequests-cli

Public distribution for the **sidequests** command-line tool.

This repository holds only two things:

- [`install.sh`](./install.sh) — the installer script.
- **Releases** — prebuilt, self-contained binaries for macOS and Linux (arm64 + x64).

The CLI's source code lives in a separate private repository. Binaries here are
published automatically by that repo's release pipeline, so anyone can install the
CLI without authentication.

## Install

```sh
curl -fsSL https://get.oursidequests.com | sh
```

This downloads the latest stable binary (no Node or Bun required) to `~/.local/bin`,
then you can authenticate:

```sh
sidequests login     # device flow against production
sidequests whoami    # confirms identity + backend
```

`get.oursidequests.com` redirects to this repo's `install.sh`.

### macOS: "cannot be opened"

If you download a binary from the Releases page in a browser (instead of using the
installer) and macOS blocks it, clear the quarantine attribute:

```sh
xattr -d com.apple.quarantine ~/.local/bin/sidequests
```

The `curl` installer does not trigger this — only browser downloads do.

## Supported platforms

| OS | Architectures |
|----|---------------|
| macOS | `arm64` (Apple Silicon), `x64` (Intel) |
| Linux | `x64`, `arm64` |
