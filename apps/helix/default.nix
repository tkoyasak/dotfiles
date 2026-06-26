{ pkgs, ... }:
{
  programs.helix = {
    enable = true;

    # By default the helix flake builds every tree-sitter grammar in
    # languages.toml on each rebuild. `includeGrammarIf` (a grammar -> bool
    # filter forwarded to grammars.nix) restricts the build to the grammars
    # we actually use. Unlisted languages simply lose highlighting; nothing
    # errors. `comment`/`regex` are kept because most languages inject them.
    # Grammar names: https://github.com/helix-editor/helix/blob/master/languages.toml
    package = pkgs.helix.override {
      includeGrammarIf =
        grammar:
        builtins.elem grammar.name [
          "bash"
          "comment"
          "css"
          "diff"
          "dockerfile"
          "git-config"
          "git-rebase"
          "gitattributes"
          "gitcommit"
          "gitignore"
          "go"
          "gomod"
          "gowork"
          "html"
          "javascript"
          "jq"
          "jsdoc"
          "json"
          "just"
          "log"
          "markdown"
          "markdown_inline"
          "nix"
          "pkl"
          "python"
          "regex"
          "rust"
          "rust-format-args"
          "toml"
          "tsx"
          "typescript"
          "yaml"
        ];
    };

    defaultEditor = true;

    settings = {
      theme = "onedark";

      editor = {
        true-color = true;

        soft-wrap = {
          enable = true;
        };
      };
    };

    # languages = { };
  };
}
