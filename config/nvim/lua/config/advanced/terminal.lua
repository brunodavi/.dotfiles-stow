local map = vim.keymap.set

local terminal_buf = nil

local function open_terminal()
    if terminal_buf
        and vim.api.nvim_buf_is_valid(terminal_buf)
        and vim.bo[terminal_buf].buftype == "terminal"
    then
        for _, win in ipairs(vim.api.nvim_list_wins()) do
            if vim.api.nvim_win_get_buf(win) == terminal_buf then
                vim.api.nvim_set_current_win(win)
                vim.cmd("startinsert")
                return
            end
        end

        vim.cmd("botright 12split")
        vim.api.nvim_set_current_buf(terminal_buf)
        vim.cmd("startinsert")
        return
    end

    vim.cmd("botright 12split")
    vim.cmd("terminal")

    terminal_buf = vim.api.nvim_get_current_buf()

    vim.cmd("startinsert")
end

map("n", "<leader>t", open_terminal, {
    desc = "open/focus terminal",
})

map("t", "<Esc>", [[<C-\><C-n>]], {
    desc = "exit terminal mode",
})

map("t", "<C-h>", [[<C-\><C-n><C-w>h]], { desc = "window left" })
map("t", "<C-j>", [[<C-\><C-n><C-w>j]], { desc = "window down" })
map("t", "<C-k>", [[<C-\><C-n><C-w>k]], { desc = "window up" })
map("t", "<C-l>", [[<C-\><C-n><C-w>l]], { desc = "window right" })
