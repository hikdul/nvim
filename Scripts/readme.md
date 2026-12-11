
## Script to install

This scrupt is creating because for some reason i need reinstall everything in others computers. but creating this for complete all the work whit one shot. only run the next command into the console:


```
~/.config/nvim/Scripts/install.sh              # installs everything
```

almost existing this others options

```
~/.config/nvim/Scripts/install.sh --no-dotnet  # skip .NET, netcoredbg and EasyDotnet
~/.config/nvim/Scripts/install.sh --no-system  # only plugins, Mason and Treesitter
```

It runs without questions, except that sudo asks for your password once. You can run it again safely: anything already installed is skipped.

What it installs, in order:
1. System packages (pacman): neovim, git, ripgrep, fd, node/npm, unzip, tree-sitter-cli, FiraCode Nerd Font and clipboard tools. It also installs Rust (rustup) if cargo is missing.
2. yay if you don't have it, then the dotnet SDK list from your Readme and netcoredbg from the AUR.
3. EasyDotnet: easy-dotnet.nvim needs this tool. The script also adds ~/.dotnet/tools to the PATH in your .zshrc.
4. The config: if you cloned the repo somewhere else, it backs up any existing ~/.config/nvim and links this folder there.
5. Plugins: runs :Lazy sync and downloads the blink.cmp binary.
6. Mason: installs the LSPs and formatters.
7. Treesitter: installs the parsers.

Test run: I ran it with `--no-system` `--no-dotnet` in a temporary sandbox, so your real setup wasn't touched.
- Plugins, blink.cmp and 7 of the 8 Mason packages installed correctly.
- omnisharp failed: Mason's download link for it currently returns 404, so this is a problem on Mason's side. Your config doesn't use omnisharp anyway (C# goes through easy-dotnet), so the script only shows a warning for it.
- Not tested: the system and AUR steps (I didn't install packages on your machine) and the Treesitter step (tree-sitter-cli isn't installed here).

Other things I changed or found:
- I fixed a startup error. lua/plugins/nvim-treesitter.lua was fully commented out, so lazy.nvim showed "Invalid spec module" every time Neovim started. I added return {} at the end and kept your commented block.
- Your emmet LSP is probably not working right now. nvim-lsp.lua enables emmet_ls, which comes from Mason's emmet-ls package, but you have emmet-language-server installed. The script installs emmet-ls to match your config.
- I added a short "how to install" section at the top of Readme.md.
