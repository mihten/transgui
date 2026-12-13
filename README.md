# Transmission Remote GUI

A feature-rich cross-platform front-end to remotely control a Transmission BitTorrent daemon via its RPC protocol.

This repository continues the [lighterowl fork](https://github.com/transmission-remote-gui/transgui/issues/1480) of Transmission Remote GUI. lighterowl archived that fork in November 2025 and later deleted it from GitHub; this repository was created from the archived mirror [zwimer/lighterowl-transgui](https://github.com/zwimer/lighterowl-transgui) and keeps its full history and tags (`v5.18.0.f` … `v5.18.8.f`).

If you're looking for the community-maintained version, go [here](https://github.com/transmission-remote-gui/transgui/). If you're looking for the original project, go [here](https://sourceforge.net/projects/transgui/).

# Downloads

Get the latest build from [Releases](https://github.com/mihten/transgui/releases/latest):

 * `transgui-<version>-win32.7z` - Windows 32-bit (`transgui.exe`, `libssl-3.dll`, `libcrypto-3.dll`, `lang`)
 * `transgui-<version>-win64.7z` - Windows 64-bit (`transgui.exe`, `libssl-3-x64.dll`, `libcrypto-3-x64.dll`, `lang`)
 * `transgui-<version>-x86_64.AppImage` - Linux x86_64
 * `SHA256SUMS.txt`

On Windows, extract the archive into a folder of your choice. To keep the settings in that folder (portable mode), create an empty `transgui.ini` next to `transgui.exe`; otherwise they are stored in `%LOCALAPPDATA%\Transmission Remote GUI`. To upgrade, extract the new archive over the old one; `transgui.ini` is not part of the archive and is kept.

There is no macOS build.

# Versioning

Releases use plain version numbers: `v5.19`, `v5.19.1`, … The version is set in `transgui.lpi` (`MinorVersionNr`, `RevisionNr`, `ProductVersion`). Help → Check for new version compares it with the latest release of this repository.

# Changes in this fork

 * 5.19.2 - About box: "Fork maintained by mihten"; README rewritten for this fork.
 * 5.19.1 - Windows: the maximized main window no longer jumps by a few pixels while the info pane refreshes.
 * 5.19
   * Saving Options or connection settings with an empty host (or an empty proxy with "Use proxy" on) no longer crashes with "Access violation"; the validation message is shown instead.
   * New 64-bit Windows build next to the 32-bit one; Windows builds ship OpenSSL 3.5.10.
   * The update check, home page and GitHub links point to this repository.
   * The `synapse` submodule now comes from [mihten/synapse](https://github.com/mihten/synapse): the original `lighterowl/synapse` repository was deleted, and its tree was restored unchanged from the Software Heritage archive.

See [Releases](https://github.com/mihten/transgui/releases) for details.

# Compiling

You need to clone the repository with submodules, and then use `lazbuild` to build:

```
git clone --recurse-submodules https://github.com/mihten/transgui.git
cd transgui
lazbuild transgui.lpi
```

If you hit trouble, have a look at the `build_` scripts in the `.github` folder. They are used to build the project in GitHub Actions:

 * `.github/build_windows.ps1` builds Windows 32-bit by default, or 64-bit with `TRANSGUI_ARCH=x86_64` (cross compiler for x86_64-win64).
 * `.github/build_linux.sh` builds the Linux AppImage.

If you can run Docker containers, you might find it easier to use [`lighterowl/transgui-sdk`](https://hub.docker.com/r/lighterowl/transgui-sdk/), which includes the proper versions of FPC and Lazarus.

Due to JSON parsing bugs in fpc 3.2.2 ([38618](https://gitlab.com/freepascal.org/fpc/source/-/issues/38618) and [38624](https://gitlab.com/freepascal.org/fpc/source/-/issues/38624)), transgui is built with a development version of the Free Pascal compiler (3.2.4-rc1). The `build_` scripts download and compile it from source.

transgui also uses lighterowl's [fork of Lazarus](https://gitlab.com/dkk089/lazarus/-/tree/transgui), which contains a small fix needed by transgui. If you don't want to use it, remove the offending line when compiling with upstream Lazarus - everything still works.

# Changes made by the lighterowl fork

 * transgui is compiled with Free Pascal 3.2.3+ and Lazarus 2.2.6 due to the JSON parsing bugs above.
 * The program binary is compiled in Release mode.
 * Old makefiles were removed and all compilation is handled via `lazbuild`.
 * Gzip compression is used when talking to the daemon.
 * OpenSSL was switched to version 3, making it possible to use TLS 1.3.

# Credits

 * Yury Sidorov and the Transmission Remote GUI working group - the original program.
 * lighterowl (Daniel Kamil Kozar) - the fork this repository continues.
 * zwimer - the mirror of the lighterowl fork.
