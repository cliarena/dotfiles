{
  config,
  lib,
  pkgs,
  ...
}:
let
  module = "_boot_amd";
  description = "AMD boot";
  inherit (lib) mkEnableOption mkIf;
in
{
  options.${module}.enable = mkEnableOption description;

  config = mkIf config.${module}.enable {

    boot = {
      # blacklistedKernelModules = [
      #   "k10temp" # conflicts with zenpower
      # ];
      extraModulePackages = [
        # config.boot.kernelPackages.zenpower # add zenpower
        # config.boot.kernelPackages.zenergy # add zenergy
      ];
      kernelPackages = pkgs.linuxPackages_latest;
      kernelParams = [
        "video=1920x1080"

        "transparent_hugepage=always"
        "nvme.poll_queues=4" # Allocates 4 dedicated NVMe hardware poll queues for IORING_SETUP_IOPOLL
      ];
      initrd = {
        availableKernelModules = [
          "xhci_pci"
          "usbhid"
          "uas"
          "usb_storage"
        ];
      };
      kernelModules = [
        "uinput"
        "kvm-amd" # support virtual machine acceleration
        "intel_rapl_common" # needed by scaphandre prometheus exporter
        # need for nomad iptables
        "iptable_nat"
        "iptable_filter"
        "xt_nat"
        "xt_mark"
        "xt_comment"
        "xt_multiport"
        # "zenpower" # provide cpu power usage
        # "zenergy" # provide cpu power usage
      ];
      kernel.sysctl = {
        "kernel.randomize_va_space" = 0; # Security risk. but needed to reduce code benchmarking noise/deviations
        "vm.swappiness" = 10;
        # set the kernel parameters necessary to let us forward packets
        ## TODO: only needed for router need to refactor to not add it to other hosts
        "net.ipv4.conf.all.forwarding" = true;
        "net.ipv6.conf.all.forwarding" = true;
      };

      loader = {
        timeout = 1;
        efi = {
          canTouchEfiVariables = true;
        };
        systemd-boot = {
          enable = true;
          memtest86.enable = true;
        };
      };
    };
    services.udev.extraRules = ''
      KERNEL=="uinput", SUBSYSTEM=="misc", OPTIONS+="static_node=uinput", TAG+="uaccess"
    '';

  };
}
