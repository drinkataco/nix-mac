{ lib, ... }:
{
  # rcd routes the media keys to whichever app is playing, so it must stay
  # enabled (an earlier version of this module disabled it, killing the keys
  # for Spotify too). Re-enable it on hosts where that already ran.
  home.activation.enableRcd = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    /bin/launchctl enable "gui/$(id -u)/com.apple.rcd"
    /bin/launchctl bootstrap "gui/$(id -u)" /System/Library/LaunchAgents/com.apple.rcd.plist 2>/dev/null || true
  '';

  # rcd launches Music when play is pressed with no media session active.
  # noTunes (cask) kills Music as it launches and opens Spotify instead.
  targets.darwin.defaults."digital.twisted.noTunes" = {
    replacement = "/Applications/Spotify.app";
    hideIcon = true;
  };

  launchd.agents.noTunes = {
    enable = true;
    config = {
      ProgramArguments = [ "/Applications/noTunes.app/Contents/MacOS/noTunes" ];
      RunAtLoad = true;
      KeepAlive = true;
    };
  };
}
