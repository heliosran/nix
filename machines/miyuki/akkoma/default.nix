{ pkgs, ... }:
{
  age.secrets = {
    "akkoma/vapid/private-key" = {
      file = ./secrets/vapid/private-key.age;
      owner = "akkoma";
    };

    "akkoma/vapid/public-key" = {
      file = ./secrets/vapid/public-key.age;
      owner = "akkoma";
    };

    "akkoma/joken-default-signer" = {
      file = ./secrets/joken-default-signer.age;
      owner = "akkoma";
    };

    "akkoma/live-view-signing-salt" = {
      file = ./secrets/live-view-signing-salt.age;
      owner = "akkoma";
    };

    "akkoma/secret-key-base" = {
      file = ./secrets/secret-key-base.age;
      owner = "akkoma";
    };

    "akkoma/signing-salt" = {
      file = ./secrets/signing-salt.age;
      owner = "akkoma";
    };
  };

  services = {
    akkoma = {
      enable = true;
      initSecrets = false;

      extraStatic = {
        "emoji/blobs.gg" = pkgs.blobs_gg;
        "static/terms-of-service.html" = pkgs.writeTextFile {
          name = "tos.html";
          text = ''
            <p>The first rule of Fight Club is: you do not talk about Fight Club.</p>
            <p>The second rule of Fight Club is: you <strong>do not</strong> talk about Fight Club!</p>

            <p>Jokes aside, this is a personal instance, there are no rules, this message is just here to replace the default placeholder.</p>
          '';
        };
      };

      config = {
        ":pleroma" = {
          ":instance" = {
            name = "Zero Uptime";
            description = "K900's personal server";
            email = "me@0upti.me";
            notify_email = "me@0upti.me";
            limit = 5000;
            registrations_open = false;
            public = false;
          };

          "Pleroma.Web.Endpoint" = {
            url = {
              host = "toot.0upti.me";
              scheme = "https";
              port = 443;
            };
            http = {
              ip = "127.0.0.1";
              port = 4000;
            };

            secret_key_base._secret = "/run/agenix/akkoma/secret-key-base";
            signing_salt._secret = "/run/agenix/akkoma/signing-salt";
            live_view.signing_salt._secret = "/run/agenix/akkoma/live-view-signing-salt";
          };

          "Pleroma.Upload".base_url = "https://toot.0upti.me/media/";

          ":http_security".sts = true;

          ":media_proxy".enabled = false;
          ":shout".enabled = false;

          ":restrict_unauthenticated" = {
            timelines = {
              local = false;
              federated = true;
            };
            profiles = {
              local = false;
              remote = false;
            };
            activities = {
              local = false;
              remote = false;
            };
          };
        };

        ":web_push_encryption".":vapid_details" = {
          private_key._secret = "/run/agenix/akkoma/vapid/private-key";
          public_key._secret = "/run/agenix/akkoma/vapid/public-key";
        };

        ":joken".":default_signer"._secret = "/run/agenix/akkoma/joken-default-signer";
      };
    };

    nginx = {
      upstreams.akkoma.servers."127.0.0.1:4000" = { };

      virtualHosts."toot.0upti.me".locations."/" = {
        proxyPass = "http://akkoma";
        proxyWebsockets = true;

        extraConfig = ''
          client_max_body_size 16m;
        '';
      };
    };
  };

  # Has some weird memory leak, prevent it from killing the machine.
  systemd.services.akkoma.serviceConfig.MemoryMax = "1G";
}
