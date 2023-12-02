pkgs: {
  packages = with pkgs; [ (rust-bin.selectLatestNightlyWith (toolchain: toolchain.default.override {
    extensions = [ "rust-src" "rust-analyzer" ];
  }))];
  prompt_prefix = "\\e[91m️🔥rust🔥";
}
