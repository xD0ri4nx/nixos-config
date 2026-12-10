{
  description = "Bare-metal NixOS configuration (Mango + Noctalia + KDE Plasma 6)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    luciole = {
      url = "github:noctalia-dev/luciole";
    };
  };

  outputs = { self, nixpkgs, mangowm, llm-agents, luciole, ... }@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs mangowm llm-agents luciole; };
      modules = [
        ./configuration.nix
      ];
    };
  };
}
