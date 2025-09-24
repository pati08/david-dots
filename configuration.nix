{ pkgs
, inputs
, profilePath
, hwConfigPath
, ...
}:
let
  hyprlandFlake = inputs.hyprland.packages."${pkgs.system}".default;
in
{
  imports = [
    profilePath
    hwConfigPath
  ];
  programs = {
    virt-manager.enable = true;
    nix-ld.enable = true;
    steam = {
      enable = true;
      package = with pkgs; steam.override { extraPkgs = pkgs: [ attr ]; };
    };
    fish.enable = true;
    adb.enable = true;
  };
  services = {
    blueman.enable = true;
    ollama.enable = true;
    xserver = {
      enable = true;
      xkb = {
        layout = "us";
        variant = "";
      };
    };
    displayManager.sddm.enable = true;
    printing = {
      enable = true;
      drivers = [ ];
    };
    pipewire = {
      enable = true;
      wireplumber.enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;
    };
    libinput.enable = true;
    dbus.enable = true;
  };
  virtualisation = {
    libvirtd.enable = true;
  };
  users = {
    groups = {
      docker.members = [ "david" ];
      wireshark.members = [ "david" ];
      kvm.members = [ "david" ];
      adbusers.members = [ "david" ];
    };
    users.patrick = {
      isNormalUser = true;
      description = "David Watts";
      extraGroups = [ "networkmanager" "wheel" ];
      packages = [ ];
      uid = 1000;
      shell = pkgs.fish;
    };
    defaultUserShell = pkgs.fish;
  };
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
  };
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.jetbrains-mono
    nerd-fonts.dejavu-sans-mono
    font-awesome_5
  ];
  nix.settings = {
    # enable flakes
    experimental-features = [ "nix-command" "flakes" ];
    allowed-users = [ "patrick" ];
  };
  networking = {
    hostName = "david-laptop";
    firewall.allowedTCPPorts = [ 443 80 ];
    networkmanager = {
      enable = true;
      wifi = {
        backend = "iwd";
        macAddress = "random";
      };
    };
  };
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 16 * 1024;
    }
  ];
  security = {
    rtkit.enable = true;
    pam.services.swaylock = { };
  };
  time.timeZone = "America/New_York";
  i18n = {
    defaultLocale = "en_US.UTF-8";

    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };
  nixpkgs = {
    config.allowUnfree = true;
  };

  environment.systemPackages = with pkgs; [
    iwd
    pulseaudioFull
    gcc
    libsForQt5.qt5ct
    libva
    inotify-tools
    libnotify
    pkg-config
    fish
    libinput
    lxqt.lxqt-policykit
    openssl
    openssl.dev
  ];
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  system.stateVersion = "23.11";
}
