{
  config,
  pkgs,
  lib,
  flakeInputs,
  flakeInputs',
  selfLocation,
  ...
}:
let
  ni = config.muehml.nixosIntegration;
  ifNi = lib.mkIf ni;
  gui = config.muehml.guiApps;
  ifGui = lib.mkIf gui;
in
{
  imports = [
    ./bitwarden.nix
    ./direnv.nix
    ./email.nix
    ./firefox.nix
    ./ghostty.nix
    ./git.nix
    ./gnome.nix
    ./helix.nix
    ./nextcloud.nix
    ./nushell.nix
    ./ssh.nix
    ./reaper.nix
    ./wezterm.nix
    ./zellij.nix
  ];
  options = {
    muehml.nixosIntegration = lib.mkEnableOption "features that only make sense on NixOS";
    muehml.guiApps = lib.mkEnableOption "applications that don't run in a terminal";
  };
  config = {
    fonts.fontconfig.enable = true;

    programs.gh.enable = true;

    programs.bash.enable = true;
    programs.starship = {
      enable = true;
      enableBashIntegration = false;
    };
    programs.htop.enable = true;
    programs.nix-index.enable = true;
    programs.nix-index-database.comma.enable = true;
    programs.devenv = {
      enable = true;
      package = (
        pkgs.devenv.override {
          # https://github.com/NixOS/nixpkgs/issues/606560
          nixVersions = pkgs.nixVersions // {
            nixComponents_git = pkgs.nixVersions.nixComponents_git.overrideScope (
              finalScope: prevScope: { libgit2 = pkgs.libgit2; }
            );
          };
        }
      );
    };
    home.packages =
      with pkgs;
      [
        fd
        fira-code
        maple-mono.variable
        lsof
        nil
        pijul
        ripgrep
        wl-clipboard
        jjui
      ]
      ++ lib.optionals gui [
        denaro
        distrobox
        intel-gpu-tools
        libreoffice
        qpwgraph
      ];

    home.sessionVariables = {
      ## Wayland for Elecron apps
      ## broken as of 22-12-18
      # NIXOS_OZONE_WL = 1;
      ## Rust and Rustup in $XDG_DATA_HOME
      RUSTUP_HOME = "${config.xdg.dataHome}/rustup";
      CARGO_HOME = "${config.xdg.dataHome}/cargo";
    };

    home.sessionPath = [
      "${config.home.sessionVariables.CARGO_HOME}/bin"
    ];

    xdg.configFile."latexmk/latexmkrc".text = ''
      $pdf_previewer = 'xdg-open';
    '';

    nix = {
      registry = {
        nixpkgs = {
          exact = false;
          to = {
            type = "github";
            owner = "nixos";
            repo = "nixpkgs";
            rev = flakeInputs.nixpkgs.rev;
          };
        };

        bntr-outer.to = {
          type = "github";
          owner = "BurNiinTRee";
          repo = "nix-sources";
        };
        bntr.to = {
          type = "github";
          owner = "BurNiinTRee";
          repo = "nix-sources";
          dir = "modules";
        };
        flake-parts.to = {
          type = "github";
          owner = "hercules-ci";
          repo = "flake-parts";
        };
      };
      package = lib.mkIf (!ni) pkgs.nix;
      settings =
        let
          emptyFlakeRegistry = pkgs.writeText "flake-registry.json" (
            builtins.toJSON {
              flakes = [ ];
              version = 2;
            }
          );
        in
        {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          sandbox = true;
          connect-timeout = 5;
          log-lines = 25;
          min-free = 54534824;
          fallback = true;
          warn-dirty = false;
          auto-optimise-store = true;
          max-jobs = 6;
          flake-registry = emptyFlakeRegistry;
          netrc-file = "${config.home.homeDirectory}/.config/nix/netrc";
          extra-substituters = [ "https://attic.muehml.eu/ci" ];
          extra-trusted-public-keys = [ "ci:pGN5GUIYtBiawlMyFIapGrGbUT8N1misYuS6iW90neU=" ];
        };
    };

    home = {
      stateVersion = "23.05";
      homeDirectory = lib.mkIf (!ni) "/home/user/";
      username = lib.mkIf (!ni) "user";
    };

    programs.home-manager.enable = lib.mkIf (!ni) true;

    targets.genericLinux.nixGL = {
      packages = lib.mkIf (!ni) flakeInputs'.nixgl.packages;
      defaultWrapper = "mesa";
      installScripts = [ "mesa" ];
    };
  };
}
