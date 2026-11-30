return {
    {
        "MasterTemple/hindsight.nvim",
        dev = true, -- use ~/Development/nvim-plugins/hindsight.nvim when present
        dependencies = { "nvim-telescope/telescope.nvim" },
        cmd = {
            "Hindsight",
            "HindsightFiles",
            "HindsightHunks",
            "HindsightAllHunks",
            "HindsightQuickfix",
            "HindsightClear",
            "HindsightToggle",
            "HindsightResume",
            "HindsightHistory",
            "HindsightReview",
            "HindsightReviewPick",
            "HindsightReviewHere",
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

            -- review = { context = 3, foldlevel = 99, open = "current" }, -- :HindsightReview buffer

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
            require("hindsight").setup(opts)
            require("telescope").load_extension("hindsight")
        end,
        keys = {
            { "<leader>gd", "<cmd>Hindsight<cr>", desc = "Hindsight: pick commits" },
            { "<leader>gf", "<cmd>HindsightFiles<cr>", desc = "Hindsight: changed files" },
            { "<leader>gh", "<cmd>HindsightHunks<cr>", desc = "Hindsight: changes in buffer" },
            { "<leader>gH", "<cmd>HindsightAllHunks<cr>", desc = "Hindsight: all changes" },
            { "<leader>gq", "<cmd>HindsightQuickfix<cr>", desc = "Hindsight: changes to quickfix" },
            { "<leader>gr", "<cmd>HindsightReview<cr>", desc = "Hindsight: review changes (neo-tree node / repo)" },
            { "<leader>gR", "<cmd>HindsightReviewPick<cr>", desc = "Hindsight: review a directory (pick)" },
            { "<leader>g.", "<cmd>HindsightReviewHere<cr>", desc = "Hindsight: review this file's directory" },
            { "<leader>gt", "<cmd>HindsightToggle<cr>", desc = "Hindsight: toggle / resume last" },
            { "<leader>gl", "<cmd>HindsightHistory<cr>", desc = "Hindsight: history" },
            { "<leader>gx", "<cmd>HindsightClear<cr>", desc = "Hindsight: clear" },
        },
    },
}
