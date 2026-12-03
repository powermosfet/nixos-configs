{
  config,
  pkgs,
  ...
}:

{
  imports = [
    ../../module/zellij
  ];

  users.users.asmund = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAluxxVG0IrvHd6hAbSgK88Bwlt0u9/nhnB4adebCAnq asmund@asmund-conta"
    ];
  };

  # any maching with my user should have these basic tools
  environment.systemPackages = with pkgs; [
    curl
    jq
    visidata
    octave
    htop
  ];

  programs.zsh = {
    enable = true;
    shellAliases = {
      ll = "ls -l";
      la = "ls -la";
      ls = "ls --color=tty";
      conf = "sudo vi /etc/nixos/configuration.nix";
      rebuild = "sudo nixos-rebuild switch";
    };
  };
}
