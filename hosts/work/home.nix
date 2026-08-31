{ pkgs, ... }:
{
  targets.genericLinux.enable = true;

  home.username = "jesus";
  home.homeDirectory = "/home/jesus";

  nixpkgs = {
    config.allowUnfree = true;
  };

  imports = [
    ../../applications/git.nix
    ../../applications/kitty.nix
    ../../applications/opencode.nix
    ../../applications/sbt.nix
    ../../applications/zellij.nix
    ../../applications/zsh
  ];

  catppuccin = {
    enable = true;
    flavor = "frappe";
  };

  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    awscli2
    neovim

    # Fonts
    nerd-fonts.iosevka-term
    (iosevka-bin.override { variant = "SGr-IosevkaTerm"; })
    (iosevka-bin.override { variant = "Aile"; })
  ];

  programs.home-manager.enable = true;
  programs.jq.enable = true;

  home.stateVersion = "26.05";
}
