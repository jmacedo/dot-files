-- Reload configs
vim.keymap.set("n", "<leader>r", ":update<CR>:source<CR>", { desc = "Reload nvim configurations." })

-- Plugin Manager: Lazy nvim
vim.keymap.set("n", "<leader>pp", ":Lazy<CR>", { desc = "Open lazy nvim screen." })

-- Mason LSP manager
vim.keymap.set("n", "<leader>pm", ":Mason<CR>", { desc = "Open mason screen." })

-- Neotree
vim.keymap.set("n", "<leader>eo", ":Neotree<CR>", { desc = "Open neotree visualization." })
vim.keymap.set("n", "<leader>ec", ":Neotree close<CR>", { desc = "Close neotree visualization." })
vim.keymap.set({"n", "i"}, "<C-e>", ":Neotree toggle<CR>", { desc = "Toggle neotree visualization." })

-- Save: CTRL+s or CTRL+SHIFT+s (quit)
vim.keymap.set({ "n", "i" }, "<C-s>", "<Esc>:w<CR>", { desc = "Save document." })
vim.keymap.set({ "n", "i" }, "<C-S-s>", "<Esc>:wq<CR>", { desc = "Save document and quit." })

-- Close: CTRL+SHIFT+q
vim.keymap.set({"n", "i"}, "<C-S>q", "<Esc>:q<CR>", { desc = "Close document." })

-- Selection: all: CTRL+a
vim.keymap.set("n", "<C-a>", "ggVG", { desc = "Select all text." })

-- Selection: word: CTRL+P
vim.keymap.set("n", "<C-p>", "viw", { desc = "Select the word under cursor." })

-- Selection: context: CTRL+SHIFT+a
vim.keymap.set({"n", "i"}, "<C-S-a>", function()
    -- Requires tree-sitter.
    local node = vim.treesitter.get_node()

    if not node then
        vim.notify("No syntatic node found.")
        return
    end

    local start_row, start_column, end_row, end_column = node:range()

    -- Put the cursor at start of the context node text.
    vim.api.nvim_win_set_cursor(0, { start_row + 1, start_column })

    -- Starts nvim"s visual mode.
    vim.cmd("normal! v")

    -- Move the cursor to the end of the context node text.
    vim.api.nvim_win_set_cursor(0, {
        end_row + 1,
        math.max(start_column, end_column - 1)
    })
end, { desc = "Select syntatic context." })

-- Selection: Motions: SHIFT|SHIFT+CTRL (normal + visual).
--[[
local selection_motions = {
    { "<S-Left>", "<Left>" },
    { "<S-Right>", "<Right>" },
    { "<S-Up>", "<Up>" },
    { "<S-Down>", "<Down>" },
    { "<S-C-Left>", "<C-Left>" },
    { "<S-C-Right>", "<C-Right>" },
    { "<S-Home>", "<Home>" },
    { "<S-End>", "<End>" },
    { "<S-C-Home>", "<C-Home>" },
    { "<S-C-End>", "<C-End>" },
}

for _, motion in ipairs(selection_motions) do
    local key, move = motion[1], motion[2]
    vim.keymap.set("n", key, "v" .. move, { desc = "Start visual selection: " .. key })
    vim.keymap.set("v", key, move, { desc = "Extend visual selection: " .. key })
end
--]]

-- Folding: Toggle: <leader>z
vim.keymap.set("n", "<leader>z", "za", { desc = "Toggle folding" })

-- Folding: Toggle all: <leader>za
vim.keymap.set("n", "<leader>za", function()
    if vim.wo.foldlevel > 0 then
        vim.cmd("normal! zM")
    else
        vim.cmd("normal! zR")
    end
end, { desc = "Toggle all foldings." })

-- Tabs
vim.keymap.set("n", "<leader>tn", "<cmd>TablineNew<CR>", { desc = "New tab" })
vim.keymap.set("n", "<leader>tq", "<cmd>TablineClose<CR>", { desc = "Close tab" })
vim.keymap.set("n", "<leader>tr", "<cmd>TablineRename<CR>", { desc = "Rename tab" })

-- Tabs: Navigation: CTRL+PageUp/PageDown.
vim.keymap.set("n", "<C-PageUp>", "<cmd>TablinePrevious<CR>", { desc = "Previous tab" })
vim.keymap.set("n", "<C-PageDown>", "<cmd>TablineNext<CR>", { desc = "Next tab" })

-- Tabs: Moving: CTRL+SHIFT+PageUp/PageDown.
vim.keymap.set("n", "<C-S-PageUp>", "<cmd>TablineMoveBackward<CR>", { desc = "Move tab backward" })
vim.keymap.set("n", "<C-S-PageDown>", "<cmd>TablineMoveForward<CR>", { desc = "Move tab forward" })

-- Tabs: Direct selection: CTRL+[1-9] or <leader>t[1-9].
for i = 1, 9 do
    local desc = "Go to tab " .. i
    vim.keymap.set("n", "<C-" .. i .. ">", "<cmd>TablineSelect " .. i .. "<CR>", { desc = desc })
    vim.keymap.set("n", "<leader>t" .. i, "<cmd>TablineSelect " .. i .. "<CR>", { desc = desc })
end

-- Windows: Navigation: CTRL+CMD+[Arrows]
vim.keymap.set('n', '<C-S>e', '<C-w>l', { noremap = true, silent = true, desc = 'Right window' })
--[[
vim.keymap.set('n', '<C-D-Left>', '<C-w>h', { noremap = true, silent = true, desc = 'Left window' })
vim.keymap.set('n', '<C-D-Down>', '<C-w>j', { noremap = true, silent = true, desc = 'Bottom window' })
vim.keymap.set('n', '<C-D-Up>', '<C-w>k', { noremap = true, silent = true, desc = 'Up window' })
vim.keymap.set('n', '<C-D-Right>', '<C-w>l', { noremap = true, silent = true, desc = 'Right window' })
--]]
