{pkgs, ...}: let
  prune = pkgs.writeShellScript "defaults-prune" ''
    keys() {
      sed -nE "s/^(.*)defaults write ('[^']*'|[^ ']+) ('[^']*'|[^ ']+) .*/\1defaults delete \2 \3/p" "$1" | sort -u
    }
    while IFS= read -r cmd; do
      echo >&2 "$cmd"
      eval "$cmd" || true
      [[ $cmd == *com.apple.dock* ]] && dock=1
    done < <(comm -23 <(keys "$1") <(keys "$2"))
    [[ -z ''${dock-} ]] || killall Dock || true
  '';
in {
  system.activationScripts.preActivation.text = ''
    [ -e /run/current-system/activate ] && ${prune} /run/current-system/activate "$systemConfig/activate"
  '';

  system.defaults = {
    NSGlobalDomain = {
      AppleICUForce24HourTime = true;
      AppleInterfaceStyle = "Dark";
      InitialKeyRepeat = 15;
      KeyRepeat = 2;
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      ApplePressAndHoldEnabled = false;
      _HIHideMenuBar = true;
      NSWindowShouldDragOnGesture = true;
    };

    finder = {
      AppleShowAllFiles = true;
      AppleShowAllExtensions = true;
      ShowPathbar = true;
      ShowStatusBar = true;
      FXPreferredViewStyle = "Nlsv";
      FXEnableExtensionChangeWarning = false;
    };

    dock = {
      autohide = true;
      autohide-delay = 1000.0;
      autohide-time-modifier = 0.0;
      show-recents = false;
      wvous-br-corner = 1;
      showMissionControlGestureEnabled = false;
    };

    trackpad = {
      Clicking = true;
      TrackpadTwoFingerFromRightEdgeSwipeGesture = 0;
    };

    loginwindow = {
      GuestEnabled = false;
      SHOWFULLNAME = false;
    };

    screensaver = {
      askForPassword = true;
      askForPasswordDelay = 0;
    };

    WindowManager = {
      EnableStandardClickToShowDesktop = false;
      GloballyEnabled = false;
      EnableTopTilingByEdgeDrag = false;
      EnableTilingByEdgeDrag = false;
    };

    CustomUserPreferences = {
      "com.apple.symbolichotkeys" = {
        AppleSymbolicHotKeys = {
          "28" = {enabled = 0;};
          "29" = {enabled = 0;};
          "30" = {enabled = 0;};
          "31" = {enabled = 0;};
          "64" = {enabled = 0;};
          "65" = {enabled = 0;};
          "184" = {enabled = 0;};
        };
      };
    };
  };
}
