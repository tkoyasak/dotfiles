{ config, ... }:
let
  # Extensions installed by mise (apps/mise). gh never looks up gh-* on PATH,
  # only in its extension dir, and `gh extension install` would keep a second,
  # unmanaged copy; linking the version-independent shim keeps mise the owner.
  extensions = [
    "gh-pr-artifact"
    # "gh-secure"
    "gh-slimify"
    "gh-stack"
  ];
in
{
  xdg.dataFile = builtins.listToAttrs (
    map (name: {
      name = "gh/extensions/${name}/${name}";
      value.source = config.lib.file.mkOutOfStoreSymlink "${config.xdg.dataHome}/mise/shims/${name}";
    }) extensions
  );
}
