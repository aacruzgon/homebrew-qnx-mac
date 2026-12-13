# Homebrew tap for qnx-mac

[qnx-mac](https://github.com/aacruzgon/qnx-mac) builds QNX 8.0 programs natively on Apple Silicon
Macs, with Homebrew's Clang and lld, and runs them on QNX in QEMU. This tap holds its formula.

## Install

```sh
brew tap aacruzgon/qnx-mac
brew trust --tap aacruzgon/qnx-mac
brew install qnx-mac
```

Homebrew loads formulae from a tap that isn't its own only once you trust the tap: `brew trust
--tap` records that in `~/.homebrew/trust.json` (or `$XDG_CONFIG_HOME/homebrew/trust.json`), and
`brew untrust --tap aacruzgon/qnx-mac` takes it back. Read [the formula](Formula/qnx-mac.rb) first:
it is short.

The formula builds from source, with no bottles: it needs Rust at install time (a build dependency,
which Homebrew installs) to build qnx-mac's MCP server, about a minute, and cargo fetches the crates
that `mcp/Cargo.lock` names. It depends on `llvm`, `lld` and `qemu`, and only installs on Apple
Silicon. `brew install --HEAD qnx-mac` builds qnx-mac's `main` instead of the release.

## What else qnx-mac needs

- A Docker-compatible container runtime that runs `linux/amd64` images, such as
  [OrbStack](https://orbstack.dev) (`brew install --cask orbstack`) or Docker Desktop. A formula
  can't depend on a cask, so install it yourself.
- Your own QNX SDP 8.0 license: a myQNX account with an SDP 8.0 license (the free non-commercial one
  works), and the QNX Software Center for Linux Hosts (`qnx-setup-*-linux.run`) from myQNX's
  Download Center, in `~/Downloads`. qnx-mac contains no QNX software: `qnx-mac setup` installs the
  SDP under your license, in a container.

Then:

```sh
qnx-mac setup      # asks for your myQNX login, installs the SDP, copies its target files
qnx-mac doctor     # checks that everything is in place
```

qnx-mac's [README](https://github.com/aacruzgon/qnx-mac#readme) goes on from there.

## Update and remove

```sh
brew upgrade qnx-mac
qnx-mac doctor                  # says what else the new version needs, and the command for it
```

`brew uninstall` removes only the program, not the SDP, the VM images or your cores, about 6 GB.
List and remove those first:

```sh
qnx-mac uninstall --dry-run     # what qnx-mac left on this Mac
qnx-mac uninstall               # asks, then removes it; --keep-sdp keeps the SDP and your license
brew uninstall qnx-mac
brew untap aacruzgon/qnx-mac
```

## For maintainers

A release of qnx-mac ends here (qnx-mac's `AGENTS.md`, "Releases"): once its `vX.Y.Z` tag is
pushed, a pull request sets `url` to the tag's archive and `sha256` to its checksum (`curl -fsSL
<url> | shasum -a 256`). [CI](.github/workflows/tests.yml) runs `brew style`, `brew audit --strict
--new`, `brew install --build-from-source` and `brew test` on an Apple Silicon runner, and the same
install and test of `--HEAD`. The formula's install must match the layout qnx-mac's
`tests/install.sh` builds and checks.

## License

Apache-2.0, as qnx-mac. See [LICENSE](LICENSE).
