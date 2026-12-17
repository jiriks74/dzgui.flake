# dzgui.flake
A nix flake providing [`dzgui`](https://github.com/aclist/dzgui)
- a better way of launching DayZ on Linux.

## Why a flake?

With how quickly `dzgui` can introduce patches it'd probably be
quite a chore to update it in `nixpkgs` all the time.

This way I can adopt new updates faster. DZGUI and its vendored
submodules are pinned by a single revision and hash, so a new version
is one `nix-update dzgui --flake` away.

## Why `dzgui`?

Because, as of now, I find other launchers for DayZ inferior.

I've tried other launchers but when I'm joining a server with hundreds
of mods it's a real chore to subscribe to every single one manually.

`dzgui` implemented a system that manages the mods without you needing to
manually subscribe to them. It's still considered experimental,

> [Link](https://aclist.github.io/dzgui/dzgui.html#_options), see `Options > Toggle release branch`
>
> This feature is experimental. It attempts to queue the mods requested for
> download automatically, rather than prompting the user to subscribe to each one.

but it's a real life saver if you like playing on modded servers.

It, of course, can do other things as well

> [Link](https://aclist.github.io/dzgui/dzgui.html#_what_this_is)
>
> Used to list official and community server details and quick connect
> to preferred servers by staging mods and concatenating launch options
> automatically.

## Usage

This flake packages a tagged release of `dzgui` (`7.0.0b32` at the time of
writing). Upstream publishes versioned releases, so this flake tracks those
instead of a moving branch.

### Running `dzgui` directly

To run `dzgui` without installing it run

```bash
nix run "github:jiriks74/dzgui.flake"
```

### Including it as a package:

To include this flake as a package use `packages.x86_64-linux.dzgui`.

If don't have flake enabled nix [see wiki](https://wiki.nixos.org/wiki/Flakes#Using_flakes_with_stable_Nix).

[NixOS Flakes Wiki](https://wiki.nixos.org/wiki/Flakes)

### Dev shell

This flake also provides a dev shell for easier development of the packages.

```bash
nix develop
```

## Flake outputs

```
├───apps
│   └───x86_64-linux
│       ├───default: app
│       └───dzgui: app
├───devShells
│   └───x86_64-linux
│       └───default: development environment
├───formatter
│   └───x86_64-linux: alejandra
└───packages
    └───x86_64-linux
        ├───default: package 'dzgui-7.0.0b32'
        └───dzgui: package 'dzgui-7.0.0b32'
```
