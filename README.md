# Dominic's dotfiles

## Disclaimer

**NOTE:** This configuration will overwrite certain files, even just by tangling! Please don't execute this configuration unless you have backups of all your configs.

This is my _personal_ setup. A lot of work has gone into smoothing out the edges of [GNU Guix](https://guix.gnu.org/) and you are encouraged to take any snippets you find useful, but don't expect copying this project wholesale to work well. There are many additions specific to my workflow, manually set constants like GPG keys/email servers, and configurations specifically for my hardware.

You can also expect absolutely none of the polish of a proper project. Documentation is abysmal, dead code litters the landscape, and nasty hacks linger around every corner.

That said, if you're interested in making a reproducible, easily deployable system, this may be a good reference.

## Getting started

Essentially everything is a literate configuration in `System.org`. If you don't use Emacs, reading this will likely be quite painful. Unfortunately Sourcehut cannot render org files, so you may have to find an external tool or use Emacs to read this properly.

At the bottom of `System.org`, there are installation/post-installation steps. A script is also included to create an iso with everything required for installation.

Everything is sectioned into org headings, and you'll likely find something useful to you just by grepping through the file. If you have any questions, feel free to give me a ping.

## Use of non-free software

I try as much as possible to stick to free software. That said, there are some notable places where non-free software is used:

- _Linux kernel:_ My hardware requires blobs to function, so I can't use [Linux-libre](https://www.fsfla.org/ikiwiki/selibre/linux-libre/).
- _Nvidia drivers:_ I'm currently stuck with an Nvidia graphics card and no integrated graphics, and because I currently use Gnome software rendering is a non-starter. I'm looking into tiling window managers, and it's possible software rendering will be usable with them.
- _GUI applications:_ I'm required to have some proprietary GUI applications that I manage through Flatpak.

## Scripts

System management is handled with a variety of `df-*` scripts. A better CLI interface will probably happen...eventually. These are all located in the "Scripts" section near the bottom of `System.org`.

## Package Management

Most packages are managed with [GNU Guix](https://guix.gnu.org/). Anything that Guix doesn't have (see: Javascript/Electron) or that can't be used for some other reason (outdated/broken) is managed with [Nix](https://nixos.org/), or for GUI apps where I don't care about reproducibility, [Flatpak](https://flatpak.org/).

## Secrets

Secrets are stored in the `secrets/` folder in encrypted `*.gpg` files. These secrets are either put directly into configuration files on tangle, or fetched dynamically at runtime with `df-get-secret`. This means that as long as the GPG agent is registered with the correct key, everything from passwords and auth tokens to private certificates is available; no manual copy-pasting between systems.
