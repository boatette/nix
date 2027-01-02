local M = {}

-- the commit compared with, by repo
local bases = {}

local function notify(msg, level)
    vim.notify(msg, level or vim.log.levels.INFO, { title = "Git" })
end

local function git(root, ...)
    local out = vim.system({ "git", ... }, { cwd = root, text = true }):wait()
    return out.code == 0 and vim.trim(out.stdout) or nil
end

-- the commit this branch left the default one at, and the name of that branch
local function branch_point(root)
    local remote = git(root, "symbolic-ref", "--short", "refs/remotes/origin/HEAD") or ""
    for _, branch in ipairs({ remote:gsub("^origin/", "", 1), remote, "master", "main" }) do
        local commit = branch ~= "" and git(root, "merge-base", "HEAD", branch)
        if commit then
            return commit, branch
        end
    end
end

local function repo(buf)
    return (vim.b[buf].gitsigns_status_dict or {}).root
end

-- gitsigns' own global base would also reach buffers of other repos, which don't have the commit
local function compare(buf, commit)
    vim.api.nvim_buf_call(buf, function()
        require("gitsigns").change_base(commit)
    end)
end

-- marks changes since the default branch instead of since the index in all of this repo's buffers, or goes back
function M.toggle_base()
    local root = repo(0)
    if not root then
        return notify("Not a file git tracks", vim.log.levels.WARN)
    end
    local branch
    if bases[root] then
        bases[root] = nil
    else
        bases[root], branch = branch_point(root)
        if not branch then
            return notify("No default branch to compare with", vim.log.levels.WARN)
        end
    end
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if repo(buf) == root then
            compare(buf, bases[root])
        end
    end
    notify("Showing changes since " .. (branch or "the index"))
end

-- buffers opened while comparing
function M.on_attach(buf)
    local commit = bases[repo(buf)]
    if commit then
        -- gitsigns only takes a base once it has finished attaching
        vim.schedule(function()
            compare(buf, commit)
        end)
    end
end

-- a picker's confirm: the commit's own changes, on the file whose log it is
function M.show_commit(picker, item)
    picker:close()
    if not item then
        return
    end
    local args = { "-C" .. vim.fn.fnameescape(item.cwd), item.commit .. "^!" }
    if item.file then
        table.insert(args, "--selected-file=" .. vim.fn.fnameescape(item.file))
    end
    vim.cmd.DiffviewOpen({ args = args })
end

return M
