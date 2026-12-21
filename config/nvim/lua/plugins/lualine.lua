return {
    "nvim-lualine/lualine.nvim",
    config = function()
        require('lualine').setup({
            options = {
                theme = 'dracula'
            },
            sections = {
                lualine_x = {
                    -- LSP/plugin progress, fed by the LspProgress bridge in lsp-config.lua
                    function() return vim.ui.progress_status() end,
                    'encoding', 'fileformat', 'filetype',
                },
            },
        })
    end
}
