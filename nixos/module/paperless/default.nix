{
  config,
  pkgs,
  lib,
  ...
}:

with lib;
with builtins;

let
  hostName = "papir.berge.id";
  dbName = "paperless";
  dbUser = config.services.paperless.user;
  # Paperless's Gotenberg client uses the v8 PDF/A API (the `pdfa` field).
  # Gotenberg 8.40.0 includes upstream's unoconverter, which supports
  # --disable-update-indexes as requested by Paperless. Plain unoconv does not.
  gotenbergV8Pkgs = import (builtins.fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/cc0a23e4567a949f024d02e3cb79852059379f43.tar.gz";
    sha256 = "sha256-m8vJAJ93K6z9ATfN0ZyYm6pmCpLCQ9uTTJ20g5pmylg=";
  }) { system = pkgs.stdenv.hostPlatform.system; };
  preConsumptionScript = import ./preConsumptionScript.nix {
    pkgs = pkgs;
    passwordFile = config.services.paperless.pdfPasswordFile;
  };
in
{
  imports = [
    ../docker
    ../postgresql
  ];

  options = {
    services.paperless = {
      secretKey = mkOption {
        description = "Secret key";
        type = types.str;
      };

      pdfPasswordFile = mkOption {
        description = "password file for PDF decryption";
        type = types.path;
      };
    };
  };

  config = {
    services.gotenberg.package = gotenbergV8Pkgs.gotenberg;

    services.paperless = {
      enable = true;
      consumptionDirIsPublic = true;
      settings = {
        PAPERLESS_URL = "https://${hostName}";
        PAPERLESS_DBHOST = "/run/postgresql";
        PAPERLESS_SECRET_KEY = config.services.paperless.secretKey;
        PAPERLESS_OCR_LANGUAGE = "nor+eng";
        PAPERLESS_CONSUMER_ENABLE_ASN_BARCODE = true;
        PAPERLESS_CONSUMER_ASN_BARCODE_PREFIX = "ASN";
        PAPERLESS_PRE_CONSUME_SCRIPT = "${preConsumptionScript}/bin/pdf-decrypt";
      };
      configureTika = true;
    };

    services.nginx.virtualHosts."${hostName}" = {
      enableACME = true;
      forceSSL = true;
      locations = {
        "/" = {
          proxyPass = "http://127.0.0.1:${builtins.toString (config.services.paperless.port)}";
          proxyWebsockets = true;
        };
      };
    };
    services.ddclient.domains = [ hostName ];

    services.postgresql = {
      ensureUsers = [
        {
          name = dbUser;
          ensureDBOwnership = true;
        }
      ];
      ensureDatabases = [
        dbName
      ];
    };

    services.postgresqlBackup.databases = [ dbName ];
    backup.paths = [ config.services.paperless.dataDir ];
  };
}
