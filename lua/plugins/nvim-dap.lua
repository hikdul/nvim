return {
  "mfussenegger/nvim-dap",
  config = function()
    local dap = require("dap")

    -- 1. Configuramos el ADAPTADOR
    -- Esto le dice a Neovim dónde está el ejecutable 'netcoredbg' y cómo hablarle.
    dap.adapters.coreclr = {
      type = 'executable',
      command = '/usr/bin/netcoredbg', -- Asegúrate que esta ruta sea la correcta (verifica con `which netcoredbg` en terminal)
      args = { '--interpreter=vscode' }
    }

    -- 2. Configuramos la ESTRATEGIA de Debug (Launch)
    dap.configurations.cs = {
      {
        type = "coreclr",
        name = "Launch - netcoredbg",
        request = "launch",
		-- Esto asegura que el debugger se ejecute desde la raíz del proyecto
		cwd = "${workspaceFolder}",
        -- Esta función intenta encontrar el DLL automáticamente, si no puede, te pregunta.
        program = function()
            -- Opción A: Preguntar siempre (tu config actual)
            -- return vim.fn.input('Path to dll: ', vim.fn.getcwd() .. '/bin/Debug/', 'file')

            -- Opción B: Intentar adivinar el nombre del proyecto basado en el .csproj (Más cómodo)
            local cwd = vim.fn.getcwd()
			local default_path = cwd .. '/bin/Debug/net10.0/'
            -- Buscamos un archivo .csproj en la carpeta actual
            --local handle = io.popen('ls ' .. cwd .. '/*.csproj') 
			local handle = io.popen('ls ' .. default_path .. '*.dll 2>/dev/null | head -n 1')
				--[[
            if handle then
                local result = handle:read("*a")
                handle:close()
                if result and result ~= "" then
                     -- Limpiamos el nombre del archivo (quitamos saltos de línea)
                    local csproj_name = string.gsub(result, "\n", "")
                    -- Extraemos solo el nombre sin la ruta ni extensión
                    local project_name = string.match(csproj_name, "([^/]+)%.csproj$")
                    
                    -- AQUÍ ATENCIÓN: Revisa tu versión de .net (net8.0, net9.0, etc)
                    -- Tu ejemplo decía net10.0, pero seguramente sea net8.0 o net9.0 actualmente.
                    local dll_path = cwd .. '/bin/Debug/net8.0/' .. project_name .. '.dll'
                    
                    return vim.fn.input('Path to dll: ', dll_path, 'file')
                end
            end
            
            return vim.fn.input('Path to dll: ', vim.fn.getcwd() .. '/bin/Debug/', 'file')
			]]
			if handle then
				local found_dll = handle:read("*a")
				handle:close()
				found_dll = string.gsub(found_dll, "\n", "") -- Limpiar salto de línea

				if found_dll ~= "" then
					-- Si lo encontramos, te lo sugerimos directo
					return vim.fn.input('Path to dll: ', found_dll, 'file')
				end
			end

			-- 4. Si no lo encontramos automático, te mostramos la carpeta para que tú completes
			return vim.fn.input('Path to dll: ', default_path, 'file')
		end,
	end,
},
	}
end
}

--[[
oldConfig = {
	"mfussenegger/nvim-dap",
	-- Optional: Add nvim-dap-ui for a visual interface
	dependencies = {
		"rcarriga/nvim-dap-ui",
	},
	config = function()
		-- DAP configuration and keymaps go here
		local dap = require("dap")
		local dapui = require("dapui")

		-- Example keymaps
		vim.keymap.set({"n", "v"}, "<leader>db", dap.toggle_breakpoint, { desc = "Toggle Breakpoint" })
		vim.keymap.set("n", "<leader>dc", dap.continue, { desc = "DAP Continue" })
		vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "DAP UI Toggle" })
		-- ... other DAP keymaps and configurations
	end
}
]]
