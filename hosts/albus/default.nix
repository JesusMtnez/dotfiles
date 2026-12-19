{
  pkgs,
  latestPkgs,
  lib,
  nix-vscode-extensions-overlay,
  ...
}:
{
  nixpkgs = {
    config.allowUnfree = true;
    config.packageOverrides = {
      jre = pkgs.jre25_minimal;
      jdk = pkgs.jdk25_headless;
    };
    overlays = [
      nix-vscode-extensions-overlay
    ];
  };

  imports = [
    ../../applications/code.nix
    ../../applications/direnv.nix
    ../../applications/git.nix
    ../../applications/kitty.nix
    ../../applications/opencode.nix
    ../../applications/neovim.nix
    ../../applications/sbt.nix
    ../../applications/zellij.nix
    ../../applications/zsh
  ];

  catppuccin = {
    autoEnable = true;
    enable = true;
    flavor = "frappe";
  };

  fonts.fontconfig.enable = true;

  programs = {
    autofirma.enable = true;
    autofirma.firefoxIntegration.profiles.default.enable = true;
    home-manager.enable = true;
    gpg.enable = true;
    java.enable = true;
    jq.enable = true;
    ssh = {
      enable = true;
      enableDefaultConfig = false;
    };
  };

  services.gpg-agent = {
    enable = true;
    defaultCacheTtl = 1800;
    enableSshSupport = true;
  };

  services.syncthing = {
    enable = true;
    tray = {
      enable = true;
      package = pkgs.syncthingtray;
    };
  };

  systemd.user.services.syncthingtray.Service.ExecStart =
    lib.mkForce "${pkgs.bash}/bin/bash -c '${pkgs.coreutils}/bin/sleep 5; ${pkgs.syncthingtray-minimal}/bin/syncthingtray --wait'";

  home.packages = with pkgs; [
    audacity
    latestPkgs.brave
    calibre
    firefox
    filezilla
    gimp-with-plugins
    latestPkgs.joplin-desktop
    kdePackages.kdenlive
    krita
    keepassxc
    transmission_4-qt
    vlc
    wl-clipboard
  ];

  services.flatpak = {
    uninstallUnmanaged = false;
    update.onActivation = true;
    update.auto.enable = true;
    update.auto.onCalendar = "daily";
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
      {
        name = "artcraft-oci";
        location = "https://getartcraft.com/artcraft-oci.flatpakrepo";
      }
    ];
    packages = [
      "com.discordapp.Discord"
      "com.github.ransome1.sleek"
      "com.spotify.Client"
      "io.dbeaver.DBeaverCommunity"
      "info.portfolio_performance.PortfolioPerformance"
      "org.libreoffice.LibreOffice"
      "org.telegram.desktop"
      {
        origin = "artcraft-oci";
        appId = "ai.storyteller.gridcraft";
      }
      {
        origin = "artcraft-oci";
        appId = "ai.storyteller.wordcraft";
      }
      {
        origin = "artcraft-oci";
        appId = "ai.storyteller.pdfcraft";
      }
    ];
    overrides.settings = {
      "ai.storyteller.gridcraft".Context.sockets = [ "!fallback-x11" ];
      "ai.storyteller.wordcraft".Context.sockets = [ "!fallback-x11" ];
      "ai.storyteller.pdfcraft".Context.sockets = [ "!fallback-x11" ];
    };
  };

  home.stateVersion = "26.11";
}
