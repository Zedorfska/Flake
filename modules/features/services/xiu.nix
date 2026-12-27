{ self, ... }: {
  flake.nixosModules.xiu = { config, lib, pkgs, ... }:
  let
    cfg = config.device.features.services.xiu;

    xiuPkg = pkgs.rustPlatform.buildRustPackage {
      pname = "xiu";
      version = "0.14.0";

      src = pkgs.fetchFromGitHub {
        owner = "harlanc";
        repo = "xiu";
        rev = "v0.14.0";
        hash = "sha256-gaYXyPwiT0R6ssUWs6VPpqk39QR/gzEVROSk0UpTquY=";
      };

      buildAndTestSubdir = "application/xiu";
      cargoHash = "sha256-hJV78hHptCAu7A8A0qCvwhPOIcxjffowrtJDjKHJ588=";

      nativeBuildInputs = [
        pkgs.cmake
        pkgs.pkg-config
      ];
      buildInputs = [
        pkgs.libopus
        pkgs.openssl
      ];

      CMAKE_POLICY_VERSION_MINIMUM = "3.5";

      # Upstream workspace sets lto = true; skipping tests speeds up builds
      doCheck = false;
    };

    xiuConfig = pkgs.writeText "xiu.toml" ''
      [authsecret]
      key = "changeme-key"
      password = "changeme-password"

      [webrtc]
      enabled = true
      port = ${toString cfg.webrtcPort}

      [rtmp]
      enabled = ${lib.boolToString cfg.enableRtmp}
      port = ${toString cfg.rtmpPort}
    '';

    portalHtml = pkgs.writeText "index.html" ''
      <!doctype html>
      <html>
      <head>
        <meta charset="utf-8" />
        <title>Stream Portal</title>
        <style>
          body { font-family: system-ui, sans-serif; max-width: 960px; margin: 2rem auto; padding: 0 1rem; background: #141417; color: #eee; }
          video { width: 100%; background: #000; border-radius: 8px; margin-top: 1rem; }
          .row { display: flex; gap: 0.5rem; flex-wrap: wrap; align-items: center; }
          input { padding: 0.4rem 0.6rem; background: #222; color: #eee; border: 1px solid #444; border-radius: 4px; }
          button { padding: 0.5rem 0.9rem; cursor: pointer; border-radius: 4px; border: 1px solid #555; background: #2b2b33; color: #fff; }
          button:hover:not(:disabled) { background: #3a3a46; }
          button:disabled { opacity: 0.45; cursor: default; }
        </style>
      </head>
      <body>
        <div class="row">
          <label>App: <input id="app" value="live" size="8" /></label>
          <label>Stream: <input id="stream" value="test" size="10" /></label>
          <button id="shareBtn">Pick Screen &amp; Stream</button>
          <button id="stopShareBtn" disabled>Stop Stream</button>
          <button id="watchBtn">Watch Stream</button>
          <button id="stopWatchBtn" disabled>Stop Watching</button>
        </div>
        <video id="remoteVideo" autoplay playsinline controls></video>

        <script>
          const appEl = document.getElementById("app");
          const streamEl = document.getElementById("stream");
          const videoEl = document.getElementById("remoteVideo");
          const shareBtn = document.getElementById("shareBtn");
          const stopShareBtn = document.getElementById("stopShareBtn");
          const watchBtn = document.getElementById("watchBtn");
          const stopWatchBtn = document.getElementById("stopWatchBtn");

          let pubPc = null;
          let localStream = null;
          let subPc = null;

          const streamQuery = () =>
            `app=${"$"}{encodeURIComponent(appEl.value)}&stream=${"$"}{encodeURIComponent(streamEl.value)}`;

          async function waitIceGathering(pc) {
            if (pc.iceGatheringState === "complete") return;
            await new Promise((resolve) => {
              pc.addEventListener("icegatheringstatechange", () => {
                if (pc.iceGatheringState === "complete") resolve();
              });
            });
          }

          shareBtn.onclick = async () => {
            localStream = await navigator.mediaDevices.getDisplayMedia({ video: true, audio: true });
            pubPc = new RTCPeerConnection();
            for (const track of localStream.getTracks()) {
              pubPc.addTrack(track, localStream);
            }
            const offer = await pubPc.createOffer();
            await pubPc.setLocalDescription(offer);
            await waitIceGathering(pubPc);

            const res = await fetch(`/whip?${"$"}{streamQuery()}`, {
              method: "POST",
              headers: { "Content-Type": "application/sdp" },
              body: pubPc.localDescription.sdp,
            });
            if (!res.ok) {
              alert("WHIP failed: " + res.status);
              return;
            }
            await pubPc.setRemoteDescription({ type: "answer", sdp: await res.text() });
            shareBtn.disabled = true;
            stopShareBtn.disabled = false;
          };

          stopShareBtn.onclick = () => {
            localStream?.getTracks().forEach((t) => t.stop());
            pubPc?.close();
            pubPc = null;
            localStream = null;
            shareBtn.disabled = false;
            stopShareBtn.disabled = true;
          };

          watchBtn.onclick = async () => {
            subPc = new RTCPeerConnection();
            subPc.addTransceiver("video", { direction: "recvonly" });
            subPc.addTransceiver("audio", { direction: "recvonly" });
            subPc.ontrack = (ev) => {
              if (ev.streams[0]) videoEl.srcObject = ev.streams[0];
            };

            const offer = await subPc.createOffer();
            await subPc.setLocalDescription(offer);
            await waitIceGathering(subPc);

            const res = await fetch(`/whep?${"$"}{streamQuery()}`, {
              method: "POST",
              headers: { "Content-Type": "application/sdp" },
              body: subPc.localDescription.sdp,
            });
            if (!res.ok) {
              alert("WHEP failed: " + res.status);
              return;
            }
            await subPc.setRemoteDescription({ type: "answer", sdp: await res.text() });
            watchBtn.disabled = true;
            stopWatchBtn.disabled = false;
          };

          stopWatchBtn.onclick = () => {
            subPc?.close();
            subPc = null;
            videoEl.srcObject = null;
            watchBtn.disabled = false;
            stopWatchBtn.disabled = true;
          };
        </script>
      </body>
      </html>
    '';

    portalPkg = pkgs.linkFarm "xiu-portal" [
      { name = "share/xiu-portal/index.html"; path = portalHtml; }
    ];
  in {
    options.device.features.services.xiu = {
      enable = lib.mkEnableOption "Xiu live media server";

      webrtcPort = lib.mkOption {
        type = lib.types.port;
        default = 8900;
        description = "Listening port for WebRTC (WHIP/WHEP).";
      };

      enableRtmp = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether to enable RTMP ingest.";
      };

      rtmpPort = lib.mkOption {
        type = lib.types.port;
        default = 1935;
        description = "Listening port for RTMP.";
      };
    };

    config = lib.mkIf cfg.enable {
      environment.systemPackages = [
        xiuPkg
        portalPkg
      ];

      networking.firewall.allowedTCPPorts =
        [ cfg.webrtcPort ]
        ++ lib.optional cfg.enableRtmp cfg.rtmpPort;

      systemd.services.xiu = {
        description = "Xiu live media server";
        after = [ "network.target" ];
        # Intentionally omitted wantedBy so the unit is not auto-started at boot;
        # start on demand with `systemctl start xiu`.

        serviceConfig = {
          ExecStart = "${xiuPkg}/bin/xiu -c ${xiuConfig}";
          DynamicUser = true;
          Restart = "on-failure";
          RestartSec = 3;
        };
      };
    };
  };
}
