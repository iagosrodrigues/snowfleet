_: {
  flake.modules.homeManager.ai-tools =
    { pkgs, ... }:
    {
      home = {
        # Prefer llm-agents packages (main e9ba5d9).
        packages = with pkgs; [
          antigravity-ide-fhs
          claude-desktop
          code-cursor
          llm-agents.claude-code
          llm-agents.codex
          llm-agents.crush
          llm-agents.cursor-agent
          llm-agents.docker-sbx
          llm-agents.antigravity-cli
          llm-agents.antigravity-hub
          llm-agents.grok
          llm-agents.grok-bot
          llm-agents.herdr-app
          llm-agents.opencode2
          llm-agents.orca
          llm-agents.pi
        ];

        # bin/orca-ide is the Electron app, whose Wayland flags break CLI
        # subcommands; bare `orca` can resolve to the GNOME screen reader.
        sessionVariables.ORCA_CLI_COMMAND = "${pkgs.llm-agents.orca}/bin/orca";

        persistence."/persist".directories = [
          ".agents" # shared agent skills (~/.agents/skills), e.g. installed by `rea setup`
          ".antigravity-ide" # Antigravity IDE extensions and state
          ".cache/huggingface"
          ".claude"
          ".config/Antigravity" # antigravity-hub (Electron userData, login, sessions)
          ".config/Antigravity IDE" # Antigravity IDE settings, login, Electron userData
          ".config/Claude" # claude-desktop (login, sessions, MCP config)
          ".config/Cursor" # Cursor settings, login, chat history
          ".cursor" # Cursor extensions and agent state
          ".config/opencode"
          ".cache/opencode"
          ".config/crush"
          ".crush"
          ".gemini"
          ".grok" # grok (config.toml incl. MCP servers, hooks)
          ".config/Grok Bot" # Grok Bot login, settings, and Electron session data
          ".grokbot" # Grok Bot local agent data, assets, and tool permissions
          ".config/herdr-app"
          ".config/herdr-core"
          ".local/state/herdr-core"
          ".local/share/crush"
          ".local/share/opencode" # opencode (auth.json, sessions db)
          ".local/state/opencode"
          ".config/orca" # orca (Electron userData: profiles/orca-data.json, login, logs, daemon)
          ".local/share/orca" # orca managed claude/codex account homes
          ".orca" # orca keybindings.json, agent-hooks, drops, templates
          "orca" # orca default workspaceDir (~/orca/workspaces): the git worktrees it creates
          ".pi"
          ".sbx" # docker-sbx (sandboxd state, microVM disks, sockets)
          ".config/sbx"
          ".local/share/sbx"
        ];
      };
    };
}
