-- Copyright (c) 2026 x3x5g63. All rights reserved.
-- The source code is released under the MIT License.
--
--- @module 'tsc'
--- @author x3x5g63 <x3x5g63@gmail.com>
--- @date 2026-11-24
--- @description desc...

local bin_cache = {} ---@type table<string, string>

--- Checks candidate tsc/tsgo binaries asynchronously for TypeScript 7.0+ (`--lsp`).
---@param bins string[]
---@param idx integer
---@param on_found fun(bin: string)
local function find_lsp_bin(bins, idx, on_found)
    local bin = bins[idx]
    if not bin then
        vim.notify("tsc: no binary supporting `--lsp` found (requires TypeScript 7.0+)", vim.log.levels.WARN)
        return
    end
    if vim.fn.executable(bin) ~= 1 then
        return find_lsp_bin(bins, idx + 1, on_found)
    end
    vim.system({ bin, "--version" }, { text = true }, function(out)
        local version = vim.version.parse(out.stdout or "")
        vim.schedule(function()
            if out.code == 0 and version ~= nil and version.major >= 7 then
                on_found(bin)
            else
                find_lsp_bin(bins, idx + 1, on_found)
            end
        end)
    end)
end

---@type vim.lsp.Config
return {
    settings = {
        ["js/ts"] = {
            inlayHints = {
                parameterNames = {
                    enabled = "literals",
                    suppressWhenArgumentMatchesName = true,
                },
                parameterTypes = { enabled = true },
                variableTypes = { enabled = true },
                propertyDeclarationTypes = { enabled = true },
                functionLikeReturnTypes = { enabled = true },
                enumMemberValues = { enabled = true },
            },
            referencesCodeLens = {
                enabled = true,
                showOnAllFunctions = true,
            },
            implementationsCodeLens = {
                enabled = true,
                showOnInterfaceMethods = true,
                showOnAllClassMethods = true,
            },
        },
    },
    cmd = function(dispatchers, config)
        local cmd = bin_cache[(config or {}).root_dir] or "tsc"
        return vim.lsp.rpc.start({ cmd, "--lsp", "--stdio" }, dispatchers)
    end,
    filetypes = {
        "javascript",
        "javascriptreact",
        "typescript",
        "typescriptreact",
    },
    root_dir = function(bufnr, on_dir)
        local root_markers = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }
        -- Give the root markers equal priority by wrapping them in a table
        root_markers = vim.fn.has("nvim-0.11.3") == 1 and { root_markers, { ".git" } } or vim.list_extend(root_markers, { ".git" })

        local deno_root = vim.fs.root(bufnr, { "deno.json", "deno.jsonc" })
        local deno_lock_root = vim.fs.root(bufnr, { "deno.lock" })
        local project_root = vim.fs.root(bufnr, root_markers) or vim.fs.root(bufnr, { "tsconfig.json", "jsconfig.json" })
        if deno_lock_root and (not project_root or #deno_lock_root > #project_root) then
            -- deno lock is closer than package manager lock, abort
            return
        end
        if deno_root and (not project_root or #deno_root >= #project_root) then
            -- deno config is closer than or equal to package manager lock, abort
            return
        end
        -- project is standard TS, not deno
        -- We fallback to the current working directory if no project root is found
        local root = project_root or vim.fn.getcwd()

        if bin_cache[root] then
            return on_dir(root)
        end

        local bins = {}

        for _, bin in ipairs({ "tsc", "tsgo" }) do
            bins[#bins + 1] = vim.fs.joinpath(root, "node_modules/.bin", bin)
            bins[#bins + 1] = bin
        end

        find_lsp_bin(bins, 1, function(bin)
            bin_cache[root] = bin
            on_dir(root)
        end)
    end,
}
