{
  programs.uv = {
    enable = true;
    package = null; # installed via mise

    # Interpreters are found on PATH (mise's global python, see apps/mise);
    # uv never downloads its own.
    settings = {
      exclude-newer = "7 days";
      index-url = "https://pypi.flatt.tech/simple/";
      no-build = true;
      python-downloads = "never";
      python-preference = "only-system";

      # `uv pip`-only keys; uv rejects them at the top level.
      pip = {
        only-binary = [ ":all:" ];
        require-hashes = true;
      };
    };
  };
}
