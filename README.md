# youtube-mcp-server-nix

Nix flake for [ZubeidHendricks/youtube-mcp-server](https://github.com/ZubeidHendricks/youtube-mcp-server) — a YouTube MCP server for Claude Code / Claude Desktop.

The upstream npm package is broken (missing ESM exports in a dependency), so this flake builds from source with a patch applied.

## Usage

### Run directly

```bash
YOUTUBE_API_KEY=your-key nix run github:max-miller1204/youtube-mcp-server-nix
```

### As a flake input

```nix
# flake.nix
{
  inputs.youtube-mcp-server.url = "github:max-miller1204/youtube-mcp-server-nix";
}
```

Then use `inputs.youtube-mcp-server.packages.${system}.youtube-mcp-server` or add the overlay:

```nix
nixpkgs.overlays = [ inputs.youtube-mcp-server.overlays.default ];
# then: pkgs.youtube-mcp-server
```

### Claude Code MCP config

```json
{
  "mcpServers": {
    "youtube": {
      "command": "nix",
      "args": ["run", "github:max-miller1204/youtube-mcp-server-nix", "--"],
      "env": {
        "YOUTUBE_API_KEY": "your-key"
      }
    }
  }
}
```

## Requirements

- A [YouTube Data API key](https://console.cloud.google.com/) (enable YouTube Data API v3)
- Set via `YOUTUBE_API_KEY` environment variable
