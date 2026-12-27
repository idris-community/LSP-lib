let
  pinned = inpt:
    let
      lock = builtins.fromJSON (builtins.readFile ./flake.lock);
      pinned = lock.nodes.${inpt}.locked;
    in
      fetchTarball {
        url = pinned.url or "https://api.github.com/repos/${pinned.owner}/${pinned.repo}/tarball/${pinned.rev}";
        sha256 = pinned.narHash;
      };
in
{ nixpkgs ? import (pinned "nixpkgs") {}
, idris2 ? (import (pinned "idris")).default
, idris2Support ? nixpkgs.callPackage "${pinned "idris"}/nix/support.nix" { idris2Version = idris2.version; }
, buildIdris ? nixpkgs.callPackage "${pinned "idris"}/nix/buildIdris.nix" { idris2Version = idris2.version; inherit idris2; support = idris2Support; }
, withSource ? false
}:
(buildIdris {
  ipkgName = "lsp-lib";
  version = "0.5.0";
  src = ./.;
  idrisLibraries = [ ];
}).library { inherit withSource; }
