# Dominic's dotfiles

These are my humble dotfiles for APT and DNF based systems! I used to have a much more complex setup leveraging GNU Guix, but uh...well, I got tired of it (and I require software stacks that are difficult to run on Guix/Nix). Now it's back to where we all started; shell scripts!

## Getting started

Start a fresh install with:

``` shell
sh <(curl -s "https://git.sr.ht/~dominicm/dotfiles/blob/main/init-setup.sh")
```

## Post-installation
### Import security card GPG keys
If you're using a smartcard, import existing keys with the following:

``` shell
gpg --card-edit
> fetch
> quit

gpg --edit-key <recieved key>
> trust
> quit
#+end_src
```

### Thunderbird setup
To enable using the external GnuPG keys in Thunderbird:
- Go to Settings > Config editor (at the bottom)
- Set `mail.openpgp.allow_external_gnupg` to true (may already be true in recent versions)
- In the inbox settings, go to "End-to-End Encryption" and add the external key

### Zotero
For bibliography:
- Download and install the [Better BibTeX](https://retorque.re/zotero-better-bibtex/) plugin for Zotero
- Right click "My library" > "Export Library" and set up automatic
  Better BibTeX export to "~/Files/Notes/library.bib".
- In Preferences > Better Bibtex > Open preferences > Automatic
  export, change "Add URLs to BibTeX export" to "in the url field".

### Firewall management
You may want to configure the firewall, e.g. for a local Calibre
content server. Install the firewall config tool with `sudo dnf
install firewall-config`. Also see:
https://docs.fedoraproject.org/en-US/quick-docs/firewalld/

## Occasional setup
### Yubikey configuration
- Default pin: 123456
- Default admin pin: 12345678

To disable the annoying OTP input:

```shell
ykman config usb -d otp
```

To increase retries for PGP pins:

``` shell
ykman openpgp access set-retries 10 10 10
```

To setup pins:

``` shell
gpg --card-edit
> admin
# encrypted pin transport
> kdf-setup
# set pins
> passwd
```

To export keys to Yubikey:

``` shell
gpg --key-edit <key-id>
```

Then for each key, select it (`key <num>`) and run `keytocard`.

### Swapping desktop environments
There may be times (glares at Nvidia) when using Sway is not
viable. In these cases, you can manually swap desktop environments
within Fedora:
```shell
sudo dnf grouplist --hidden -v | grep environment # Lists desktop environments
sudo dnf swap @sway-desktop-environment @workstation-product-environment # Swaps sway for default desktop
sudo dnf group install kde-desktop-environment # Install another desktop environment alongside the current one

# Swap between SDDM/GDM
sudo systemctl disable sddm
sudo systemctl enable gdm
```

## Fixes
### Wayland flatpak electron apps
Flatpak electron apps generally don't work out of the box. To fix:
1. Go to the app in Flatseal
2. Ensure that access to the wayland socket is granted
3. Add the environment variable `ELECTRON_OZONE_PLATFORM_HINT=wayland`
