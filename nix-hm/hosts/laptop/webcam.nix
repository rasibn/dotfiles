{pkgs, ...}: {
  # HP FHD webcam (30c9:00d3): punchier image tuning, applied whenever it appears.
  services.udev.extraRules = ''
    SUBSYSTEM=="video4linux", KERNEL=="video*", ATTR{index}=="0", ATTRS{idVendor}=="30c9", ATTRS{idProduct}=="00d3", RUN+="${pkgs.v4l-utils}/bin/v4l2-ctl -d $devnode -c contrast=40,saturation=76,sharpness=2,backlight_compensation=1"
  '';
}
