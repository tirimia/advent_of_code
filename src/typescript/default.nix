pkgs: {
  packages = with pkgs; [biome bun];
  prompt_prefix = "\\e[94m️🥵typescript🥶";
  shellHookExtra = ''
  alias ci='biome check --apply .'
  alias run='bun --watch test'
  init () { mkdir -p $1 && cp template/* $1; }
  '';
}
