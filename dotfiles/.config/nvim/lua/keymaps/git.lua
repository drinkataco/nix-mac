local map = vim.keymap.set

-- Keep Git mappings close to Fugitive and terminal-first workflows.
map("n", "<leader>gg", "<cmd>Git<CR>", { desc = "Git status" })
map("n", "<leader>gs", "<cmd>Git<CR>", { desc = "Git status" })
map("n", "<leader>gb", "<cmd>Git blame<CR>", { desc = "Git blame" })
map("n", "<leader>gd", "<cmd>Gvdiffsplit<CR>", { desc = "Git diff split" })
map("n", "<leader>g2", "<cmd>diffget //2<CR>", { desc = "Use left diff version" })
map("n", "<leader>g3", "<cmd>diffget //3<CR>", { desc = "Use right diff version" })
map("n", "<leader>gp", "<cmd>diffput<CR>", { desc = "Push current diff changes" })
map("n", "<leader>ga", "<cmd>Git add %<CR>", { desc = "Git add current file" })
map("n", "<leader>gc", "<cmd>BCommits<CR>", { desc = "Buffer commits" })
map("n", "<leader>gv", "<cmd>CodeDiff<CR>", { desc = "Review working changes" })
map("n", "<leader>gV", function()
  local base = vim.fn.systemlist("git rev-parse --abbrev-ref origin/HEAD")[1]
  if vim.v.shell_error ~= 0 then
    base = "main"
  end
  vim.cmd("CodeDiff " .. base .. "...")
end, { desc = "Review branch vs default branch" })
map("n", "<leader>gx", "<cmd>tabnew | terminal lazygit<CR>", { desc = "Open lazygit" })
map("n", "<leader>gl", "<cmd>tabnew | terminal lazygit<CR>", { desc = "Open lazygit" })
