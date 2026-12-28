{ ... }:

{
  services.fprintd.enable = true;
  services.fprintd.enablePam = false;
  security.pam.services.polkit-1.fprintAuth = true;
}
