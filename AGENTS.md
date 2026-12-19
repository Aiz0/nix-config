# Work in nixos-config

nixos-config configures personal machines with NixOS and Home Manager.

- Hosts: `nix/hosts/<host>/`
- Shared features: `nix/modules/<feature>/`
- Shared defaults: `nix/modules/default/`
- User, desktop, and vendor modules: `nix/modules/{aiz,desktop,amd,nvidia,framework,syncthing}/`
- Single-file modules: `nix/modules/*.nix`
- Maintenance tools: `scripts/`
- Host secrets: `secrets/`; Kubernetes secrets: `k8s/secrets/`; public SOPS recipients: `keys/`

`flake.nix` imports every Nix file under `nix/` with import-tree, and each file adds itself to `flake.nixosModules`. `miyabi` is the intended k3s server.

## Validate changes

Before committing, run `nix fmt` and `nix flake check`. Build every affected output:

```sh
nix build .#nixosConfigurations.<host>.config.system.build.toplevel
```

The only configurations are `sakurasou`, `frieren`, and `miyabi`. `facter.json` exists for `miyabi` and `sakurasou`; after hardware changes, regenerate it on the host with `nixos-facter` and never edit it by hand.

## Kubernetes changes

miyabi runs k3s, and Flux reconciles the k8s tree from `main` on tangled. Manifests go under `k8s/<app>/` as plain kustomize; encrypted secrets go in `k8s/secrets/`. NixOS still owns the host itself (`nix/hosts/miyabi/`).

## Commit messages

This repo is a colocated jj repository; use `jj` for commit and history work. Use scoped commits (scopedcommits.com) with a program, module, or path as scope, such as `niri: correct workspace keybinding`. When a change spans areas, use a broader scope, both scopes comma-separated, or `treewide`.

## Deploy deliberately

Deployment is manual (`nixos-rebuild`) and worth improving. Never deploy to test.

## Keep secrets out of Git

Never commit decrypted secrets or private keys. Run `just sops-bootstrap` once to derive the local age key from SSH. Edit host secrets with `just sops-edit tailscale.yaml` and Kubernetes secrets with their full path, such as `just sops-edit k8s/secrets/<name>.sops.yaml`.

After `keys/` changes, run `just sops-rekey`. Review and commit `.sops.yaml` with every re-encrypted file.
