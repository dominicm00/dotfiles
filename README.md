# Dominic's dotfiles

## Disclaimer

**NOTE:** This configuration will overwrite certain files, even just by tangling! I'm aiming to clean this up, but for now please don't execute this configuration outside of a container or a fresh user.

Welcome to my setup! These dotfiles leverage [GNU Guix](https://guix.gnu.org) and [Nix](https://nixos.org/) to provide a reproducible computing environment. A lot of work has gone into smoothing out the edges of [GNU Guix](https://guix.gnu.org/) and you are encouraged to take any snippets you find useful, but be careful what you take! There are many additions specific to my workflow, manually set constants like GPG keys/email servers, and configurations specifically for my hardware; I don't expect this to work for anyone else out of the box.

## Getting started

Everything is a literate configuration in `System.org`. If you don't use Emacs, reading this will likely be quite painful. Unfortunately Sourcehut cannot render org files, so you may have to find an external tool or use Emacs to read this properly.

At the bottom of `System.org`, there are installation/post-installation steps. A script is also included to create an `.iso` with everything required for installation.

Everything is sectioned into Org headings, and you'll likely find something useful to you just by grepping through the file. If you have any questions, feel free to give me a ping.

## Use of non-free software

I try as much as possible to stick to free software. That said, there are some notable places where non-free software is used:

- _Linux kernel:_ My hardware requires blobs to function, so I can't use [Linux-libre](https://www.fsfla.org/ikiwiki/selibre/linux-libre/).
- _Nvidia drivers:_ I'm currently stuck with an Nvidia graphics card and no integrated graphics, and software rendering does not work for me.
- _GUI applications:_ I'm required to have some proprietary GUI applications that I manage through Flatpak.

## Scripts

System management is handled with a variety of `df-*` scripts. A better CLI interface will probably happen...eventually. These are all located in the "Scripts" section near the bottom of `System.org`.

## Package Management

Most packages are managed with [GNU Guix](https://guix.gnu.org/). Anything that Guix doesn't have (see: Javascript/Electron) or that can't be used for some other reason (outdated/broken) is managed with [Nix](https://nixos.org/), or for GUI apps where I don't care about reproducibility, [Flatpak](https://flatpak.org/).

Notably, I don't manage Emacs packages with Guix. I find a key feature of Emacs is being able to edit package code ad-hoc, and the friction of read-only packages and constantly changing my Guix configuration is too much. And while I think the friction of editing source code in general is unnecessarily high, it's not an issue I've had time to tackle yet.

## Secrets

Secrets are stored in the `secrets/` folder in encrypted `*.gpg` files. These secrets are either put directly into configuration files on tangle, or fetched dynamically at runtime with `df-get-secret`. This means that as long as the GPG agent is registered with the correct key, everything from passwords and auth tokens to private certificates is available; no manual copy-pasting between systems.
