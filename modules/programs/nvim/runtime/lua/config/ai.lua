local M = {}

local model = "sonnet"
-- lines of the buffer sent either side of a selection; claude reads the rest of the project itself
local context_lines = 500
-- the most lines a fix may rewrite, and the least it gets either side of the problem
local fix_lines, fix_margin = 40, 5

local ranges = vim.api.nvim_create_namespace("config.ai.ranges")
local diffs = vim.api.nvim_create_namespace("config.ai.diffs")

local jobs = {}
local reviews = {}
local answer

local function notify(msg, level)
    vim.notify(msg, level or vim.log.levels.INFO, { title = "Claude" })
end

local function project_root(buf)
    return vim.fs.root(buf, ".git") or vim.fn.getcwd()
end

local function git(root, ...)
    return vim.system({ "git", ... }, { cwd = root, text = true }):wait()
end

local function decode(out)
    local ok, res = pcall(vim.json.decode, out.stdout or "", { luanil = { object = true } })
    -- a list of every message when claude is set to verbose
    if ok and vim.islist(res) then
        res = res[#res]
    end
    if out.code == 0 and ok and type(res) == "table" and not res.is_error then
        return res
    end
    local reason = ok and type(res) == "table" and res.result or vim.trim(out.stderr or "")
    return nil, reason ~= "" and reason or ("No usable reply from claude (exit code %d)"):format(out.code)
end

-- claude can only read: every change comes back as text and is applied here
local function request(root, prompt, schema, on_done)
    local cmd = {
        "claude",
        "--print",
        "--model=" .. model,
        "--tools=Read,Grep,Glob",
        "--output-format=json",
        "--no-session-persistence",
        "--strict-mcp-config",
        -- the project's CLAUDE.md, without the user's plugins or any hooks
        "--setting-sources=project",
        '--settings={"disableAllHooks":true}',
    }
    if schema then
        table.insert(cmd, "--json-schema=" .. vim.json.encode(schema))
    end

    local job = {}
    local ok, proc = pcall(
        vim.system,
        cmd,
        { cwd = root, stdin = prompt, text = true, timeout = 5 * 60 * 1000 },
        vim.schedule_wrap(function(out)
            jobs[job] = nil
            if job.cancelled then
                return on_done(nil)
            end
            local res, err = decode(out)
            if not res then
                notify(err, vim.log.levels.ERROR)
            end
            on_done(res)
        end)
    )
    if not ok then
        notify(proc, vim.log.levels.ERROR)
        return on_done(nil)
    end
    job.proc = proc
    jobs[job] = true
end

local function mark_range(buf, first, last, opts)
    local text = vim.api.nvim_buf_get_lines(buf, last, last + 1, true)[1]
    return vim.api.nvim_buf_set_extmark(
        buf,
        ranges,
        first,
        0,
        vim.tbl_extend("force", {
            end_row = last,
            end_col = #text,
            right_gravity = false,
            end_right_gravity = true,
        }, opts or {})
    )
end

local function marked_range(buf, mark)
    local pos = vim.api.nvim_buf_get_extmark_by_id(buf, ranges, mark, { details = true })
    if pos[1] and not pos[3].invalid then
        return pos[1], pos[3].end_row
    end
end

local function show_diff(buf, first, old, new)
    local marks = {}
    local function add(row, opts)
        -- undoing the edit by hand takes the marks with it
        opts.invalidate = true
        opts.end_row = row
        opts.end_col = #vim.api.nvim_buf_get_lines(buf, row, row + 1, true)[1]
        table.insert(marks, vim.api.nvim_buf_set_extmark(buf, diffs, row, 0, opts))
    end

    local hunks = vim.text.diff(table.concat(old, "\n") .. "\n", table.concat(new, "\n") .. "\n", {
        result_type = "indices",
    })
    for _, hunk in ipairs(hunks) do
        local old_start, old_count, new_start, new_count = unpack(hunk)
        for row = first + new_start - 1, first + new_start + new_count - 2 do
            add(row, { line_hl_group = "DiffAdd" })
        end
        if old_count > 0 then
            local removed = {}
            for i = old_start, old_start + old_count - 1 do
                table.insert(removed, { { old[i] == "" and " " or old[i], "DiffDelete" } })
            end
            -- a hunk that only removes lines names the line before it, 0 at the top
            local above = new_count > 0 or new_start == 0
            local row = first + math.max(new_start, 1) - 1
            add(row, { virt_lines = removed, virt_lines_above = above })
            -- lines above the first one stay out of view until the window is scrolled to them
            if row == 0 and above then
                for _, win in ipairs(vim.fn.win_findbuf(buf)) do
                    vim.api.nvim_win_call(win, function()
                        if vim.fn.line("w0") == 1 then
                            vim.fn.winrestview({ topline = 1, topfill = #removed })
                        end
                    end)
                end
            end
        end
    end
    return marks
end

local function apply(buf, mark, code)
    local first, last = marked_range(buf, mark)
    vim.api.nvim_buf_del_extmark(buf, ranges, mark)
    if not first then
        return notify("The selection is gone, so the edit was dropped", vim.log.levels.WARN)
    end

    local old = vim.api.nvim_buf_get_lines(buf, first, last + 1, true)
    local new = vim.split((code:gsub("\n$", "")), "\n")
    if vim.deep_equal(old, new) then
        return notify("Nothing to change")
    end

    vim.api.nvim_buf_set_lines(buf, first, last + 1, true, new)
    reviews[buf] = reviews[buf] or {}
    table.insert(reviews[buf], {
        mark = mark_range(buf, first, first + #new - 1, { invalidate = true }),
        diff = show_diff(buf, first, old, new),
        old = old,
    })
end

local function edit(buf, first, last, instruction)
    local function lines(from, to)
        return table.concat(vim.api.nvim_buf_get_lines(buf, math.max(from, 0), to, false), "\n")
    end

    local problems = {}
    for _, d in ipairs(vim.diagnostic.get(buf)) do
        if d.lnum <= last and (d.end_lnum or d.lnum) >= first then
            table.insert(problems, ("line %d: %s"):format(d.lnum - first + 1, d.message))
        end
    end

    if instruction == "" then
        instruction = "Do what the comments in the selection ask, finish what is unfinished and fix its diagnostics."
    end

    local prompt = table.concat({
        "Rewrite the selected lines of a file the user is editing by hand. The text below is their live buffer, so",
        "trust it over the copy on disk. Read other files only when the edit depends on them.",
        "",
        "Return the text that replaces the whole selection, exactly as it should appear in the file: same base",
        "indentation, same style, no code fences. Change only what the instruction needs, and add no comments that",
        "explain the edit. Remove a comment once you have done what it asks. Everything outside the selection stays.",
        "",
        ("<file>%s (%s)</file>"):format(vim.api.nvim_buf_get_name(buf), vim.bo[buf].filetype),
        "<before>\n" .. lines(first - context_lines, first) .. "\n</before>",
        "<selection>\n" .. lines(first, last + 1) .. "\n</selection>",
        "<after>\n" .. lines(last + 1, last + 1 + context_lines) .. "\n</after>",
        "<diagnostics>\n" .. table.concat(problems, "\n") .. "\n</diagnostics>",
        "<instruction>\n" .. instruction .. "\n</instruction>",
    }, "\n")

    local mark = mark_range(buf, first, last, {
        invalidate = true,
        virt_text = { { " claude is editing " .. last - first + 1 .. " lines", "DiagnosticVirtualTextInfo" } },
    })
    local schema = {
        type = "object",
        properties = { code = { type = "string" } },
        required = { "code" },
    }
    request(project_root(buf), prompt, schema, function(res)
        if not vim.api.nvim_buf_is_loaded(buf) then
            return
        end
        if res and res.structured_output then
            apply(buf, mark, res.structured_output.code)
        else
            vim.api.nvim_buf_del_extmark(buf, ranges, mark)
        end
    end)
end

function M.operator()
    local buf = vim.api.nvim_get_current_buf()
    if not vim.bo[buf].modifiable then
        return notify("This buffer can't be changed", vim.log.levels.WARN)
    end
    local first = vim.api.nvim_buf_get_mark(buf, "[")[1] - 1
    local last = vim.api.nvim_buf_get_mark(buf, "]")[1] - 1
    -- held by a mark, as the buffer can change while the prompt is open
    local mark = mark_range(buf, first, last, { invalidate = true })
    vim.ui.input({ prompt = "Edit (empty: follow its comments): " }, function(instruction)
        first, last = marked_range(buf, mark)
        vim.api.nvim_buf_del_extmark(buf, ranges, mark)
        if instruction and first then
            edit(buf, first, last, instruction)
        end
    end)
end

function M.edit()
    vim.o.operatorfunc = "v:lua.require'config.ai'.operator"
    return "g@"
end

-- the largest syntax node around the lines that is still short enough to rewrite, and never less than the margin
local function enclosing(buf, first, last)
    local from, to = first - fix_margin, last + fix_margin
    local parser = vim.treesitter.get_parser(buf, nil, { error = false })
    if parser then
        parser:parse()
        local text = vim.api.nvim_buf_get_lines(buf, first, last + 1, true)
        local node = parser:named_node_for_range({ first, #text[1]:match("^%s*"), last, #text[#text] })
        while node do
            local start_row, _, end_row, end_col = node:range()
            end_row = end_col == 0 and end_row - 1 or end_row
            if end_row - start_row >= fix_lines then
                break
            end
            from, to = math.min(from, start_row), math.max(to, end_row)
            node = node:parent()
        end
    end
    return math.max(from, 0), math.min(to, vim.api.nvim_buf_line_count(buf) - 1)
end

function M.fix()
    local buf = vim.api.nvim_get_current_buf()
    if not vim.bo[buf].modifiable then
        return notify("This buffer can't be changed", vim.log.levels.WARN)
    end
    local row = vim.api.nvim_win_get_cursor(0)[1] - 1
    local found = vim.diagnostic.get(buf, { lnum = row })
    if #found == 0 then
        return notify("No diagnostic on this line")
    end

    local first, last = enclosing(buf, row, row)
    local problems = vim.tbl_map(function(d)
        -- rustc's own report, which shows the types and suggestions its one-line message leaves out
        local report = vim.tbl_get(d, "user_data", "lsp", "data", "rendered") or d.message
        return ("line %d of the selection: %s"):format(row - first + 1, report)
    end, found)
    edit(
        buf,
        first,
        last,
        "Fix the cause of this and leave everything else as it is, other diagnostics included:\n"
            .. table.concat(problems, "\n")
    )
end

-- the edit under the cursor, or the buffer's only one
local function take_review()
    local buf = vim.api.nvim_get_current_buf()
    local row = vim.api.nvim_win_get_cursor(0)[1] - 1
    local live = vim.tbl_filter(function(review)
        return marked_range(buf, review.mark) ~= nil
    end, reviews[buf] or {})
    reviews[buf] = live

    for i, review in ipairs(live) do
        local first, last = marked_range(buf, review.mark)
        if #live == 1 or (row >= first and row <= last) then
            table.remove(live, i)
            for _, id in ipairs(review.diff) do
                vim.api.nvim_buf_del_extmark(buf, diffs, id)
            end
            vim.api.nvim_buf_del_extmark(buf, ranges, review.mark)
            return buf, first, last, review.old
        end
    end
    notify(#live == 0 and "No edit to review" or "Put the cursor on one of the edits")
end

function M.accept()
    take_review()
end

function M.reject()
    local buf, first, last, old = take_review()
    if buf then
        vim.api.nvim_buf_set_lines(buf, first, last + 1, true, old)
    end
end

-- into the quickfix list without opening it, so it never lands in the middle of typing
local function locate(root, title, prompt)
    local schema = {
        type = "object",
        properties = {
            locations = {
                type = "array",
                items = {
                    type = "object",
                    properties = {
                        file = { type = "string", description = "path from the project root" },
                        line = { type = "integer", description = "1-based, checked by reading the file" },
                        note = { type = "string", description = "one line on why this place matters" },
                    },
                    required = { "file", "line", "note" },
                },
            },
        },
        required = { "locations" },
    }
    notify(title .. "...")
    request(root, prompt, schema, function(res)
        if not (res and res.structured_output) then
            return
        end
        local items = {}
        for _, loc in ipairs(res.structured_output.locations) do
            local path = vim.startswith(loc.file, "/") and loc.file or vim.fs.joinpath(root, loc.file)
            if vim.uv.fs_stat(path) then
                -- typed, so expanding the list shows the code with the note beside it
                table.insert(items, { filename = path, lnum = loc.line, text = loc.note, type = "I" })
            end
        end
        if #items == 0 then
            return notify(title .. ": found nothing")
        end
        vim.fn.setqflist({}, " ", { title = title, items = items })
        notify(("%s: %d in the quickfix list"):format(title, #items))
    end)
end

function M.search()
    local root = project_root(0)
    vim.ui.input({ prompt = "Find code that: " }, function(query)
        if query and query ~= "" then
            locate(root, query, "Find the places in this project that match, most relevant first: " .. query)
        end
    end)
end

function M.review()
    local root = project_root(0)
    local diff = git(root, "diff", "--no-ext-diff", "--no-color", "HEAD")
    if diff.code ~= 0 then
        return notify(vim.trim(diff.stderr), vim.log.levels.ERROR)
    end
    local untracked = git(root, "ls-files", "--others", "--exclude-standard").stdout
    if diff.stdout == "" and untracked == "" then
        return notify("No changes to review")
    end
    locate(
        root,
        "Review of uncommitted changes",
        table.concat({
            "Review the user's uncommitted changes. Report only real problems you have checked against the code: bugs,",
            "missed cases, broken callers. Leave out style and praise, and return no locations if it is fine. Say what",
            "goes wrong and when, not how to rewrite it.",
            "",
            "<diff>\n" .. diff.stdout .. "</diff>",
            "<untracked_files>\n" .. untracked .. "</untracked_files>",
        }, "\n")
    )
end

-- the message being written, without git's comments below it
local function commit_draft(buf)
    local comment = vim.bo[buf].commentstring:match("^%S+") or "#"
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, true)
    for i, line in ipairs(lines) do
        if vim.startswith(line, comment) then
            return vim.list_slice(lines, 1, i - 1)
        end
    end
    return lines
end

-- an nvim started by git is already at the top of the work tree, but mini.git's split can be in any nvim
local function commit_root(buf)
    local git_dir = vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
    -- a linked work tree's message is in the main repo, beside a file with the path of its own .git
    local link = io.open(vim.fs.joinpath(git_dir, "gitdir"))
    if link then
        local path = link:read("l")
        link:close()
        return vim.fs.dirname(path)
    end
    return vim.fs.basename(git_dir) == ".git" and vim.fs.dirname(git_dir) or vim.fn.getcwd()
end

function M.commit()
    local buf = vim.api.nvim_get_current_buf()
    local root = commit_root(buf)
    local stat = git(root, "diff", "--cached", "--no-ext-diff", "--no-color", "--stat")
    if stat.code ~= 0 then
        return notify(vim.trim(stat.stderr), vim.log.levels.ERROR)
    end
    if stat.stdout == "" then
        return notify("Nothing is staged")
    end
    local lock_files = { ":(exclude,glob)**/*.lock", ":(exclude,glob)**/*-lock.*" }
    local diff = git(root, "diff", "--cached", "--no-ext-diff", "--no-color", "--", ".", unpack(lock_files))
    local recent = git(root, "log", "-20", "--format=%s").stdout
    local draft = commit_draft(buf)

    notify("Writing the message...")
    local prompt = table.concat({
        "Write the commit message for the staged changes below. Follow the project's own rules for commit messages",
        "where its CLAUDE.md has them, and the style of its recent subjects where it doesn't. If the user has started",
        "a draft, finish what they mean. Return the message alone, without trailers or code fences.",
        "",
        "<recent_subjects>\n" .. recent .. "</recent_subjects>",
        "<draft>\n" .. vim.trim(table.concat(draft, "\n")) .. "\n</draft>",
        "<files>\n" .. stat.stdout .. "</files>",
        "<diff>\n" .. diff.stdout .. "</diff>",
    }, "\n")
    local schema = {
        type = "object",
        properties = { message = { type = "string" } },
        required = { "message" },
    }
    request(root, prompt, schema, function(res)
        if not (res and res.structured_output and vim.api.nvim_buf_is_loaded(buf)) then
            return
        end
        local message = vim.split(vim.trim(res.structured_output.message), "\n")
        table.insert(message, "")
        -- above whatever was typed in the meantime, rather than over it
        local replaced = vim.deep_equal(commit_draft(buf), draft) and #draft or 0
        vim.api.nvim_buf_set_lines(buf, 0, replaced, true, message)
    end)
end

function M.answer()
    if not answer then
        return notify("No answer yet")
    end
    vim.lsp.util.open_floating_preview(answer, "markdown", {
        focus_id = "config.ai",
        max_width = 100,
        max_height = math.floor(vim.o.lines * 0.6),
        wrap = true,
    })
end

function M.ask()
    local buf = vim.api.nvim_get_current_buf()
    local root = project_root(buf)
    local visual = vim.fn.mode():match("^[vV\22]")
    local first, last = vim.fn.line(visual and "v" or "."), vim.fn.line(".")
    if first > last then
        first, last = last, first
    end
    if visual then
        vim.cmd.normal({ "\27", bang = true })
    end
    local code = table.concat(vim.api.nvim_buf_get_lines(buf, first - 1, last, true), "\n")

    vim.ui.input({ prompt = "Ask (empty: explain this): " }, function(question)
        if not question then
            return
        end
        notify("Thinking...")
        local prompt = table.concat({
            "Answer a question about the code at the user's cursor. They are writing it by hand, so explain rather",
            "than rewrite, in a few short sentences of markdown with a snippet only where it helps.",
            "",
            ("<cursor>%s:%d-%d</cursor>"):format(vim.api.nvim_buf_get_name(buf), first, last),
            "<code>\n" .. code .. "\n</code>",
            "<question>\n" .. (question ~= "" and question or "What does this do, and why?") .. "\n</question>",
        }, "\n")
        request(root, prompt, nil, function(res)
            if not res then
                return
            end
            answer = vim.split(res.result, "\n")
            if vim.fn.mode() == "n" and vim.api.nvim_get_current_buf() == buf then
                M.answer()
            else
                notify("The answer is ready")
            end
        end)
    end)
end

function M.cancel()
    local count = vim.tbl_count(jobs)
    for job in pairs(jobs) do
        job.cancelled = true
        job.proc:kill("sigterm")
    end
    notify(count == 0 and "Nothing is running" or ("Cancelled %d"):format(count))
end

return M
