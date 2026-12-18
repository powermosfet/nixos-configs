{ config, ... }:

let
  hostname = "tabell.berge.id";
  grist = config.services.grist;
in
{
  imports = [ ../acme ];

  services.grist = {
    enable = true;
    environment.APP_HOME_URL = "https://${hostname}";
    # Set GRIST_SESSION_SECRET in this root-owned file on the host.
    environmentFiles = [ "/var/lib/grist-secrets/grist.env" ];
  };

  services.nginx.virtualHosts.${hostname} = {
    onlySSL = true;
    enableACME = true;
    extraConfig = ''
      allow 100.64.0.0/10;
      deny all;
    '';
    locations."/" = {
      proxyPass = "http://${grist.environment.GRIST_HOST}:8484";
      proxyWebsockets = true;
    };
  };

  security.acme.certs.${hostname} = {
    email = "little.tree8655@fastmail.com";
    dnsProvider = "cloudflare";
    environmentFile = "/var/lib/acme/cloudflare.env";
    dnsResolver = "1.1.1.1:53";
    webroot = null;
  };
}
