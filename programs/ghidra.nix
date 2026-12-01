{ unstable, ... }:

{
  # Ghidra with the ReVa extension, which serves MCP from inside Ghidra
  # (assistant mode) at http://localhost:8080/mcp/message while a project is open.
  #
  # One-time setup in Ghidra: File > Configure > "Configure all plugins" >
  # tick "ReVa Application Plugin". The port can be changed in Ghidra's settings.
  #
  # From unstable: ReVa only exists there, and it must be built for the same
  # Ghidra it runs in; withExtensions keeps the two matched.
  programs.ghidra = {
    enable = true;
    package = unstable.ghidra.withExtensions (exts: [ exts.reva ]);
  };
}
