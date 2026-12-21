# nix-config

Single-user (`sabit`) NixOS flake using flake-parts, `import-tree`, and dendritic
module aggregation. NixOS hosts target `x86_64-linux` and `aarch64-linux`.
The flake exports packages for `x86_64-linux` and `rbw` for `aarch64-linux`.

## Layout

```text
flake.nix          flake-parts entry point; imports ./modules
config.nix         shared personal values (`username`)
modules/flake/     aggregate option, systems, mkHost, package outputs
modules/system/<profile>/  contributions to a reusable NixOS profile
modules/home/<profile>/    contributions to a reusable Home Manager profile
modules/hosts/     nixosConfigurations assembled with mkHost
hosts/             raw host/hardware NixOS modules
packages/          local callPackage derivations
data/              raw configuration files linked by home-manager
scripts/           bootstrap and remote-build utilities
```

Every `.nix` file under `modules/` is auto-imported and must be a flake-parts
module. Keep raw NixOS modules, derivations, and data outside that directory.

## Module Model

`modules/flake/options.nix` declares
`flake.modules.<class>.<name>` as nested lazy attribute sets of
`deferredModule`. Files can therefore contribute independently to the same
aggregate. Place each file in the matching profile directory. For example,
`modules/home/base/fish.nix` contributes to `homeManager.base`:

```nix
flake.modules.homeManager.base = { pkgs, ... }: { /* contribution */ };
```

Directory names organize the files. They do not select profiles or require a
`default.nix` file.

Current aggregates:

| Aggregate | Contents |
|---|---|
| `nixos.base` | Core system settings, user, networking, fish, common tools |
| `nixos.dns-over-https` | Opt-in host DNS through a local proxy using Cloudflare DNS over HTTPS |
| `nixos.pc` | EFI boot, tmpfs, zram, nix-ld, Kanata |
| `nixos.home-manager` | Home Manager integration; wires `homeManager.base` |
| `nixos.docker` | Docker daemon and user group membership (`lbox` only) |
| `nixos.desktop` | GNOME/GDM, fonts, clipboard; wires `homeManager.desktop` |
| `nixos.secrets` | sops-nix system/home integration; wires `homeManager.secrets` |
| `nixos.ssh` | OpenSSH started at boot |
| `nixos.remote-builder` | OpenSSH started manually, trusted build user, aarch64 emulation |
| `homeManager.base` | Home basics, shell, Git, CLI/dev tools, editor, yazi |
| `homeManager.desktop` | Chrome, Ghostty, GNOME settings, mpv |
| `homeManager.secrets` | sops-backed rclone and youtube-viewer configuration |

## Hosts

| Name | Hardware | Desktop | Secrets | SSH | Notes |
|---|---|---:|---:|---|---|
| `base` | `hosts/lbox` | yes | no | manual | lbox build/test target; remote builder |
| `lbox` | `hosts/lbox` | yes | yes | manual | full physical host; remote builder |
| `vbox` | `hosts/vbox` | yes | yes | boot | full vbox config |
| `vbox-min` | `hosts/vbox` | no | yes | boot | no desktop profile |
| `rpi4` | `hosts/rpi4` | no | no | boot | AArch64, extlinux |

`lbox` uses ZFS pool `tank0`, an ext4 Docker zvol, and v4l2loopback/DroidCam on
port 4747. `vbox-min` disables zram from the PC profile and raises AMDGPU GTT limits to about
13 GiB through `ttm.pages_limit` and `ttm.page_pool_size`.

## Host Construction

Start in `modules/hosts/` to see which profiles a host uses. Each host passes an
explicit `modules` list to `config.flake.lib.mkHost { hostname, modules }`.
The helper does not add profiles. The hardware module sets `nixpkgs.hostPlatform`.
Select `nixos.home-manager` when using `nixos.desktop` or `nixos.secrets`.
Set `home.stateVersion` in the host's module list and keep it at the version
used to initialize that home configuration.

`mkHost` passes the values from `config.nix` and `hostname` to NixOS as `myconf`.
The Home Manager integration forwards `myconf` to home modules.

## Repository Conventions

- Link files under `data/` with `home.file`, `xdg.configFile`, or
  `xdg.dataFile`; do not evaluate them as Nix modules.
- Secrets live outside the repository at `~/nix-secret`. Home sops derives its
  age identity from `~/.ssh/id_ed25519`, stores it at
  `~/.config/sops/age/keys.txt`, and disables source-file validation.
- `modules/flake/packages.nix` exports local derivations from `packages/` plus
  `nix-index-database` from its flake input. Current local outputs are
  `crossover`, `droidcam`, `elyprismlauncher`, `gtranslate`, `rbw`,
  `spread`, `steam-run`, and `whatsapp-web`.
