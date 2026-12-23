{ ... }:

let
  tunnelId = "7b1ffcd7-abdd-47b8-9ad8-3c283115120f";
in
{
  imports = [
    ../postgresql
  ];

  services.mealie = {
    enable = true;
    listenAddress = "127.0.0.1";
    database.createLocally = true;
    settings.BASE_URL = "https://mat.berge.id";
  };

  services.cloudflared = {
    enable = true;
    tunnels.${tunnelId} = {
      credentialsFile = "/var/lib/cloudflared/${tunnelId}.token";
      default = "http_status:404";
    };
  };

  # Read the credential loaded by the NixOS module as a dashboard tunnel token.
  # systemd.services."cloudflared-tunnel-${tunnelId}".environment.TUNNEL_TOKEN_FILE =
  #   "%d/credentials.json";
}
