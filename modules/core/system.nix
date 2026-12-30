{
  # Don't wait 90s on "A stop job is running..." at shutdown.
  systemd.settings.Manager.DefaultTimeoutStopSec = "15s";

  # Cap the persistent journal size.
  services.journald.settings.Journal.SystemMaxUse = "500M";

  # Delete crash dumps older than 3 days (`coredumpctl list` shows recent ones).
  systemd.tmpfiles.settings."10-coredump-cleanup"."/var/lib/systemd/coredump".e.age = "3d";

  # Let systemd-oomd kill a runaway process under memory pressure instead of the desktop freezing.
  systemd.oomd = {
    enableUserSlices = true;
    enableSystemSlice = true;
  };
}
