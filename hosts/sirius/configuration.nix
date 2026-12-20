{ pkgs, lib, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  nix = {
    package = pkgs.nixVersions.latest;
    gc = {
      automatic = true;
      dates = "weekly";
      options = "-d";
    };
    settings = {
      auto-optimise-store = true;
    };
  };

  boot = {
    kernelModules = [ "kvm-intel" ];

    initrd.kernelModules = [
      "applespi"
      "spi_pxa2xx_platform"
      "spi_pxa2xx_pci"
      "intel_lpss_pci"
      "intel_lpss"
      "applesmc"
    ];

    extraModprobeConfig = ''
      options applespi fnmode=1 iso_layout=1
    '';

    loader = {
      systemd-boot.enable = true;
      systemd-boot.configurationLimit = 10;
      efi.canTouchEfiVariables = true;
    };

    supportedFilesystems = [ "ntfs" ];
  };

  # Replace the deprecated powerManagement commands from the nixos-hardware
  # macbook-pro-12-1 profile with a systemd-sleep hook.
  powerManagement.powerUpCommands = lib.mkForce "";
  powerManagement.powerDownCommands = lib.mkForce "";

  environment.etc."systemd/system-sleep/50-macbook-wifi" = {
    text = ''
      #!/bin/sh
      case "$1" in
        pre)
          ${pkgs.kmod}/bin/rmmod -f brcmfmac_wcc 2>/dev/null || true
          ${pkgs.kmod}/bin/rmmod brcmfmac 2>/dev/null || true
          ;;
        post)
          ${pkgs.kmod}/bin/modprobe brcmfmac || true
          ${pkgs.coreutils}/bin/sleep 2
          ${pkgs.systemd}/bin/systemctl restart NetworkManager.service || true
          ;;
      esac
    '';
    mode = "0755";
  };

  time.timeZone = "Europe/Madrid";

  networking = {
    hostName = "sirius";
    networkmanager.enable = true;
  };

  console.keyMap = "es";

  i18n.defaultLocale = "es_ES.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_ES.UTF-8";
    LC_IDENTIFICATION = "es_ES.UTF-8";
    LC_MEASUREMENT = "es_ES.UTF-8";
    LC_MONETARY = "es_ES.UTF-8";
    LC_NAME = "es_ES.UTF-8";
    LC_NUMERIC = "es_ES.UTF-8";
    LC_PAPER = "es_ES.UTF-8";
    LC_TELEPHONE = "es_ES.UTF-8";
    LC_TIME = "es_ES.UTF-8";
  };

  services.xserver = {
    enable = true;

    xkb.layout = "es";
    xkb.options = "ctrl:nocaps";
  };

  services.desktopManager.plasma6.enable = true;
  services.displayManager.plasma-login-manager.enable = true;

  hardware.graphics.enable = true;

  hardware.intelgpu.computeRuntime = "legacy";

  hardware.acpilight.enable = true;

  services.libinput.enable = true;

  environment.etc."libinput/local-overrides.quirks".text = ''
    [MacBook(Pro) SPI Touchpads]
    MatchName=*Apple SPI Touchpad*
    ModelAppleTouchpad=1
    AttrTouchSizeRange=200:150
    AttrPalmSizeThreshold=1100

    [MacBook(Pro) SPI Keyboards]
    MatchName=*Apple SPI Keyboard*
    AttrKeyboardIntegration=internal
  '';

  services.fwupd.enable = true;

  services.avahi = {
    enable = true;
    nssmdnsFull = true;
    nssmdns4 = true;
    nssmdns6 = true;
  };

  services.printing = {
    enable = true;
    drivers = [ pkgs.brlaser ];
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  hardware.bluetooth.enable = true;

  users.users.user = {
    isNormalUser = true;
    description = "Usuario";
    extraGroups = [
      "wheel"
      "network"
      "video"
    ];
    shell = pkgs.zsh;
  };

  environment.systemPackages = with pkgs; [
    brightnessctl
    kdePackages.kcalc
    kdePackages.isoimagewriter
    unrar
  ];

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa
    konsole
    oxygen
    plasma-browser-integration
  ];

  services.flatpak.enable = true;
  services.orca.enable = false;
  services.speechd.enable = false;

  programs = {
    appimage = {
      enable = true;
      binfmt = true;
    };
    dconf.enable = true;
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };
    kde-pim = {
      kmail = false;
      kontact = false;
      merkuro = false;
    };
  };

  system.stateVersion = "26.11";
}
