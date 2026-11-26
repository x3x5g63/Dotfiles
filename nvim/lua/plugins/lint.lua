-- Copyright (c) 2026 x3x5g63. All rights reserved.
-- The source code is released under the MIT License.
--
--- @module 'lint'
--- @author x3x5g63 <x3x5g63@gmail.com>
--- @date 2026-11-12
--- @description nvim-lint linters triggered on read, write and filetype

vim.pack.add({
    { src = "https://github.com/mfussenegger/nvim-lint" },
})

local configured = false
local config_dir = vim.fn.stdpath("config")

-- 各 Linter 的项目配置文件查找列表与 nvim 全局回退参数
local fallback_configs = {
    markdownlint = {
        files = { ".markdownlint.json", ".markdownlint.jsonc", ".markdownlint.yaml", ".markdownlint.yml" },
        args = { "--stdin", "--config", vim.fs.joinpath(config_dir, ".markdownlint.json") },
    },
    selene = {
        files = { "selene.toml" },
        args = { "--display-style", "json", "--config", vim.fs.joinpath(config_dir, "selene.toml"), "-" },
    },
    yamllint = {
        files = { ".yamllint", ".yamllint.yaml", ".yamllint.yml" },
        args = { "--format", "parsable", "-c", vim.fs.joinpath(config_dir, ".yamllint"), "-" },
    },
    oxlint = {
        files = { ".oxlintrc.json" },
        args = { "--format", "github", "-c", vim.fs.joinpath(config_dir, ".oxlintrc.json") },
    },
    golangcilint = {
        files = { ".golangci.yml", ".golangci.yaml", ".golangci.toml", ".golangci.json" },
        insert = { "-c", vim.fs.joinpath(config_dir, ".golangci.yml") },
    },
}

-- BufReadPost fires before filetype detection on startup (ft is empty)
-- add FileType to load lint on startup
vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "FileType" }, {
    group = vim.api.nvim_create_augroup("User_LintInit", { clear = true }),
    callback = function(args)
        if vim.b[args.buf].bigfile then
            return
        end
        local lint = require("lint")

        if not configured then
            lint.linters_by_ft = {
                go = { "golangcilint" },
                lua = { "selene" },
                sh = { "shellcheck" },
                yaml = { "yamllint" },
                json = { "jsonlint" },
                sql = { "sqlfluff" },
                python = { "ruff" },
                markdown = { "markdownlint" },
                javascript = { "oxlint" },
                javascriptreact = { "oxlint" },
                typescript = { "oxlint" },
                typescriptreact = { "oxlint" },
                fish = { "fish" }, -- comes with Fish installation
            }

            lint.linters.sqlfluff.args = {
                "lint",
                "--format=json",
                "--dialect=mysql",
                "-",
            }
            configured = true
        end

        lint.try_lint(nil, {
            wrap_linter = function(linter)
                local spec = fallback_configs[linter.name]
                if not spec then
                    return linter
                end
                local found = vim.fs.find(spec.files, {
                    upward = true,
                    path = vim.fn.expand("%:p:h"),
                })[1]
                if not found then
                    if spec.args then
                        linter.args = spec.args
                    elseif spec.insert and type(linter.args) == "table" then
                        table.insert(linter.args, 2, spec.insert[1])
                        table.insert(linter.args, 3, spec.insert[2])
                    end
                end
                return linter
            end,
        })
    end,
})
