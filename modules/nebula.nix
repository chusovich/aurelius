{ config, ... }:

let
  nebula = config.services.nebula.networks.husovich;
  owned = {
    owner = nebula.user;
    group = nebula.group;
  };
in
{
  sops = {
    defaultSopsFile = ../secrets/nebula-odysseus.yaml;
    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

    secrets = {
      nebula_ca_crt = owned;
      nebula_odysseus_crt = owned;
      nebula_odysseus_key = owned;
    };
  };

  networking.firewall.allowedUDPPorts = [ 4242 ];

  services.nebula.networks.husovich = {
    enable = true;
    isLighthouse = false;
    ca = config.sops.secrets.nebula_ca_crt.path;
    cert = config.sops.secrets.nebula_odysseus_crt.path;
    key = config.sops.secrets.nebula_odysseus_key.path;

    lighthouses = [ "10.42.0.1" ];
    staticHostMap = {
      "10.42.0.1" = [ "vpn.husovich.com:4242" ];
    };

    listen.port = 4242;

    firewall = {
      inbound = [
        { port = "any"; proto = "icmp"; host = "any"; }
      ];
      outbound = [
        { port = "any"; proto = "any"; host = "any"; }
      ];
    };
  };
}
