return {
    {
        'junegunn/vim-easy-align',

        keys = {
            { 'ga', mode = { 'n', 'x' }, desc = 'EasyAlign' },
            { 'gA', mode = { 'n', 'x' }, desc = 'Live EasyAlign' },
        },

        init = function()
            -- Avoid expensive fold recalculation while aligning.
            vim.g.easy_align_bypass_fold = 1

            -- Custom delimiter: ; means align around ::
            vim.g.easy_align_delimiters = {
                [';'] = {
                    pattern = '::',
                    left_margin = 1,
                    right_margin = 1,
                },
            }
        end,

        config = function()
            vim.keymap.set(
                { 'n', 'x' },
                'ga',
                '<Plug>(EasyAlign)',
                { remap = true, desc = 'EasyAlign' }
            )

            vim.keymap.set(
                { 'n', 'x' },
                'gA',
                '<Plug>(LiveEasyAlign)',
                { remap = true, desc = 'Live EasyAlign' }
            )
        end,
    },
}
