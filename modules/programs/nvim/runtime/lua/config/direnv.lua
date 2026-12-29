local M = {}

local watched = { [".envrc"] = true, ["flake.lock"] = true, ["flake.nix"] = true }

-- the project whose environment nvim has: at first the one its shell loaded, which direnv names as -/path
local current = (vim.env.DIRENV_DIR or ""):match("^-(.+)")
local failed = false
local running = false
local queued
local bundled

-- the servers that weren't on PATH when their buffers opened
local function start_servers()
    vim.cmd.doautoall("nvim.lsp.enable FileType")

    if vim.fn.executable("rust-analyzer") == 0 then
        return
    end
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if
            vim.api.nvim_buf_is_loaded(buf)
            and vim.bo[buf].filetype == "rust"
            and vim.bo[buf].buftype == ""
            and #vim.lsp.get_clients({ bufnr = buf, name = "rust-analyzer" }) == 0
        then
            require("rustaceanvim.lsp").start(buf)
        end
    end
end

local function apply(env)
    for name, value in pairs(env) do
        vim.env[name] = value ~= vim.NIL and value or nil
    end
    -- direnv goes back to the shell's PATH, which lacks the tools nvim added to its own
    if env.PATH and not env.PATH:find(bundled, 1, true) then
        vim.env.PATH = env.PATH .. ":" .. bundled
    end
    start_servers()
end

local function load(root)
    if running then
        queued = root
        return
    end
    running = true

    vim.system(
        { "direnv", "export", "json" },
        { cwd = root, text = true },
        vim.schedule_wrap(function(out)
            running = false

            if out.stdout ~= "" then
                apply(vim.json.decode(out.stdout))
            end

            -- a project that failed is tried again on every visit: direnv does nothing until it is allowed or changes
            if out.code ~= 0 then
                current, failed = nil, true
                local reason = vim.trim((out.stderr:gsub("\27%[[%d;]*m", "")))
                vim.notify_once(reason, vim.log.levels.WARN, { title = "direnv" })
            elseif out.stdout ~= "" or not failed then
                current, failed = root, false
            end

            if queued then
                local next_root = queued
                queued = nil
                load(next_root)
            end
        end)
    )
end

function M.check(ev)
    local name = vim.api.nvim_buf_get_name(ev.buf)
    if name == "" or vim.bo[ev.buf].buftype ~= "" then
        return
    end
    if ev.event == "BufWritePost" and not watched[vim.fs.basename(name)] then
        return
    end

    local root = vim.fs.root(name, ".envrc")
    if root and (ev.event ~= "BufEnter" or root ~= current) then
        load(root)
    end
end

function M.setup(bin_path)
    if vim.fn.executable("direnv") == 0 then
        return
    end
    bundled = bin_path

    -- on focus too, for a flake updated or a project allowed from another terminal
    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "FocusGained" }, {
        desc = "Follow the project's direnv environment",
        callback = M.check,
    })
end

return M
