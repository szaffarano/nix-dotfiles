{
  config,
  lib,
  ...
}: let
  feature_name = "tlp";

  enabled = builtins.elem feature_name config.nixos.custom.features.enable;
in {
  config = {
    services = lib.mkIf enabled {
      tlp = {
        enable = true;
        settings = {
          # Default mode (auto-switch)
          TLP_DEFAULT_MODE = "AC";
          TLP_PERSISTENT_DEFAULT = 0;

          # CPU scaling
          CPU_SCALING_GOVERNOR_ON_AC = "performance";
          CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
          CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";
          CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";

          # Intel P-state performance limits
          CPU_MIN_PERF_ON_AC = 0;
          CPU_MAX_PERF_ON_AC = 100;
          CPU_MIN_PERF_ON_BAT = 0;
          CPU_MAX_PERF_ON_BAT = 80;

          # Turbo Boost / HWP dynamic boost
          CPU_BOOST_ON_AC = 1;
          CPU_BOOST_ON_BAT = 0;
          CPU_HWP_DYN_BOOST_ON_AC = 1;
          CPU_HWP_DYN_BOOST_ON_BAT = 0;

          # Platform profile (choices: cool quiet balanced performance)
          PLATFORM_PROFILE_ON_AC = "performance";
          PLATFORM_PROFILE_ON_BAT = "balanced";

          # Disk and PCIe
          DISK_APM_LEVEL_ON_AC = 254;
          DISK_APM_LEVEL_ON_BAT = 128;
          SATA_LINKPWR_ON_AC = "max_performance";
          SATA_LINKPWR_ON_BAT = "min_power";
          AHCI_RUNTIME_PM_ON_BAT = "auto";

          PCIE_ASPM_ON_AC = "default";
          PCIE_ASPM_ON_BAT = "powersupersave"; # powersave?

          # Runtime power management
          RUNTIME_PM_ON_AC = "on";
          RUNTIME_PM_ON_BAT = "auto";

          # WiFi / audio
          WIFI_PWR_ON_AC = "off";
          WIFI_PWR_ON_BAT = "on";
          SOUND_POWER_SAVE_ON_AC = 0;
          SOUND_POWER_SAVE_ON_BAT = 1;

          # USB autosuspend
          USB_AUTOSUSPEND = 1;
        };
      };

      # conflicts with TLP
      power-profiles-daemon.enable = false;
      thermald.enable = true;
    };

    # powertop --auto-tune (enabled by the laptop feature) fights with TLP
    powerManagement.powertop.enable = lib.mkIf enabled (lib.mkForce false);

    nixos.custom.features.register = feature_name;
  };
}
