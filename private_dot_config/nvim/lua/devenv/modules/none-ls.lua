-- null-ls is not maintained anymore
-- switched to none-ls as drop in replacement
return {
    "nvimtools/none-ls.nvim",
    event = "LspAttach",
    config = function()
        local null_ls = require("null-ls")
        null_ls.setup({
            sources = {
                null_ls.builtins.formatting.stylua,
                null_ls.builtins.formatting.prettier,
            },
        })
    end,
}
