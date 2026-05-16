{ ... }:
{
  programs.helix = {
    enable = true;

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

    languages = {
      # language-server = {
      #   oxfmt = {
      #     command = "oxfmt";
      #     args = [ "--lsp" ];
      #   };
      #   oxlint = {
      #     command = "oxlint";
      #     args = [ "--lsp" ];
      #   };
      # };

      # language = [
      #   {
      #     name = "javascript";
      #     language-servers = [
      #       {
      #         name = "typescript-language-server";
      #         except-features = [ "format" ];
      #       }
      #       "oxlint"
      #     ];
      #     auto-format = true;
      #   }
      #   {
      #     name = "jsx";
      #     language-servers = [
      #       {
      #         name = "typescript-language-server";
      #         except-features = [ "format" ];
      #       }
      #       "oxlint"
      #     ];
      #     auto-format = true;
      #   }
      #   {
      #     name = "tsx";
      #     language-servers = [
      #       {
      #         name = "typescript-language-server";
      #         except-features = [ "format" ];
      #       }
      #       "oxlint"
      #     ];
      #     auto-format = true;
      #   }
      #   {
      #     name = "typescript";
      #     language-servers = [
      #       {
      #         name = "typescript-language-server";
      #         except-features = [ "format" ];
      #       }
      #       "oxlint"
      #     ];
      #     auto-format = true;
      #   }
      # ];
    };
  };
}
