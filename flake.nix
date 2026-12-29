{
  description = "NixOS flake for my workstations";

  inputs = {
    # Use one unstable package set throughout the configuration.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Unstable Home Manager, kept on the same nixpkgs input.
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Zen Browser uses the same nixpkgs as the system.
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        home-manager.follows = "home-manager";
        nixpkgs.follows = "nixpkgs";
      };
    };
    # Decrypts secrets at activation time
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # HelixNotes desktop notes application
    helixnotes = {
      url = "gitlab:ArkHost/HelixNotes";
 #     inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ nixpkgs, home-manager, ... }:
  let
    system = "x86_64-linux";

    mkSystem = configuration: nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs; };
      modules = [
        configuration
        home-manager.nixosModules.home-manager
        inputs.sops-nix.nixosModules.sops
#        { nixpkgs.overlays = [ helixnotesOverlay ]; }
      ];
    };
  in {
    nixosConfigurations = {
      odysseus = mkSystem ./hosts/odysseus/configuration.nix;
      telemachus = mkSystem ./hosts/telemachus/configuration.nix;
    };
  };
}
