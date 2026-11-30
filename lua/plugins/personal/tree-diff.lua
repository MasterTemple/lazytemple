return {
    {
        -- Local-only (no remote), so it lives in plugins/personal
        dir = "~/Development/nvim-plugins/tree-diff.nvim",
        dependencies = { "nvim-telescope/telescope.nvim" },
        cmd = {
            "TreeDiff",
            "TreeDiffFiles",
            "TreeDiffHunks",
            "TreeDiffAllHunks",
            "TreeDiffQuickfix",
            "TreeDiffClear",
            "TreeDiffToggle",
            "TreeDiffResume",
            "TreeDiffHistory",
        },
        opts = {
            -- log_args = { "--all" }, -- show commits from every branch in the picker
            -- gitsigns = true, -- also point gitsigns at the chosen base

            -- Symbols
            signs = {
                -- add = { text = "┃" },
                -- change = { text = "┃" },
                -- delete = { text = "▁" },
                -- topdelete = { text = "▔" },
                -- numhl = false, -- color the line number too
                -- linehl = false, -- tint the whole changed line too
            },
            tree = {
                -- dir_icon = "●",
                -- status_text = { A = "A", M = "M", D = "D", R = "R", ["?"] = "?" },
            },

            -- history = { enabled = true, max = 50 }, -- remembered comparisons per repo

            -- Colors: "#hex" (fg; bg for *_line), a highlight group name to link, or { fg=, bg=, bold= }
            colors = {
                add = "#9ece6a",
                change = "#e0af68",
                delete = "#f7768e",
                -- add_line = "#1f2d1f",
                -- change_line = "#2d2a1f",
                -- delete_line = "#2d1f22",
                -- tree_added = "#9ece6a",
                -- tree_untracked = "#7dcfff",
                -- tree_modified = "#e0af68",
                -- tree_deleted = "#f7768e",
                -- tree_renamed = "#bb9af7",
                -- tree_dir = "Comment",
            },
        },
        config = function(_, opts)
            require("tree-diff").setup(opts)
            require("telescope").load_extension("tree_diff")
        end,
        keys = {
            { "<leader>gd", "<cmd>TreeDiff<cr>", desc = "TreeDiff: pick commits" },
            { "<leader>gf", "<cmd>TreeDiffFiles<cr>", desc = "TreeDiff: changed files" },
            { "<leader>gh", "<cmd>TreeDiffHunks<cr>", desc = "TreeDiff: changes in buffer" },
            { "<leader>gH", "<cmd>TreeDiffAllHunks<cr>", desc = "TreeDiff: all changes" },
            { "<leader>gq", "<cmd>TreeDiffQuickfix<cr>", desc = "TreeDiff: changes to quickfix" },
            { "<leader>gt", "<cmd>TreeDiffToggle<cr>", desc = "TreeDiff: toggle / resume last" },
            { "<leader>gl", "<cmd>TreeDiffHistory<cr>", desc = "TreeDiff: history" },
            { "<leader>gx", "<cmd>TreeDiffClear<cr>", desc = "TreeDiff: clear" },
        },
    },
}
