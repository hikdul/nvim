
-- ########################
-- basic commands
-- ########################
vim.keymap.set("n", " w", ":w<CR>",{noremap = true,silent = true})
vim.keymap.set("n", " ww", ":wa!<CR>",{noremap = true,silent = true})
vim.keymap.set("n", " q", ":qa<CR>",{noremap = true,silent = true})
vim.keymap.set("n", " wq", ":wqa!<CR>",{noremap = true,silent = true})

-- ########################
-- Tab commans
-- ########################
vim.keymap.set("n", " tb", ":bn<CR>",{noremap = true,silent = true})
vim.keymap.set("n", " tn", ":bp<CR>",{noremap = true,silent = true})
vim.keymap.set("n", " tx", ":bd<CR>",{noremap = true,silent = true})


-- ########################
-- Mov commans
-- ########################
vim.keymap.set("n", "<C-l>", "10l", { noremap = true, silent = true })
vim.keymap.set("n", "<C-h>", "10h", { noremap = true, silent = true })
vim.keymap.set("n", "<C-j>", "10j", { noremap = true, silent = true })
vim.keymap.set("n", "<C-k>", "10k", { noremap = true, silent = true })

-- ########################
-- Debug commans
-- ########################
-- crear el break point
vim.keymap.set("n", " bb"  ":DapToggleBreakpoint", { noremap = true, silent = true }) 
-- Para que inicie el DebugServer
vim.keymap.set("n", "<C-F5>", ":DapContinue<CR>") 

--:lua require('dap').toggle_breakpoint()
--:lua require('dap').step_over()
--:lua require('dap').step_into()
--:lua require('dap').step_out()
--:lua require('dap').terminate()

                                                                                                                                                                                                                                                                      
