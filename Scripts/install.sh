#!/usr/bin/env bash
# ##############################################################################
#  Instalador automatico de esta configuracion de Neovim (Arch Linux)
#
#  Uso:
#     ./Scripts/install.sh               -> instala TODO
#     ./Scripts/install.sh --no-dotnet   -> sin SDKs de .NET / netcoredbg / easy-dotnet
#     ./Scripts/install.sh --no-system   -> solo la parte de Neovim (Lazy, Mason, Treesitter)
#     ./Scripts/install.sh --help
#
#  Que hace:
#     1. Paquetes del sistema (pacman): neovim, git, ripgrep, fd, node, npm, unzip,
#        tree-sitter-cli, fuente FiraCode Nerd Font, portapapeles, etc.
#     2. yay (si no existe) + paquetes AUR: SDKs de dotnet (lista del Readme) y netcoredbg
#     3. Rust (rustup, toolchain stable) para rust-analyzer
#     4. Herramienta global EasyDotnet (requerida por easy-dotnet.nvim)
#     5. Enlaza esta carpeta en ~/.config/nvim (si se clono en otro lugar)
#     6. :Lazy sync          -> descarga/compila todos los plugins
#     7. Mason               -> instala LSPs y formatters
#     8. Treesitter          -> instala los parsers
#
#  Es idempotente: se puede ejecutar las veces que quieras.
# ##############################################################################

set -uo pipefail

# ------------------------------------------------------------------------------
# Opciones
# ------------------------------------------------------------------------------
WITH_SYSTEM=1
WITH_DOTNET=1

for arg in "$@"; do
	case "$arg" in
		--no-dotnet) WITH_DOTNET=0 ;;
		--no-system) WITH_SYSTEM=0 ;;
		-h|--help)
			sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'
			exit 0
			;;
		*) echo "Opcion desconocida: $arg (usa --help)"; exit 1 ;;
	esac
done

# ------------------------------------------------------------------------------
# Listas de cosas a instalar (edita aqui si agregas plugins nuevos)
# ------------------------------------------------------------------------------
PACMAN_PKGS=(
	neovim git curl wget unzip tar gzip base-devel
	ripgrep fd
	nodejs npm
	python python-pip
	tree-sitter-cli
	ttf-firacode-nerd
	wl-clipboard xclip
)

# Lista del Readme (paquetes dotnet usados en la pc de lau)
AUR_DOTNET_PKGS=(
	dotnet-host-bin
	dotnet-runtime-3.1-bin dotnet-runtime-5.0-bin dotnet-runtime-6.0-bin
	dotnet-runtime-8.0-bin dotnet-runtime-9.0 dotnet-runtime-bin
	dotnet-sdk-3.1-bin dotnet-sdk-5.0-bin dotnet-sdk-6.0-bin
	dotnet-sdk-8.0-bin dotnet-sdk-9.0 dotnet-sdk-bin
	dotnet-targeting-pack-3.1-bin dotnet-targeting-pack-5.0-bin dotnet-targeting-pack-6.0-bin
	dotnet-targeting-pack-8.0-bin dotnet-targeting-pack-9.0 dotnet-targeting-pack-bin
)
AUR_DEBUG_PKGS=( netcoredbg )   # /usr/bin/netcoredbg usado en debugging.lua y dotnet-debug.lua

# Paquetes de Mason (nombres de :Mason). emmet-ls es el que usa nvim-lsp.lua (emmet_ls)
MASON_PKGS=(
	css-lsp
	emmet-ls
	omnisharp
	prettier
	rust-analyzer
	sql-formatter
	tailwindcss-language-server
	typescript-language-server
)

# Parsers de treesitter
TS_PARSERS=(
	python c c_sharp razor regex html css scss javascript typescript tsx
	rust json json5 lua vim vimdoc sql markdown markdown_inline bash hyprlang
)

# ------------------------------------------------------------------------------
# Utilidades
# ------------------------------------------------------------------------------
C_OK=$'\e[32m'; C_WARN=$'\e[33m'; C_ERR=$'\e[31m'; C_STEP=$'\e[1;34m'; C_RST=$'\e[0m'
step() { echo; echo "${C_STEP}==> $*${C_RST}"; }
ok()   { echo "${C_OK}  ✔ $*${C_RST}"; }
warn() { echo "${C_WARN}  ⚠ $*${C_RST}"; WARNINGS+=("$*"); }
die()  { echo "${C_ERR}  ✘ $*${C_RST}"; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }
WARNINGS=()

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"
NVIM_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"

[[ $EUID -eq 0 ]] && die "No ejecutes este script como root. Usa tu usuario normal (pedira sudo cuando haga falta)."

