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
      cudaSupport = true;
    };
  };

  home = {
    username = "dominicm";
    homeDirectory = "/home/dominicm";
  };

  # Services
  services.syncthing.enable = true;

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      clock-show-weekday = "true";
      document-font-name = "Noto Sans Medium 11";
      font-name = "Noto Sans Medium 11";
      monospace-font-name = "Fira Code Medium 11";
      font-antialiasing = "rgba";
      font-hinting = "slight";
    };
    "org/gnome/mutter" = {
      # Add "scale-monitor-framebuffer" to enable fractional scaling
      experimental-features = [ ];
    };
  };

  # Add stuff for your user as you see fit:
  # programs.neovim.enable = true;
  home.packages = with pkgs; [
    # Applications
    audacity
    calibre
    element-desktop
    ffmpeg
    gimp
    handbrake
    inkscape
    koreader
    libreoffice
    mpv
    nyxt
    obs-studio
    obsidian
    okular
    pdfmixtool
    signal-desktop
    speedcrunch
    spotify
    steam
    thunderbird
    todoist-electron
    tor-browser-bundle-bin
    vlc
    xournalpp
    zotero

    # Fonts
    fira-code
    noto-fonts

    # Utilities
    btop
    fd
    gnome.gnome-screenshot
    htop
    neofetch
    ripgrep
    ripgrep-all
    trash-cli
    yubikey-manager
    yubikey-personalization

    # Networking
    mullvad-vpn

    # Coding
    android-tools
    bear
    cargo
    clang-analyzer
    clang-tools
    cmake
    gcc
    gdb
    gnumake
    go
    ninja
    nodejs
    perl
    python3
    rustc
    sbcl
    zeal
    helix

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
    flameshot # org screenshots
    gnuplot # org plots
    imagemagick # mu4e org messages
    sqlite # org roam
    wordnet # offline dictionary
  ];

  # Mail
  accounts.email.accounts = {
    personal = {
      address = "dom@dominicm.dev";
      userName = "dom@dominicm.dev";
      realName = "Dominic Martinez";
      primary = true;
      gpg = {
        signByDefault = true;
        key = "44F2D37ED666838793A3CCD1A3DCD91F4C759B63";
      };
      imap.host = "imap.migadu.com";
      smtp.host = "smtp.migadu.com";
    };
    signup = {
      address = "su@dominicm.dev";
      userName = "su@dominicm.dev";
      realName = "Dominic Martinez";
      imap.host = "imap.migadu.com";
      smtp.host = "smtp.migadu.com";
    };
  };

  # Shell
  programs.direnv.enable = true;
  programs.zoxide.enable = true;
  programs.fzf.enable = true;
  programs.starship.enable = true;
  programs.fish = {
    enable = true;
    plugins = [
      {
        name = "fzf-fish";
        src = pkgs.fishPlugins.fzf-fish.src;
      }
      {
        name = "done";
        src = pkgs.fishPlugins.done.src;
      }
    ];
  };
  programs.nushell.enable = true;
  programs.foot = {
    enable = true;
    server.enable = true;
  };

  # Development
  programs.java.enable = true;

  # Enable home-manager and git
  programs.home-manager.enable = true;
  programs.git = {
    enable = true;
    difftastic.enable = true;
    userEmail = "dom@dominicm.dev";
    userName = "Dominic Martinez";
    signing = {
      key = null; # Choose by author
      signByDefault = true;
    };
    extraConfig = {
      init.defaultBranch = "main";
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
      ".#*"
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
