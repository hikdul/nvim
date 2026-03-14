-- ~/.config/nvim/lua/plugins/dap.lua

return {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio", -- requerido por nvim-dap-ui
    },

    config = function()
      local dap    = require("dap")
      local dapui  = require("dapui")

      -- ============================================================
      -- LAYOUT
      -- Editor a la izquierda, datos a la derecha, consola abajo
      -- ============================================================
	  dapui.setup({
		  layouts = {
			  {
				  position = "right",
				  size = 40,
				  elements = {
					  { id = "scopes",      size = 0.30 },
					  { id = "watches",     size = 0.20 },
					  { id = "stacks",      size = 0.30 },
					  { id = "breakpoints", size = 0.20 },
				  },
			  },
			  {
				  position = "bottom",
				  size = 12,
				  elements = {
					  { id = "repl",    size = 0.5 },
					  { id = "console", size = 0.5 },
				  },
			  },
		  },
		  floating = { border = "rounded" },
		  render = { indent = 1 },
	  })

	  -- ============================================================
	  -- Abrir/cerrar UI automáticamente con el debug
	  -- ============================================================

	  dap.listeners.before.attach.dapui_config = function()
		  dapui.open()
	  end
	  dap.listeners.before.launch.dapui_config = function()
		  dapui.open()
	  end
	  dap.listeners.before.event_terminated.dapui_config = function()
		  dapui.close()
	  end
	  dap.listeners.before.event_exited.dapui_config = function()
		  dapui.close()
	  end

  end,
}
