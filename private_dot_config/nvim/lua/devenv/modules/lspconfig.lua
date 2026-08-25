return {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
        "hrsh7th/nvim-cmp",
        { "antosha417/nvim-lsp-file-operations", config = true },
    },
    config = function()
        local cmp_nvim_lsp = require("cmp_nvim_lsp")
        local keymap = vim.keymap -- for conciseness
        local opts = { noremap = true, silent = true }

        local on_attach = function(client, bufnr)
            opts.buffer = bufnr

            -- KEYBINDINGS
            opts.desc = "Go to declaration"
            keymap.set("n", "gD", vim.lsp.buf.declaration, opts) -- go to declaration

            opts.desc = "Show LSP definitions"
            keymap.set("n", "gd", vim.lsp.buf.definition, opts) -- show lsp definitions

            opts.desc = "Show documentation for what is under cursor"
            keymap.set("n", "K", vim.lsp.buf.hover, opts) -- show documentation for what is under cursor

            opts.desc = "Show LSP implementations"
            keymap.set("n", "gi", vim.lsp.buf.implementation, opts) -- show lsp implementations

            -- fbardos: disabled, because causes interference with gt (go-to next tab)
            -- opts.desc = "Show LSP type definitions"
            -- keymap.set("n", "gt", "<cmd>Telescope lsp_type_definitions<CR>", opts) -- show lsp type definitions

            opts.desc = "Show LSP error diagnostics"
            keymap.set("n", "<leader>e", "<cmd>lua vim.diagnostic.open_float()<CR>", opts) -- show lsp error diagnostics

            opts.desc = "Show LSP references"
            keymap.set("n", "gr", "<cmd>Telescope lsp_references<CR>", opts) -- show definition, references

            opts.desc = "See available code actions"
            keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts) -- see available code actions, in visual mode will apply to selection

            vim.opt.updatetime = 300
            -- No highlighting references anymore, will be handled by Treesitter directly
	    -- (using the colors from colorscheme)
        end

        -- used to enable autocompletion (assign to every lsp server config)
        local capabilities = cmp_nvim_lsp.default_capabilities()

        -- Change the Diagnostic symbols in the sign column (gutter)
        -- (not in youtube nvim video)
        -- local signs = { Error = " ", Warn = " ", Hint = "󰠠 ", Info = " " }
        -- for type, icon in pairs(signs) do
        --     local hl = "DiagnosticSign" .. type
        --     vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
        -- end

        -- configure html server
        vim.lsp.config("html", {
            capabilities = capabilities,
            on_attach = on_attach,
        })
	    vim.lsp.enable("html")

        -- configure css server
        vim.lsp.config("cssls", {
            capabilities = capabilities,
            on_attach = on_attach,
        })
	    vim.lsp.enable("cssls")

	    -- configure yaml server
        vim.lsp.config("yamlls", {
            capabilities = capabilities,
            on_attach = on_attach,
            settings = {
                redhat = {
                    telemetry = {
                        enabled = false,
                    },
                },
                yaml = {
                    format = {
                        enable = false,
                    },
                },
            },
        })

        -- configure python server
        vim.lsp.config("pyright", {
            capabilities = capabilities,
            on_attach = on_attach,
            settings = {
                python = {
                    analysis = {
		                -- 2025-02-22 (fbardos): After some consideration, temporary reenable autoImportCompletions
		                -- This will make autoimport easier when inside a python file (accept with <Return>).
		                -- After this, isort will sort the imports, but make sure that force_single_line = true is set
		                -- in pyproject.toml.
                        autoImportCompletions = true,
                        -- -- Disable auto-complete suggestions in autocomplete (a lot of suggestions)
                        -- autoImportCompletions = false,
                        -- Performance improvements
                        autoSearchPaths = true,
                        useLibraryCodeForTypes = true,
                        diagnosticMode = 'openFilesOnly',
                    }
                }
            }
        })
	    vim.lsp.enable("pyright")

        -- configure lua server (with special settings)
        vim.lsp.config("lua_ls", {
            capabilities = capabilities,
            on_attach = on_attach,
            settings = { -- custom settings for lua
                Lua = {
                    -- make the language server recognize "vim" global
                    diagnostics = {
                        globals = { "vim" },
                    },
                    workspace = {
                        -- make language server aware of runtime files
                        library = {
                            [vim.fn.expand("$VIMRUNTIME/lua")] = true,
                            [vim.fn.stdpath("config") .. "/lua"] = true,
                        },
                    },
                },
            },
        })
	    vim.lsp.enable("pyright")

    end,
}
