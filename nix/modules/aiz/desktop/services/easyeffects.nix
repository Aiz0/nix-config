_: {
  flake.homeModules.aizDesktop = _: let
    band = n: cfg: {
      "band${toString n}" =
        {
          gain = 0.0;
          q = 1.0;
          mode = "RLC (BT)";
          slope = "x1";
          width = 4.0;
          solo = false;
          mute = false;
        }
        // cfg;
    };

    eqBandList = [
      (band 0 {
        type = "Hi-pass";
        frequency = 75.0;
        q = 0.707;
        slope = "x2";
      })
      (band 1 {
        type = "Bell";
        frequency = 180.0;
        gain = -2.5;
        q = 1.0;
      })
      (band 2 {
        type = "Bell";
        frequency = 400.0;
        gain = -1.5;
        q = 1.2;
      })
      (band 3 {
        type = "Bell";
        frequency = 3000.0;
        gain = 1.5;
        q = 1.0;
      })
      (band 4 {
        type = "Bell";
        frequency = 6500.0;
        gain = -1.5;
        q = 3.0;
      })
      (band 5 {
        type = "Hi-shelf";
        frequency = 11000.0;
        gain = 1.5;
        q = 0.707;
      })
    ];

    eqBands = builtins.foldl' (acc: b: acc // b) {} eqBandList;

    eqPreset = {
      bypass = false;
      input-gain = 0.0;
      output-gain = 0.0;
      mode = "IIR";
      decramp = "Off";
      split-channels = false;
      balance = 0.0;
      pitch-left = 0.0;
      pitch-right = 0.0;
      num-bands = builtins.length eqBandList;
      left = eqBands;
      right = eqBands;
    };

    inputPreset = {
      blocklist = [];
      plugins_order = [
        "rnnoise#0"
        "gate#0"
        "filter#0"
        "equalizer#0"
        "deesser#0"
        "compressor#0"
        "limiter#0"
      ];

      "rnnoise#0" = {
        bypass = false;
        input-gain = 0.0;
        output-gain = 0.0;
        use-standard-model = true;
        model-name = "";
        enable-vad = false;
        vad-thres = 50.0;
        wet = 0.0;
        release = 20.0;
      };

      "gate#0" = {
        bypass = false;
        input-gain = 0.0;
        output-gain = 0.0;
        attack = 20.0;
        release = 150.0;
        curve-threshold = -38.0;
        curve-zone = -6.0;
        reduction = -20.0;
        makeup = 0.0;
        hpf-mode = "12 dB/oct";
        hpf-frequency = 120.0;
      };

      "filter#0" = {
        bypass = false;
        input-gain = 0.0;
        output-gain = 0.0;
        type = "High-pass";
        mode = "RLC (BT)";
        equal-mode = "IIR";
        slope = "x2";
        frequency = 75.0;
        width = 4.0;
        quality = 0.0;
        gain = 0.0;
        balance = 0.0;
        decramp = "Off";
      };

      "equalizer#0" = eqPreset;

      "deesser#0" = {
        bypass = false;
        input-gain = 0.0;
        output-gain = 0.0;
        detection = "RMS";
        mode = "Wide";
        threshold = -22.0;
        ratio = 3.0;
        laxity = 15;
        makeup = 0.0;
      };

      "compressor#0" = {
        bypass = false;
        input-gain = 0.0;
        output-gain = 0.0;
        mode = "Downward";
        threshold = -20.0;
        ratio = 3.0;
        attack = 15.0;
        release = 150.0;
        knee = -6.0;
        makeup = 2.5;
        hpf-mode = "Off";
        hpf-frequency = 10.0;
      };

      "limiter#0" = {
        bypass = false;
        input-gain = 0.0;
        output-gain = 0.0;
        threshold = -1.0;
        lookahead = 5.0;
        attack = 5.0;
        release = 50.0;
        gain-boost = false;
        alr = false;
        stereo-link = 100.0;
      };
    };
  in {
    services.easyeffects = {
      enable = true;
      preset.input = "at2020";

      extraPresets.at2020.input = inputPreset;

      settings.EffectsPipelines.processAllInputs = true;
    };
  };
}
