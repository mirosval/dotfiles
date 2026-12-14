{ ... }: {
  homeModules.claude =
    {
      pkgs,
      pkgs-unstable,
      config,
      lib,
      ...
    }:
    let
      skillNames = builtins.attrNames (
        lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./skills)
      );
    in
    {
      programs.claude-code = {
        enable = true;
        package = pkgs-unstable.claude-code;
        settings = {
          env.ENABLE_LSP_TOOL = "1";
          env.CLAUDE_CODE_NO_FLICKER = "1"; # Full screen renderer
          env.CLAUDE_CODE_CERT_STORE = "bundled,system";
          enabledPlugins."rust-analyzer-lsp@claude-plugins-official" = true;
          hooks.PreToolUse = [ ];
          fileSuggestion = {
            type = "command";
            command = "${config.home.homeDirectory}/.claude/scripts/file-suggestions.sh";
          };
          statusLine = {
            type = "command";
            command = "starship statusline claude-code";
          };
        };
        skills = lib.genAttrs skillNames (name: ./skills + "/${name}");
      };
      home.file.".claude/scripts/file-suggestions.sh" = {
        executable = true;
        text = ''
          #!/bin/bash
          query=$(cat | jq -r '.query')
          fd --type f --hidden --follow --no-require-git | sk --filter "$query" | head -20
        '';
      };
    };
}
