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

  end
}