# ------------------------------------------------------------------------------
# 1. Paquetes del sistema
# ------------------------------------------------------------------------------
install_system() {
	have pacman || die "Este script es para Arch Linux (pacman). Usa --no-system si ya tienes las dependencias."

	step "Actualizando sistema e instalando paquetes base (pacman)"
	sudo pacman -Syu --needed --noconfirm "${PACMAN_PKGS[@]}" \
		&& ok "Paquetes base instalados" \
		|| die "Fallo pacman. Revisa el error de arriba."

	# Rust: solo si no hay cargo (evita conflicto entre 'rust' y 'rustup')
	step "Rust (para rust-analyzer y blink.cmp)"
	if have cargo; then
		ok "cargo ya existe: $(cargo --version)"
	else
		sudo pacman -S --needed --noconfirm rustup && rustup default stable \
			&& ok "rustup + toolchain stable instalados" \
			|| warn "No se pudo instalar Rust"
	fi

	if [[ $WITH_DOTNET -eq 1 ]]; then
		install_yay
		step "SDKs de .NET (AUR, lista del Readme)"
		yay -S --needed --noconfirm "${AUR_DOTNET_PKGS[@]}" \
			&& ok "dotnet instalado" \
			|| warn "Fallo la instalacion de algunos paquetes dotnet (puede haber conflictos; revisa con: yay -S ${AUR_DOTNET_PKGS[*]})"

		step "Debugger netcoredbg (AUR)"
		if have netcoredbg; then
			ok "netcoredbg ya existe"
		else
			yay -S --needed --noconfirm "${AUR_DEBUG_PKGS[@]}" \
				&& ok "netcoredbg instalado" \
				|| warn "No se pudo instalar netcoredbg (el debug de C# no funcionara)"
		fi
	fi
}

install_yay() {
	have yay && return 0
	step "Instalando yay (helper de AUR)"
	local tmp
	tmp="$(mktemp -d)"
	git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin" \
		&& (cd "$tmp/yay-bin" && makepkg -si --noconfirm) \
		&& ok "yay instalado" \
		|| die "No se pudo instalar yay"
	rm -rf "$tmp"
}

# ------------------------------------------------------------------------------
# 2. Herramienta global EasyDotnet (easy-dotnet.nvim la necesita)
# ------------------------------------------------------------------------------
install_easydotnet() {
	[[ $WITH_DOTNET -eq 1 ]] || return 0
	step "EasyDotnet (dotnet tool global)"
	if ! have dotnet; then
		warn "dotnet no esta en el PATH; se omite EasyDotnet"
		return 0
	fi

	export PATH="$PATH:$HOME/.dotnet/tools"
	if dotnet tool list -g 2>/dev/null | grep -qi '^easydotnet'; then
		dotnet tool update -g EasyDotnet >/dev/null 2>&1; ok "EasyDotnet actualizado"
	else
		dotnet tool install -g EasyDotnet && ok "EasyDotnet instalado" || warn "No se pudo instalar EasyDotnet"
	fi

	# Asegura ~/.dotnet/tools en el PATH del shell
	local line='export PATH="$PATH:$HOME/.dotnet/tools"'
	for rc in "$HOME/.zshrc" "$HOME/.bashrc"; do
		[[ -f "$rc" ]] || continue
		if ! grep -qF '.dotnet/tools' "$rc"; then
			printf '\n# Agregado por nvim/Scripts/install.sh\n%s\n' "$line" >> "$rc"
			ok "PATH de dotnet tools agregado a $rc"
		fi
	done
}

# ------------------------------------------------------------------------------
# 3. Enlazar la configuracion en ~/.config/nvim
# ------------------------------------------------------------------------------
link_config() {
	step "Configuracion en $NVIM_CONFIG"
	if [[ "$(realpath "$NVIM_CONFIG" 2>/dev/null)" == "$REPO_DIR" ]]; then
		ok "La configuracion ya esta en su lugar"
		return 0
	fi
	if [[ -e "$NVIM_CONFIG" || -L "$NVIM_CONFIG" ]]; then
		local backup="$NVIM_CONFIG.bak.$(date +%Y%m%d-%H%M%S)"
		mv "$NVIM_CONFIG" "$backup" && ok "Config anterior respaldada en $backup"
	fi
	mkdir -p "$(dirname "$NVIM_CONFIG")"
	ln -s "$REPO_DIR" "$NVIM_CONFIG" && ok "Enlace creado: $NVIM_CONFIG -> $REPO_DIR"
}

# ------------------------------------------------------------------------------
# 4. Plugins con Lazy
# ------------------------------------------------------------------------------
lazy_sync() {
	step "Instalando plugins (:Lazy sync)"
	have nvim || die "nvim no esta instalado"
	# Primera pasada: clona lazy.nvim y todos los plugins
	nvim --headless "+Lazy! sync" +qa 2>&1 | tail -n 20
	ok "Plugins sincronizados"

	# blink.cmp descarga su binario (fuzzy matcher en Rust) la primera vez que se usa
	step "Descargando binario de blink.cmp"
	nvim --headless -c "lua
		local done = false
		local ok, dl = pcall(require, 'blink.cmp.fuzzy.download')
		if ok and dl.ensure_downloaded then
			dl.ensure_downloaded(function(err)
				if err then io.stdout:write('  ✘ ' .. tostring(err) .. '\n') end
				done = true
			end)
			vim.wait(180000, function() return done end, 200)
		end
		vim.cmd('qall!')" 2>/dev/null
	ok "blink.cmp listo"
}

