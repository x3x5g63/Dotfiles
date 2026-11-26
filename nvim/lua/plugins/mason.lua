-- Copyright (c) 2026 x3x5g63. All rights reserved.
-- The source code is released under the MIT License.
--
--- @module 'mason'
--- @author x3x5g63 <x3x5g63@gmail.com>
--- @date 2026-11-12
--- @description Mason installer for LSP servers, DAP and linters

vim.pack.add({
    { src = "https://github.com/mason-org/mason.nvim" },
})

local opts = {
    ui = {
        icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗",
        },
    },
    ensure_installed = {
        -- LSP servers (matching your vim.lsp.enable() config)

        --[[
            use brew install
            Lua Lsp(lua_ls): lua-language-server
            Go Lsp: gopls
            Go lint: golangci-lint
            Rust Lsp: rust-analyzer
        ]]

        --[[
            use go install to gopath
            Golang: goimports
            Golang: gofumpt
        ]]

        --[[ for ai agent to use lint and format cli: use brew install
            Lua Formatters:                 stylua
            yaml Formatters:                yamlfmt
            TypeScript & Json Formatters:   oxfmt

            Lua Lint:               selene
            Yaml Lint:              yamllint
            TypeScript Lint:        oxlint
        ]]

        "yaml-language-server", -- YAML LSP yamlls
        "json-lsp", -- JSON LSP  jsonls
        "bash-language-server", -- Bash LSP bashls
        "fish-lsp", -- Fish LSP fish
        "sqls", -- SQL LSP
        "marksman", -- Markdown LSP
        "pyright", -- Python LSP

        -- Formatters (for conform.nvim and general use)
        "sqlfmt", -- Sql
        "ruff", -- Python
        "shfmt", -- Shell
        "tombi", -- toml Formatters & LSP

        -- -- Linters
        "jsonlint", -- JSON
        "shellcheck", -- Shell
        "sqlfluff", -- SQL
        "markdownlint", -- Markdown

        -- Debuggers--
        "delve", -- Go debugger
    },
}

require("mason").setup({ ui = opts.ui })

-- Auto-install ensure_installed tools with better error handling
local registry = require("mason-registry")
local function ensure_installed()
    for _, tool in ipairs(opts.ensure_installed) do
        if registry.has_package(tool) then
            local p = registry.get_package(tool)
            if not p:is_installed() then
                vim.notify("Mason: Installing " .. tool .. "...", vim.log.levels.INFO)
                p:install():once("closed", function()
                    if p:is_installed() then
                        vim.notify("Mason: Successfully installed " .. tool, vim.log.levels.INFO)
                    else
                        vim.notify("Mason: Failed to install " .. tool, vim.log.levels.ERROR)
                    end
                end)
            end
        else
            vim.notify("Mason: Package '" .. tool .. "' not found", vim.log.levels.WARN)
        end
    end
end

local function has_missing_tools()
    for _, tool in ipairs(opts.ensure_installed) do
        if not registry.has_package(tool) or not registry.get_package(tool):is_installed() then
            return true
        end
    end
    return false
end

local function install_missing()
    if not has_missing_tools() then
        return
    end
    if registry.refresh then
        registry.refresh(ensure_installed)
    else
        ensure_installed()
    end
end

-- Registry refresh hits the network; keep it off the startup path.
vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
        vim.schedule(install_missing)
    end,
})
