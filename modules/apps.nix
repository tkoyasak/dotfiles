{ pkgs, ... }:
{
  # Install packages from nix's official package repository.
  #
  # The packages installed here are available to all users, and are reproducible across machines, and are rollbackable.
  # But on macOS, it's less stable than homebrew.
  #
  # Related Discussion: https://discourse.nixos.org/t/darwin-again/29331
  # environment.systemPackages = with pkgs; [
  # bitwarden-desktop
  # ];

  # TODO To make this work, homebrew need to be installed manually, see https://brew.sh
  #
  # The apps installed by homebrew are not managed by nix, and not reproducible!
  # But on macOS, homebrew has a much larger selection of apps than nixpkgs, especially for GUI apps!
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = false;
      # 'zap': uninstalls all formulae(and related files) not listed here.
      # cleanup = "zap";
    };

    brews = [
      "mas"
    ];

    casks = [
      "arc"
      "bitwarden"
      "brave-browser"
      "claude"
      "cloudflare-warp"
      "codex"
      "cra"
      "dataflare"
      "figma"
      "tailscale-app"
      "zed"
    ];

    masApps = {
      # "Goodnotes" = 1444383602;
      # "Hidden Bar" = 1452453066;
      # "Instapaper" = 288545208;
      "Kindle" = 302584613;
      # "LINE" = 539883307;
      "Portal" = 1436994560;
      "Reeder" = 6475002485;
      "Reeder Classic" = 1529448980;
      "RunCat Neo" = 6757801838;
      "Slack" = 803453959;
      "Spark" = 1176895641;
      # "Toggl Track" = 1291898086;
      # "Xcode" = 497799835;
    };
  };
}
