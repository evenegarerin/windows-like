{ ... }:

{
  virtualisation.vmVariant = {
    virtualisation = {
      cores = 4;
      memorySize = 4096;
      diskSize = 16384;
      qemu.options = [
        "-device virtio-vga-gl"
        "-display sdl,gl=on"
      ];
    };
  };
}
