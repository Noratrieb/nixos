# This is your system's configuration file.
# Use this to configure your system environment (it replaces /etc/nixos/configuration.nix)

{ inputs, lib, config, pkgs, ... }: {
  # You can import other NixOS modules here
  imports = [
    # If you want to use modules from other flakes (such as nixos-hardware):
    # inputs.hardware.nixosModules.common-cpu-amd
    # inputs.hardware.nixosModules.common-ssd

    inputs.niri.nixosModules.niri
    inputs.clippyboard.nixosModules.default
  ];

  nixpkgs = {
    overlays = [
      # If you want to use overlays exported from other flakes:
      # neovim-nightly-overlay.overlays.default
      inputs.nur.overlays.default
      inputs.niri.overlays.niri
      # final: prev: {
      #  curl = prev.curl.override {
      #    # vquic is sad right now.
      #    # http3Support = true;
      #  };
      # )
    ];
    config = {
      allowUnfree = true;
      nvidia.acceptLicense = true;
    };
  };

  nix = {
    # This will add each flake input as a registry
    # To make nix3 commands consistent with your flake
    registry = lib.mapAttrs (_: value: { flake = value; }) inputs;

    # This will additionally add your inputs to the system's legacy channels
    # Making legacy nix commands consistent as well, awesome!
    nixPath = lib.mapAttrsToList (key: value: "${key}=${value.to.path}") config.nix.registry;

    settings = {
      # Enable flakes and new 'nix' command
      experimental-features = [ "nix-command" "flakes" ];
      # Deduplicate and optimize nix store
      auto-optimise-store = true;
    };
  };

  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Zurich";

  i18n.defaultLocale = "en_US.UTF-8";

  # Bootloader.
  # boot.loader.systemd-boot.enable = true;

  boot.binfmt = {
    emulatedSystems = [ /*"wasm32-wasi"*/ "aarch64-linux" ]; # https://github.com/NixOS/nixpkgs/issues/444423
    preferStaticEmulators = true; # required to work with podman (apparently)
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
    "net.ipv6.conf.all.forwarding" = 1;
    # 100 seems to be a good value for SSDs https://chrisdown.name/2018/01/02/in-defence-of-swap.html,
    # as anon and file pages are equally expensive so 100 balances them out.
    "vm.swappiness" = 100;
    # 340 is 0x154, which enables Rqs
    # - n (denice RT tasks)
    # - e (SIGTERM everyone but PID 1)
    # - i (same but SIGKILL)
    # - f (hallucinate OOM and kill one unlucky motherfucker)
    # - s (Sync Em All 1989)
    # - k (ghetto Ctrl+Alt+Del-to-log-in)
    # - r (unraw)
    "kernel.sysrq" = 340;
  };

  # Enable the Wayland windowing system.
  services.displayManager.gdm.enable = true;
  services.desktopManager = {
    gnome = {
      enable = true;
      extraGSettingsOverridePackages = [ pkgs.mutter ];
    };
  };
  services.xserver = {
    enable = true;
    desktopManager.wallpaper.mode = "fill";

    # Configure keymap in X11
    xkb = {
      layout = "ch";
      variant = "";
    };

    # mouse settings
    # https://unix.stackexchange.com/questions/58900/how-to-scroll-the-screen-using-the-middle-click
    #libinput.mouse = {
    #  scrollMethod = "button";
    #  # 2=middle mouse button
    #  scrollButton = 2;
    #};
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true; # for games stores??
    extraPackages = with pkgs; [
      libva-vdpau-driver # i have no idea what this is doing lol
    ];
  };

  niri-flake.cache.enable = false;
  programs.niri = {
    enable = true;
    package = pkgs.niri;
  };
  services.displayManager.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk pkgs.xdg-desktop-portal-gnome pkgs.gnome-keyring ];
  services.gnome = {
    gcr-ssh-agent.enable = true;
  };
  programs.waybar.enable = true;

  # something is wrong https://github.com/NixOS/nixpkgs/issues/477219
  services.speechd.enable = lib.mkForce false;

  # lol what https://github.com/NixOS/nixpkgs/issues/462935
  systemd.user.services.orca.wantedBy = lib.mkForce [ ];

  services.clippyboard.enable = true;

  services.flatpak.enable = true;

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  console.keyMap = "sg";

  # do you even print bro? have you ever printed bro? don't cups me bro.
  services.printing.enable = false;

  services.earlyoom = {
    enable = true;
    enableNotifications = true;
    # as soon as it starts swapping its SO over (hm)
    freeSwapThreshold = 90;
  };

  # Shows notification for `net.nuetzlich.SystemNotifications.Notify` D-Bus messages
  services.systembus-notify.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;


    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [ fira-code monaspace font-awesome ];
  };

  users = {
    users = {
      nora = {
        uid = 1000;
        isNormalUser = true;
        home = "/home/nora";
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG0n1ikUG9rYqobh7WpAyXrqZqxQoQ2zNJrFPj12gTpP"
          "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAAJouXlyfNoFTUvXDTxPRr2xcKZzhlsRbar9KhK0NB3SzRWgJpLhO0EGtpXFR1VBn1ElOijSvWG+ZEujpxArvOXqK0DlvbuKi+6cifijUHp2wEpBFFXBo1UJFpf5hYF4YnTuQSCP/FBxKBXaqnJ9GO0rWSOGhdf/jLab/GctusfCo/1uA/sqqpTuBmJu4tsSR3ZsBQ3vhBMahJITY76MRlvMHp56EYlPNN7VccLrEPM4uOQ0vmvnBfvvfx4RzkFrZUtyEeOqovT2fO/X4nxBatwTJznmRvMIYI/XPvCCvGAI4I/kialQ1oMa/m6lUACMdNkM2cwl0HFrgMVgM/OA52zeAgCN/TnbTcdJG8tllJrCziAX7fuykb75cSktB4+lH4UMD5xC1uugHExB5uxNKP62qscXq9Dn7KeAUSltieuGw0q4gyy7cdU9ACEumeqd+yKfI7NzP+JWIfFY+szxg0+MXu6omZ/pjvKWB/1EaM8kcDfVbKElQ+wMvoZL/jei6UZ42Bgk+FJEXBxS0CkFUfRb23pEmhxulW14NgCdRYazz0GMhP/+v2UoKuPx6l+2IYzmmq66m73qOVJXfimPfuf6R51qpymiKWlSfOearZF3jLMWrynTGs4h6gmzYzlHYwpykLaJDWwZT3DpBxvxJw5Iaa1PXd2LAMI6L87xHiLxhhY0VTUggYFx1EG4eqclNhP8yLWDShOSa2BKP0yZZ0MJiUS7HOPRInYSFqtRWsl6qbqzSe44OIog9UpLlZTFseXB4xyG1W8Oy4MiWztPbCEkDEujcs+QhkWCjyk2KmZ2s+dbSqsmgDJyFt8f9KaFMp11nPSxu2A4wZPmIPXr+dm+4Kqp2WLe9i9M8J/Iqj1B85kfoh0fb3k0lFyHxnLKuDcbqr/OAZDqZTnLExY/XkScMJuUkQMJA6AooeMrpsyTjqbOxEhOkRca1BLB07AA3WVnwIpPXlACrsMot9cZ6YbXJ+tX7zj65hYydSLH8kiFSZnSyrUDPqxnqtT+cpvB5m/CSj9Tl6VO35Jo+ojm5+n7qZCXyRHmvXl6d4tyVfjvWUZyKUALF3I2CnPZq1aUUa5WALRg6TwLkhrwuFMJfRskdTHxgulf1YSRZGesE1Kp/8ArOstzUBbGlGwjKKwElMFTGKp5qKKGlN6gGxriGUOOfVgmjn8mLxkpzDVMr6AYdodatO1bs9B3JhWGttNmSJj34U1VzOv/gy6CCs/VxdgezBqNanbT/0R+h8fnwjJQWz+nPPdFQTwrIfoMM8kUA3cl8kUX7HJ7zAvj5HbeIhSNOjZ8gl3I3wEWprQxrVskwzfpw8jSaubpWwcHy93RaKRZUHjHHCgiC5+J1o0x+4Lj+wTtt81huOtYFXrJrnsz+qFHEolbtDR+clVqptcjYYwzcrA5GV0sJmpvQPlOgyGRF2lf4wmRIPEg1lEluPwgf4LiCU/TDf186Zgd05uZxm33w2nQlo2jjdNPMej6GVyARQ+iLvDMqJWV1naYRxJ4Tx/T8/Dw8vvpC4io9APiLU7tRcsl7wZamaAPRlPX+4dJ29kXgq4DUh7x7NfremFdVVnALLF3lnwT91KXLHzMy6/V14Qmq6VrS2xWZL6nI5VE9Zwbe9/iBPVYXqthJgB2rUu+EFKctIUe2Vy2cgo7SYSUZBOZ1XV/ejPh5UDlKYT2StDL6f2FESUoT4dKcrxlIq/qpW4xp1PvrXdFX5KXCtOeFHRS8NR9qxmqruJI8TTpJb/xpqXkS79h7w8SpXiZlvGe8IRKSWxSNYzTNuehm nora@nixos"
        ];
        extraGroups = [ "wheel" "networkmanager" "audio" "libvirtd" "docker" "wireshark" ];
        packages = with pkgs; [
          vscode
          chromium
        ];
        shell = pkgs.fish;
      };
    };
    extraGroups = {
      vboxusers = {
        members = [ "nora" ];
      };
    };
  };

  systemd.user = {
    services.regenerate-bsod-lockscreen = {
      description = "Regenerate the lock screen image";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = lib.getExe (import ./bsod { inherit pkgs lib; });
      };
    };
    timers.regenerate-bsod-lockscreen = {
      description = "Regenerate the lock screen image";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        Unit = "regenerate-bsod-lockscreen.service";
        OnBootSec = "10s";
        OnUnitActiveSec = "60s";
        AccuracySec = "5s";
      };
    };
  };

  xdg.mime.defaultApplications = {
    "text/html" = "firefox.desktop";
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
  };
  # This is apparently used by Electron? Maybe not anymore.
  environment.sessionVariables.DEFAULT_BROWSER = lib.getExe pkgs.firefox;

  environment.enableDebugInfo = true;
  environment.systemPackages = with pkgs; [
    tailscale
    vim
    wget
    curl
    # for firefox-nightly
    # inputs.firefox.packages.${pkgs.system}.firefox-nightly-bin
    firefox
    git
    perf
    fish
    unzip
    (steam.override {
      extraPkgs = pkgs: [ mesa-demos ]; # i have no idea what this is doing lol
    }).run
    # Wine for 32 and 64 bit applications
    wineWow64Packages.stable
    virt-manager
    podman
    fastfetch
    podman-compose
    man-pages
    man-pages-posix
    bpftrace
    file
    comma
    alacritty
    fuzzel
    xwayland-satellite
    mpv
    wl-mirror
    signal-desktop
    brightnessctl # used by the niri config
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  services.syncthing = {
    enable = true;
    user = "nora";
    dataDir = "/home/nora";
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    extest.enable = true; # for potentially working controllers
  };

  programs.fish = {
    enable = true;
  };

  programs.java.enable = true;

  programs.wireshark = {
    enable = true;
    dumpcap.enable = true;
  };


  services.tailscale = {
    enable = true;
    useRoutingFeatures = "both";
  };

  programs.nix-ld = {
    # i love programs that work
    enable = true;
  };

  virtualisation = {
    libvirtd = {
      enable = true;
      qemu = {
        # enable TPM emulation
        swtpm.enable = true;
      };
    };
    podman = {
      enable = true;
      defaultNetwork.settings.dns_enabled = true;
    };
    docker.enable = true;
    virtualbox.host = {
      enable = false; # failed to build?
    };
  };

  hardware.enableAllFirmware = true;

  networking.firewall = {
    trustedInterfaces = [ "tailscale0" ];
    allowedUDPPorts = [ config.services.tailscale.port ];
    allowedTCPPorts = [
      /*SSH*/
      22
      11434
    ];

    # https://github.com/tailscale/tailscale/issues/4432#issuecomment-1112819111
    checkReversePath = "loose";
  };

  system.nixos.distroName = "🏳️‍⚧️";
}
