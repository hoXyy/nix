{
  # Opt out of telemetry in dev tools that honor these.
  environment.sessionVariables = {
    DO_NOT_TRACK = "1";
    GH_TELEMETRY = "0";
    DOTNET_CLI_TELEMETRY_OPTOUT = "1";
    NEXT_TELEMETRY_DISABLED = "1";
    ASTRO_TELEMETRY_DISABLED = "1";
    VERCEL_TELEMETRY_DISABLED = "1";
    STORYBOOK_DISABLE_TELEMETRY = "1";
    YARN_ENABLE_TELEMETRY = "0";
    WRANGLER_SEND_METRICS = "false";
    CHECKPOINT_DISABLE = "1";
    FLUTTER_SUPPRESS_ANALYTICS = "true";
  };
}