# ------------------------------------------------------------------------------
# 5. LSPs / formatters con Mason
# ------------------------------------------------------------------------------
mason_install() {
	step "Instalando LSPs y formatters (Mason): ${MASON_PKGS[*]}"
	local lua_file
	lua_file="$(mktemp --suffix=.lua)"
	cat > "$lua_file" <<-'LUA'
		local pkgs = vim.split(os.getenv("MASON_PKGS") or "", " ", { trimempty = true })
		local ok_reg, registry = pcall(require, "mason-registry")
		if not ok_reg then
			pcall(function() require("lazy").load({ plugins = { "mason.nvim" } }) end)
			ok_reg, registry = pcall(require, "mason-registry")
		end
		if not ok_reg then
			io.stdout:write("  ✘ mason.nvim no esta disponible\n")
			vim.cmd("cquit 1")
		end

		local finished, pending = false, 0
		local failed = {}

		registry.refresh(function()
			for _, name in ipairs(pkgs) do
				local ok, pkg = pcall(registry.get_package, name)
				if not ok then
					io.stdout:write("  ✘ no existe en mason: " .. name .. "\n")
					table.insert(failed, name)
				elseif pkg:is_installed() then
					io.stdout:write("  ✔ ya instalado: " .. name .. "\n")
				else
					pending = pending + 1
					io.stdout:write("  … instalando: " .. name .. "\n")
					local handle = pkg:install()
					handle:once("closed", vim.schedule_wrap(function()
						if pkg:is_installed() then
							io.stdout:write("  ✔ instalado: " .. name .. "\n")
						else
							io.stdout:write("  ✘ fallo: " .. name .. "\n")
							table.insert(failed, name)
						end
						pending = pending - 1
						if pending == 0 then finished = true end
					end))
				end
			end
			if pending == 0 then finished = true end
		end)

		vim.wait(20 * 60 * 1000, function() return finished end, 500)
		if not finished then io.stdout:write("  ✘ tiempo agotado esperando a Mason\n") end
		vim.cmd(#failed > 0 and "cquit 1" or "qall!")
	LUA
	if MASON_PKGS="${MASON_PKGS[*]}" nvim --headless -c "luafile $lua_file"; then
		ok "Mason listo"
	else
		warn "Algunos paquetes de Mason fallaron (abre nvim y revisa :Mason)"
	fi
	rm -f "$lua_file"
}

# ------------------------------------------------------------------------------
# 6. Parsers de Treesitter
# ------------------------------------------------------------------------------
treesitter_install() {
	step "Instalando parsers de Treesitter"
	if ! have tree-sitter; then
		warn "tree-sitter-cli no esta instalado; se omiten los parsers"
		return 0
	fi
	local lua_file
	lua_file="$(mktemp --suffix=.lua)"
	cat > "$lua_file" <<-'LUA'
		local parsers = vim.split(os.getenv("TS_PARSERS") or "", " ", { trimempty = true })
		pcall(function() require("lazy").load({ plugins = { "nvim-treesitter" } }) end)
		local ok, ts = pcall(require, "nvim-treesitter")
		if ok and ts.install then
			-- rama 'main' de nvim-treesitter
			ts.install(parsers):wait(20 * 60 * 1000)
		elseif pcall(vim.cmd, "TSInstallSync! " .. table.concat(parsers, " ")) then
			-- rama 'master' (API antigua)
		else
			io.stdout:write("  ✘ nvim-treesitter no esta disponible\n")
			vim.cmd("cquit 1")
		end
		vim.cmd("qall!")
	LUA
	if TS_PARSERS="${TS_PARSERS[*]}" nvim --headless -c "luafile $lua_file" 2>&1 | tail -n 5; then
		ok "Parsers instalados"
	else
		warn "Algunos parsers fallaron (prueba :TSUpdate dentro de nvim)"
	fi
	rm -f "$lua_file"
}

# ------------------------------------------------------------------------------
# Ejecucion
# ------------------------------------------------------------------------------
echo "${C_STEP}Instalador de la configuracion de Neovim${C_RST}"
echo "  repo:   $REPO_DIR"
echo "  system: $([[ $WITH_SYSTEM -eq 1 ]] && echo si || echo no)   dotnet: $([[ $WITH_DOTNET -eq 1 ]] && echo si || echo no)"

[[ $WITH_SYSTEM -eq 1 ]] && install_system
install_easydotnet
link_config
lazy_sync
mason_install
treesitter_install

# Refresca la cache de fuentes (FiraCode Nerd Font)
have fc-cache && fc-cache -f >/dev/null 2>&1

echo
if [[ ${#WARNINGS[@]} -eq 0 ]]; then
	echo "${C_OK}✔ Todo instalado. Abre nvim y disfruta.${C_RST}"
else
	echo "${C_WARN}Terminado con avisos:${C_RST}"
	for w in "${WARNINGS[@]}"; do echo "  - $w"; done
fi
cat <<-EOF

	Recuerda:
	  • Configura tu terminal para usar la fuente "FiraCode Nerd Font" (iconos).
	  • Abre una terminal nueva (o 'source ~/.zshrc') para que tome el PATH de dotnet tools.
	  • Dentro de nvim puedes revisar todo con  :checkhealth
EOF
