host := "windows-like"

default:
    @just --list --unsorted

build:
    nix build .#nixosConfigurations.{{ host }}.config.system.build.toplevel --impure

vm:
    nixos-rebuild build-vm --flake .#{{ host }} --impure
    ./result/bin/run-{{ host }}-vm

vm-fresh:
    rm -f {{ host }}.qcow2
    just vm

switch:
    sudo nixos-rebuild switch --flake .#{{ host }} --impure

boot:
    sudo nixos-rebuild boot --flake .#{{ host }} --impure

update:
    nix flake update
