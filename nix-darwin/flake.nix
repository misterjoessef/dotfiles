#darwin-rebuild switch --flake ~/.config/nix-darwin
#darwin-rebuild switch --flake ./nix-darwin
#cd nix-darwin && darwin-rebuild switch --flake ".#Misters-Mac-mini"
#https://mynixos.com/nix-darwin/option/system.defaults.finder.AppleShowAllExtensions
#https://search.nixos.org/packages
#nix-collect-garbage -d
{
  description = "Mister Joessef nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:LnL7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";
  };

  outputs =
    inputs@{
      self,
      nix-darwin,
      nixpkgs,
      nix-homebrew,
    }:
    let
      configuration =
        { pkgs, config, ... }:
        {
          nixpkgs.config.allowUnfree = true;
          
          # Set the primary user (REQUIRED for user-specific configurations)
          system.primaryUser = "misterjoessef";
          
          # List packages installed in system profile. To search by name, run:
          # $ nix-env -qaP | grep wget
          environment.systemPackages = [
            pkgs.act
            pkgs.aerospace
            pkgs.awscli2
            pkgs.bun
            pkgs.cloc
            pkgs.cloudflared
            pkgs.ffmpeg_7
            pkgs.iterm2
            pkgs.gh
            pkgs.git-lfs
            pkgs.glow
            pkgs.mkalias
            pkgs.neovim
            pkgs.ngrok
            pkgs.notion-app
            pkgs.nodejs_22
            #pkgs.oh-my-zsh
            pkgs.oh-my-posh
            pkgs.ollama
            pkgs.onnxruntime
            #pkgs.open-webui
            #pkgs.pyenv
            pkgs.python313
            pkgs.python313Packages.litellm
            pkgs.ripgrep
            pkgs.tmux
            pkgs.twine
            pkgs.rustfmt
            pkgs.rustc
            pkgs.cargo
            pkgs.rust-analyzer   # optional: editor LSP for neovim/VS Code
            pkgs.uv
            pkgs.yt-dlp
          ];

          homebrew = {
            enable = true;
            # onActivation.autoUpdate / onActivation.upgrade are deliberately left off:
            # - autoUpdate: Homebrew's auto-update inside activation makes brew bundle lose track of `mas`
            #   ("Unable to install <app>. mas installation failed."), failing the rebuild.
            # - upgrade: makes brew bundle call `mas upgrade`, which needs root in mas 7+.
            # Brews/casks are updated + upgraded by update-nix.sh instead (`brew upgrade` auto-updates first).
            taps = [
              "deskflow/tap"
            ];
            brews = [
              "cocoapods" # iOS libraries for mltask-mobile
              "mas"
              "stripe-cli"
              "typescript"
              "pulumi"
            ];
            casks = [
              "android-studio" # Android emulator for mltask-mobile
              "zulu@17" # Java 17, builds the Android app
              "adobe-acrobat-pro"
              "blender"
              "bridge" # used for epic games asset
              "deskflow/tap/deskflow" # keyboard/mouse sharing, fully-qualified so nix-darwin trusts it
              "rectangle"
              "visual-studio-code"
              "grok-build-app" # Cursor (X's AI code editor), the cask was renamed from "cursor"
              "grok-build" # their CLI (grok, agent), same binary as https://x.ai/cli/unified/install.sh
              "docker-desktop"
              "google-chrome"
              "discord"
              "epic-games"
              "protonvpn"
              "raycast"
              "github"
              "ollama-app"
              "miniconda" # used for comfy ui
              #"nvidia-geforce-now" # used for cloud gaming
              "obs"
              "spotify"
              "stats"
              "steam"
              "unity-hub"
              "zoom"
            ];
            masApps = {
              "Capcut" = 1500855883;
              #"Messenger" = 1480068668; #deprecated
              "MindNodeClassic" = 1289197285;
              "Slack" = 803453959;
              "Telegram" = 747648890;
              "Trello" = 1278508951;
              "Xcode" = 497799835;
            };
          };

          fonts.packages = [
            pkgs.nerd-fonts.jetbrains-mono
            pkgs.nerd-fonts.hack
          ];

          # FIXED: Use system.activationScripts.applications instead of postUserActivation
          # This creates symlinks for Nix applications to be indexed in Spotlight
          system.activationScripts.applications.text = ''
            apps_source="${config.system.build.applications}/Applications"
            moniker="Nix Trampolines"
            app_target_base="/Users/${config.system.primaryUser}/Applications"
            app_target="$app_target_base/$moniker"
            mkdir -p "$app_target"
            ${pkgs.rsync}/bin/rsync --archive --checksum --chmod=-w --copy-unsafe-links --delete "$apps_source/" "$app_target"
            echo "Updating Mac App Store apps..."
            # mas 7+ run as root needs SUDO_UID/SUDO_GID to know which user's App Store to use, and
            # darwin-rebuild's root activation doesn't pass them through ("Failed to get sudo uid").
            # Non-fatal so an App Store hiccup can't abort the rest of the rebuild.
            SUDO_UID=$(/usr/bin/id -u ${config.system.primaryUser}) \
            SUDO_GID=$(/usr/bin/id -g ${config.system.primaryUser}) \
              /opt/homebrew/bin/mas upgrade \
              || echo "warning: mas upgrade failed, continuing rebuild" >&2
          '';

          #configuring system defaults
          #https://mynixos.com/nix-darwin/options/system
          system.defaults = {
            dock = {
              autohide = true;
              expose-group-apps = true;
              largesize = 32;
              magnification = true;
              minimize-to-application = false;
              mru-spaces = false;
              orientation = "left";
              show-process-indicators = true;
              show-recents = false;
              static-only = true;
              tilesize = 16;
            };

            finder = {
              _FXShowPosixPathInTitle = false;
              AppleShowAllExtensions = true;
              FXDefaultSearchScope = "SCcf";
              ShowStatusBar = true;
              ShowPathbar = true;
              NewWindowTarget = "Home";
            };
            #todo add new finder window opens in home when implemented

            loginwindow.GuestEnabled = false;

            menuExtraClock = {
              ShowDate = 1;
              ShowSeconds = true;
              ShowDayOfMonth = true;
              ShowDayOfWeek = true;
            };

            screensaver.askForPassword = true;
            screensaver.askForPasswordDelay = 10;

            NSGlobalDomain = {
              _HIHideMenuBar = true;
            };
          };

          # Necessary for using flakes on this system.
          nix.settings.experimental-features = "nix-command flakes";

          # Enable alternative shell support in nix-darwin.
          # programs.fish.enable = true;

          #      programs.oh-my-posh.enable = true;

          # Set Git commit hash for darwin-version.
          system.configurationRevision = self.rev or self.dirtyRev or null;

          # Used for backwards compatibility, please read the changelog before changing.
          # $ darwin-rebuild changelog
          system.stateVersion = 5;

          # The platform the configuration will be used on.
          nixpkgs.hostPlatform = "aarch64-darwin";
        };
    in
    {
      # Build darwin flake using:
      # $ darwin-rebuild build --flake .#Misters-Mac-mini
      darwinConfigurations."Misters-Mac-mini" = nix-darwin.lib.darwinSystem {
        modules = [
          configuration
          nix-homebrew.darwinModules.nix-homebrew
          {
            nix-homebrew = {
              enable = true;

              # Apple Silicon Only: Also install Homebrew under the default Intel prefix for Rosetta 2
              enableRosetta = true;

              # User owning the Homebrew prefix
              user = "misterjoessef";
            };
          }
        ];
      };

      # Expose the package set, including overlays, for convenience.
      darwinPackages = self.darwinConfigurations."Misters-Mac-mini".pkgs;
    };
}