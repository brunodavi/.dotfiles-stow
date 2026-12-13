local map = vim.keymap.set

map("i", "jk", "<Esc>", { noremap = true, desc = "exit insert mode" })

map("n", "<Esc>", "<cmd>noh<CR>", { silent = true, desc = "clear search highlight" })

map("n", "<leader>q", "<cmd>q<CR>", { desc = "quit buffer" })
map("n", "<leader>w", "<cmd>w<CR>", { desc = "save buffer" })

map("n", "q", "<Nop>", { desc = "disable single q" })

map({ "n", "v" }, "<leader>y", '"+y', { desc = "copy to system clipboard" })


map("n", "<C-h>", "<C-w>h", { desc = "window left" })
map("n", "<C-j>", "<C-w>j", { desc = "window down" })
map("n", "<C-k>", "<C-w>k", { desc = "window up" })
map("n", "<C-l>", "<C-w>l", { desc = "window right" })
