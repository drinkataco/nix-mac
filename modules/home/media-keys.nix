{ lib, ... }:
{
  # rcd launches Music whenever the play key is pressed with no other media
  # session active. Disabling it persists across reboots; bootout stops the
  # running instance now.
  home.activation.disableMusicLaunchOnPlay = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    /bin/launchctl disable "gui/$(id -u)/com.apple.rcd"
    /bin/launchctl bootout "gui/$(id -u)/com.apple.rcd" 2>/dev/null || true
  '';
}
