# configure MCP servers shared by agent harnesses
{inputs, ...}: {
  flake.homeModules.aizDesktop = {
    lib,
    pkgs,
    ...
  }: {
    programs.mcp = {
      enable = true;
      servers = {
        nixos.command = lib.getExe pkgs.mcp-nixos;
        tangled.command = lib.getExe inputs.tg.packages.${pkgs.stdenv.hostPlatform.system}.tgmcp;
      };
    };
  };
}
