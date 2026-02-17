-- lazy.nvim configuration example for netcoredbg
return {
  "kmiterror/dotnet-debug.nvim",
  dependencies = { "mfussenegger/nvim-dap" },
  opts = {
    -- Path to the netcoredbg executable.
    -- This can vary based on your installation method (e.g., global install, specific version).
    -- IMPORTANT: You must update this path to your actual netcoredbg installation.
    debugger_path = "/usr/bin/netcoredbg",
    -- netcoredbg typically does not require a separate signer, so signer_path can be omitted
    -- or set to nil.
    -- signer_path = nil,
  },
  config = function(_, opts)
    require("dotnet-debug").setup(opts)
  end,
}
