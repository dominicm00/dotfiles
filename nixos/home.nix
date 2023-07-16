{ inputs, lib, config, pkgs, ... }: {
  # You can import other home-manager modules here
  imports = [
    # If you want to use home-manager modules from other flakes (such as nix-colors):
    # inputs.nix-colors.homeManagerModule

    # You can also split up your configuration and import pieces of it here:
    # ./nvim.nix
  ];

  nixpkgs = {
    # You can add overlays here
    overlays = [
      # If you want to use overlays exported from other flakes:
      # neovim-nightly-overlay.overlays.default

      # Or define it inline, for example:
      # (final: prev: {
      #   hi = final.hello.overrideAttrs (oldAttrs: {
      #     patches = [ ./change-hello-to-hi.patch ];
      #   });
      # })
    ];
    # Configure your nixpkgs instance
    config = {
      # Disable if you don't want unfree packages
      allowUnfree = true;
      # Workaround for https://github.com/nix-community/home-manager/issues/2942
      allowUnfreePredicate = (_: true);
    };
  };

  home = {
    username = "dominicm";
    homeDirectory = "/home/dominicm";
  };

  # Services
  services.syncthing = {
    enable = true;
    tray.enable = true;
  };

  # Add stuff for your user as you see fit:
  # programs.neovim.enable = true;
  home.packages = with pkgs; [
    # Applications
    firefox
    _1password-gui
    koreader
    pdfmixtool
    zotero
    speedcrunch
    libreoffice
    inkscape
    gimp
    vlc
    mpv
    handbrake
    ffmpeg
    audacity
    xournalpp
    calibre
    okular
    nyxt

    # Fonts
    fira-code
    noto-fonts

    # Utilities
    fd
    fzf
    ripgrep
    ripgrep-all
    yubikey-manager
    yubikey-personalization

    # Networking
    mullvad

    # Coding
    llvmPackages_16.libcxxClang
    cmake
    ninja
    gnumake
    gdb
    python3
    rustc
    cargo
    go
    perl
    sbcl
    android-tools
    zeal
    nodejs

    # Emacs packages
    ## Editing
    aspell
    aspellDicts.en
    aspellDicts.en-computers
    aspellDicts.en-science
    black
    editorconfig-core-c
    emacsPackages.vterm
    graphviz
    isort
    languagetool
    mu
    nixfmt
    pandoc
    proselint
    rust-analyzer
    rustfmt
    shellcheck
    texlive.combined.scheme-full
    html-tidy
    nodePackages.typescript
    nodePackages.bash-language-server
    nodePackages.pyright
    nodePackages.typescript-language-server
    nodePackages.yaml-language-server
    nodePackages.eslint
    nodePackages.stylelint
    nodePackages.js-beautify
    nodePackages.yarn
    nodePackages.prettier

    ## Mail
    gnutls
    isync

    ## Utilities
    flameshot            # org screenshots
    gnuplot              # org plots
    imagemagick          # mu4e org messages
    sqlite               # org roam
    wordnet              # offline dictionary
  ];

  # Services

  # Enable home-manager and git
  programs.home-manager.enable = true;
  programs.git = {
    enable = true;
    difftastic.enable = true;
    extraConfig = {
      init.defaultBranch = "main";
      user.signingKey = "44F2D37ED666838793A3CCD1A3DCD91F4C759B63";
      sendemail = {
        from = "Dominic Martinez <dom@dominicm.dev>";
        smtpserver = "smtp.migadu.com";
        smtpuser = "dom@dominicm.dev";
        smtpencryption = "ssl";
        smtpserverport = "465";
      };
      credential = {
        user = "dom@dominicm.dev";
        helper = "store";
      };
      github.user = "dominicm00";
      gitlab.user = "dominicm00";
    };
    ignores = [
      "*~"
      "*.elc"
      ".\#*"
      ".org-id-locations"
      "compile_commands.json*"
      ".cache/"
    ];
  };

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "23.05";
}
