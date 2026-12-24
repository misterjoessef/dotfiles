nix-collect-garbage --delete-older-than 30d
nix flake update
brew upgrade  # upgrade Homebrew brews + casks (nix-darwin only installs missing ones)
