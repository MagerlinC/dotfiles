# OpenCode + self-hosted model (C++)

A minimal [OpenCode](https://opencode.ai) setup for C++ against a self-hosted, OpenAI-compatible model
server. Works on Windows, macOS and Linux.

- `opencode.json`: connects OpenCode to the model server and turns on clangd diagnostics
- `AGENTS.md`: C++ instructions for the agent

## Prerequisites

- A C++ toolchain with CMake (compiler, `cmake` on your `PATH`)
- The OpenCode Desktop client, installed either via your favourite package manager or [opencode.ai](https://opencode.ai)
- The model server's URL and an API key (ask the presenter)

clangd is installed automatically by OpenCode the first time it opens a C++ file.

## Setup

1. Download or copy the contents of `opencode.json` into a text editor and replace the two placeholders with the URL and key of your AI model:

   ```json
   "baseURL": "http://your-server:4000/v1",
   "apiKey": "your-key"
   ```

2. Move your modified `opencode.json` file to **one** of these folders (create it if it doesn't exist):

   | Applies to | macOS / Linux | Windows |
   | --- | --- | --- |
   | Every project (recommended) | `~/.config/opencode/` | `%USERPROFILE%\.config\opencode\` |
   | One project only | The project's root folder | The project's root folder |

   If you use a project folder:
   - Add `opencode.json` to the project's `.gitignore`, since it now contains your API key.

3. (Optional) copy `AGENTS.md` into your C++ project if you don't have one already, and modify it to your needs

- This file gives helpful guidance to your agent, and should describe broad guidelines for development of your project

## Run

Open **OpenCode Desktop**, open your C++ project, and pick the **Qwen3.8 Flash Next** model if it isn't
already selected.

Try a prompt like: *"Build the project with CMake, fix any compile errors, and run the tests."*

## Troubleshooting

- **Requests fail or time out**: check the URL in `opencode.json`, and that you can reach the server
  (for example, that you're on the right network or VPN).
- **Model not found**: your server may name the model differently. Ask the presenter for the model id,
  then replace `qwen3.8-flash-next` in `opencode.json` (in both places) with it.
- **clangd reports missing headers**: configure the project with
  `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON` so clangd sees the real compile flags.
  The included `AGENTS.md` tells the agent to do this.
