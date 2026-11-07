_: {
  flake.nixosModules.monoMic = {pkgs, ...}: {
    services.pipewire.configPackages = [
      (pkgs.writeTextDir "share/pipewire/pipewire.conf.d/10-umc22-mono-mic.conf" ''
        context.modules = [
          {
            name = libpipewire-module-loopback
            args = {
              node.description = "UMC22 Mono Mic"
              capture.props = {
                audio.position = [ FL ]
                stream.dont-remix = true
                target.object = "alsa_input.usb-Burr-Brown_from_TI_USB_Audio_CODEC-00.analog-stereo-input"
                node.passive = true
              }
              playback.props = {
                node.name = "umc22-mono-mic"
                media.class = "Audio/Source"
                audio.position = [ MONO ]
              }
            }
          }
        ]
      '')
    ];
  };

  flake.homeModules.monoMic = _: {
    services.easyeffects.settings.StreamInputs = {
      useDefaultInputDevice = false;
      inputDevice = "umc22-mono-mic";
    };
  };
}
