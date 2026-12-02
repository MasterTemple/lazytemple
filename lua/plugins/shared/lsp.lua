-- ============================================================
-- SECTION 5: LSP
-- LSP keymaps, server configuration, Mason tools installations
-- ============================================================

-- [[ LSP Configuration ]]
-- Brief aside: **What is LSP?**
--
-- LSP is an initialism you've probably heard, but might not understand what it is.
--
-- LSP stands for Language Server Protocol. It's a protocol that helps editors
-- and language tooling communicate in a standardized fashion.
--
-- In general, you have a "server" which is some tool built to understand a particular
-- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
-- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
-- processes that communicate with some "client" - in this case, Neovim!
--
-- LSP provides Neovim with features like:
--  - Go to definition
--  - Find references
--  - Autocompletion
--  - Symbol Search
--  - and more!
--
-- Thus, Language Servers are external tools that must be installed separately from
-- Neovim. This is where `mason` and related plugins come into play.
--
-- If you're wondering about lsp vs treesitter, you can check out the wonderfully
-- and elegantly composed help section, `:help lsp-vs-treesitter`

-- vim.lsp.config('topos', {
--   cmd = { 'topos-lsp' },
--   filetypes = { 'markdown', 'text' },
-- })
-- vim.lsp.enable('topos')

-- Useful status updates for LSP.
return {
    {
        "j-hui/fidget.nvim",
        opts = {},
        lazy = false,
        -- version = "889e2e9",
    },
    {
        "https://github.com/neovim/nvim-lspconfig",
        -- version = "deb0df6",
        config = function()
            local root_pattern = require("lspconfig.util").root_pattern
            --  This function gets run when an LSP attaches to a particular buffer.
            --    That is to say, every time a new file is opened that is associated with
            --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
            --    function will be executed to configure the current buffer
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
                callback = function(event)
                    -- NOTE: Remember that Lua is a real programming language, and as such it is possible
                    -- to define small helper and utility functions so you don't have to repeat yourself.
                    --
                    -- In this case, we create a function that lets us more easily define mappings specific
                    -- for LSP related items. It sets the mode, buffer and description for us each time.
                    local map = function(keys, func, desc, mode)
                        mode = mode or "n"
                        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
                    end

                    -- This is not Goto Definition, this is Goto Declaration.
                    -- map("gd", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
                    map("gd", "<cmd>Telescope lsp_definitions<cr>", "[G]oto [D]efinition")

                    -- The following two autocommands are used to highlight references of the
                    -- word under your cursor when your cursor rests there for a little while.
                    --    See `:help CursorHold` for information about when this is executed
                    --
                    -- When you move your cursor, the highlights will be cleared (the second autocommand).
                    local client = vim.lsp.get_client_by_id(event.data.client_id)
                    if client and client:supports_method("textDocument/documentHighlight", event.buf) then
                        local highlight_augroup =
                            vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = false })
                        vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
                            buffer = event.buf,
                            group = highlight_augroup,
                            callback = vim.lsp.buf.document_highlight,
                        })

                        vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
                            buffer = event.buf,
                            group = highlight_augroup,
                            callback = vim.lsp.buf.clear_references,
                        })

                        vim.api.nvim_create_autocmd("LspDetach", {
                            group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
                            callback = function(event2)
                                vim.lsp.buf.clear_references()
                                vim.api.nvim_clear_autocmds({ group = "kickstart-lsp-highlight", buffer = event2.buf })
                            end,
                        })
                    end

                    -- The following code creates a keymap to toggle inlay hints in your
                    -- code, if the language server you are using supports them
                    --
                    -- This may be unwanted, since they displace some of your code
                    if client and client:supports_method("textDocument/inlayHint", event.buf) then
                        map("<leader>lth", function()
                            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
                        end, "[L]SP [T]oggle Inlay [H]ints")
                    end
                end,
            })

            -- Enable the following language servers
            --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
            --  See `:help lsp-config` for information about keys and how to configure
            ---@type table<string, vim.lsp.Config>
            local servers = {
                -- clangd = {},
                -- gopls = {},
                -- pyright = {},
                -- rust_analyzer = {},
                --
                -- Some languages (like typescript) have entire language plugins that can be useful:
                --    https://github.com/pmizio/typescript-tools.nvim
                --
                -- But for many setups, the LSP (`ts_ls`) will work just fine
                -- Install: `sudo pacman -Syu typescript nodejs npm`
                ts_ls = {},

                stylua = {}, -- Used to format Lua code
                ruff = {},
                ty = {}, -- Python type checker / LSP (replaces pyright)

                -- Special Lua Config, as recommended by neovim help docs
                lua_ls = {
                    on_init = function(client)
                        client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

                        if client.workspace_folders then
                            local path = client.workspace_folders[1].name
                            if
                                path ~= vim.fn.stdpath("config")
                                and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
                            then
                                return
                            end
                        end

                        client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
                            runtime = {
                                version = "LuaJIT",
                                path = { "lua/?.lua", "lua/?/init.lua" },
                            },
                            workspace = {
                                checkThirdParty = false,
                                -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
                                --  See https://github.com/neovim/nvim-lspconfig/issues/3189
                                library = vim.tbl_extend("force", vim.api.nvim_get_runtime_file("", true), {
                                    "${3rd}/luv/library",
                                    "${3rd}/busted/library",
                                }),
                            },
                        })
                    end,
                    ---@type lspconfig.settings.lua_ls
                    settings = {
                        Lua = {
                            format = { enable = false }, -- Disable formatting (formatting is done by stylua)
                        },
                    },
                },
                html = {},
                emmet_language_server = {},
                cssls = {},
                taplo = {
                    filetypes = { "toml" },
                    -- Ensure it attaches even if you are not inside a git repository
                    root_dir = function(bufnr, on_dir)
                        local fname = vim.api.nvim_buf_get_name(bufnr)
                        on_dir(root_pattern("*.toml", ".git")(fname))
                    end,
                    settings = {
                        evenBetterToml = {
                            schema = {
                                repository = "https://tamasfe.dev",
                                enabled = true,
                            },
                        },
                    },
                },
                tailwindcss = {
                    filetypes = {
                        "html",
                        "css",
                        "rust",
                        "javascriptreact",
                        "typescriptreact",
                        "vue",
                        "svelte",
                    },
                    settings = {
                        tailwindCSS = {
                            userLanguages = {
                                rust = "html",
                            },
                            includeLanguages = {
                                rust = "html",
                            },
                            experimental = {
                                classRegex = {
                                    -- Simple pattern
                                    [[class: "(.*)"]],
                                    -- For multi-line patterns
                                    [[class\s*:\s*"([^"]*)"]],
                                    -- For variable assignments
                                    [[class\s*=\s*"([^"]*)"]],
                                    -- An attempt to allow for conditionals (`class: if bool { "my-tw-class" },`)
                                    [[class:[^"]*"(.*)"]],
                                },
                            },
                        },
                    },
                },
                oxlint = {},
                tinymist = {},
            }

            -- Automatically install LSPs and related tools to stdpath for Neovim
            require("mason").setup({})

            -- Ensure the servers and tools above are installed
            --
            -- To check the current status of installed tools and/or manually install
            -- other tools, you can run
            --    :Mason
            --
            -- You can press `g?` for help in this menu.
            -- Pinned versions: mason-registry may lag behind upstream releases
            local pinned = {
                ty = "1.0.0",
            }

            local ensure_installed = {}
            for name in pairs(servers) do
                table.insert(ensure_installed, pinned[name] and { name, version = pinned[name] } or name)
            end
            vim.list_extend(ensure_installed, {
                -- You can add other tools here that you want Mason to install
            })

            require("mason-tool-installer").setup({ ensure_installed = ensure_installed })

            for name, server in pairs(servers) do
                vim.lsp.config(name, server)
                vim.lsp.enable(name)
            end
        end,
    },
    {
        "mason-org/mason.nvim",
        -- version = "cbf8d28",
    },
    {
        "mason-org/mason-lspconfig.nvim",
        -- version = "7b01e29",
    },
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        -- version = "443f1ef",
    },
    {
        "nvimdev/lspsaga.nvim",
        -- version = "3e33a6a",
        config = function()
            require("lspsaga").setup({
                -- Breadcrumbs come from dropbar.nvim (shared/dropbar.lua)
                symbol_in_winbar = { enable = false },
            })

            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("lspsaga-lsp-attach", { clear = true }),
                callback = function(event)
                    local map = function(keys, func, desc, mode)
                        mode = mode or "n"
                        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = desc })
                    end

                    -- Rename variable
                    map("<leader>lra", ":Lspsaga rename<CR>", "[L]SP [R]ename [A]ll")

                    -- Symbol outline
                    -- https://nvimdev.github.io/lspsaga/outline/
                    map("<leader>lo", ":Lspsaga outline<CR>", "[L]SP [O]utline")

                    -- Code Action (normally `vim.lsp.buf.code_action`)
                    map("<leader><enter>", ":Lspsaga code_action<CR>", "LSP Code Action", { "n", "x" })
                end,
            })
        end,
        dependencies = {
            "nvim-treesitter/nvim-treesitter", -- optional
            "nvim-tree/nvim-web-devicons", -- optional
        },
    },

    -- TODO: Do I need this if I have LspSaga outline?
    -- {
    --   "simrat39/symbols-outline.nvim",
    --   version = "564ee65",
    --   opts = {
    --     position = "right",
    --     relative_width = false,
    --     width = 48,
    --   },
    -- },
}
