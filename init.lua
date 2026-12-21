--------------------------------------------------------------------------------
-- Diagnostics settings
--------------------------------------------------------------------------------
vim.diagnostic.config({
    signs = { 
        severity = { min = vim.diagnostic.severity.WARN }
    },
    virtual_text = {
        severity = { min = vim.diagnostic.severity.WARN }
    },
    underline = {
        severity = { min = vim.diagnostic.severity.WARN }
    },
    update_in_insert = true,
    severity_sort = true
})

-- Always show sign column (even if there are no errors)
vim.opt.signcolumn="yes"
 
-- Keybinds (matching defaults in nvim 0.10+)
-- vim.api.nvim_set_keymap('n', '<C-W>d', ':lua vim.diagnostic.open_float()<CR>', {noremap=true})
-- vim.api.nvim_set_keymap('n', '[d', ':lua vim.diagnostic.goto_prev()<CR>', {noremap=true})
-- vim.api.nvim_set_keymap('n', ']d', ':lua vim.diagnostic.goto_next()<CR>', {noremap=true})
--------------------------------------------------------------------------------



--------------------------------------------------------------------------------
-- Autocompletion
--------------------------------------------------------------------------------
local cmp = require('cmp')
cmp.setup({
    formatting = {
        format = function(_, item)
            -- Limit width of items to 20 characters
            -- so suggestion window is not massive
            item.abbr = string.sub(item.abbr, 1, 20)
            -- item.menu = ""
            -- item.kind = ""
            return item
        end
    },
    mapping = cmp.mapping.preset.insert({
        ['<C-Space>'] = cmp.mapping.complete(),
        ['<CR>'] = cmp.mapping.confirm {
            behavior = cmp.ConfirmBehavior.Replace,
            select = true
        },
        ['<Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_next_item()
            else
                fallback()
            end
        end, { 'i', 's' }),
        ['<S-Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_prev_item()
            else
                fallback()
            end
        end, { 'i', 's' }),
    }),
    sources = {
        { name = 'nvim_lsp' }
    }
})

-- Enable autocomplete
require('cmp').setup { 
    completion = {
        autocomplete = { require('cmp.types').cmp.TriggerEvent.TextChanged }
    }
}

-- Limit menu height
-- vim.opt.pumheight=30
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- Setup of language servers and autocomplete
--------------------------------------------------------------------------------

-- Wrapper to enable different servers b/c I'm stuck with nvim 0.10 even on latest
-- RHEL (10 at time of writing) for now. So... use deprecated things I guess
local function setup_lsp(server, opts)
    opts = opts or {}
    if vim.fn.has("nvim-0.11") == 1 then
        -- Actually supported API
        vim.lsp.config(server, opts)
        vim.lsp.enable(server)
    else
        -- Fallback to deprecated API and configs. Gamble if these work, but better than nothing
        local ok, lspconfig = pcall(require, "lspconfig")
        if ok and lspconfig[server] then
            lspconfig[server].setup(opts)
        end
    end
end

-- pyright (python)
if vim.fn.executable('basedpyright-langserver') == 1 then
    setup_lsp('basedpyright', {
        capabilities = require('cmp_nvim_lsp').default_capabilities()
    })
elseif vim.fn.executable('pyright-langserver') == 1 then
    setup_lsp('pyright', {
        capabilities = require('cmp_nvim_lsp').default_capabilities()
    })
end


-- clangd (c, c++)
if vim.fn.executable('clangd') == 1 then
    setup_lsp('clangd', {
        capabilities = require('cmp_nvim_lsp').default_capabilities(),
        cmd = { 'clangd', '--header-insertion=never' }
    })
end


-- rust-analyzer (rust)
if vim.fn.executable('rust-analyzer') == 1 then
    setup_lsp('rust_analyzer', {
        capabilities = require('cmp_nvim_lsp').default_capabilities(),
        settings = {
            ['rust-analyzer'] = {
                diagnostics = { enable = true },
            }
        },
    })
end

-- Helper command to toggle inlay type hints
-- TODO: Probably broken on 0.10
vim.api.nvim_create_user_command(
    "LspInlayHintToggle",
    function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
    end,
    { desc = "Toggles language server inlay hints" }
)

-- Helper command to run formatter
-- TODO: Probably broken on 0.10
vim.api.nvim_create_user_command("LspFormat", function()
  vim.lsp.buf.format({ async = true })
end, { desc = "Format current buffer with LSP" })

-- Helper command to organize imports
-- TODO: Probably broken on 0.10
local function lsp_organize_imports()
end

vim.api.nvim_create_user_command("LspOrganizeImports", function()
  vim.lsp.buf.code_action({
    context = { only = { "source.organizeImports" } },
    apply = true,
  })
end, { desc = "Organize imports via LSP" })
--------------------------------------------------------------------------------
