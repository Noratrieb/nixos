{ pkgs, config, ... }:


let
  pkg = (import
    (pkgs.fetchFromGitHub {
      owner = "Noratrieb";
      repo = "colouncher";
      rev = "e5d40ce812749845a84c6abf8a3a7db247da98b1";
      hash = "sha256-rYgBN1A2sVCBqXc1UwGZ2hokaVp+3wwC5yZK6hyyI3U=";
    }))
    { inherit pkgs; };
in
{
  systemd.user.services.colouncher = {
    Unit = {
      Description = "Color-based program-launching wallpaper for Wayland";
      PartOf = [
        config.wayland.systemd.target
      ];
      After = [ config.wayland.systemd.target ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };
    Service = {
      ExecStart = pkgs.lib.getExe pkg;
      Restart = "on-failure";
      Type = "notify";
      Environment = [
        "LD_LIBRARY_PATH=${pkgs.lib.makeLibraryPath [pkgs.vulkan-loader]}"
      ];
    };

    Install.WantedBy = [
      config.wayland.systemd.target
    ];
  };
}
