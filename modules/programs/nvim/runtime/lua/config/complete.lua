-- an in-process language server, so nvim's own inline completion does the ghost text, debounce and accepting
local M = {}

local model = "haiku"
local lines_before, lines_after = 150, 50
-- bytes sent before the session starts over, as each request carries the ones before it
local session_limit = 100 * 1000
local idle_ms = 10 * 60 * 1000

local system_prompt = [[
You are the code completion engine of a text editor. Each message is the current state of a file, with <CURSOR/>
where the user is typing. Reply with only the text to insert at the cursor. It is inserted verbatim: no code fences,
no explanation, nothing that is already before or after the cursor.

Finish the statement or block the user is in the middle of, in the style of the file, and stop there: usually one
line, never more than ten. Indent every line after the first in full. In prose or a comment, finish the sentence.
If nothing useful fits, reply with <NONE/>.]]

local private = { "/%.env", "/%.ssh/", "/%.gnupg/", "/secrets?/", "/passwords/", "%.pem$", "%.key$", "%.age$" }
local skipped_filetypes = { gitcommit = true, gitrebase = true }

local session
local active, waiting, last
local idle = assert(vim.uv.new_timer())

local function notify(msg, level)
    vim.notify(msg, level or vim.log.levels.INFO, { title = "Claude completion" })
end

local function stop_session()
    idle:stop()
    if session then
        session.stopped = true
        session.proc:kill("sigterm")
        session = nil
    end
end

local function drop_requests()
    for _, req in pairs({ active, waiting }) do
        req.callback(nil, nil)
    end
    active, waiting = nil, nil
end

local function fail(reason)
    stop_session()
    drop_requests()
    vim.lsp.inline_completion.enable(false)
    notify("Turned off: " .. reason, vim.log.levels.ERROR)
end

-- the text either side of the cursor; from is the first line of an earlier request, to compare with it
local function text_around(buf, row, col, from)
    from = from or math.max(row - lines_before, 0)
    local before = vim.api.nvim_buf_get_lines(buf, from, row + 1, false)
    local line = before[#before]
    if not line or col > #line then
        return
    end
    before[#before] = line:sub(1, col)
    local after = vim.api.nvim_buf_get_lines(buf, row + 1, row + 1 + lines_after, false)
    table.insert(after, 1, line:sub(col + 1))
    return table.concat(before, "\n"), table.concat(after, "\n"), from
end

-- what is left of the last completion, while the user types along with it
local function remaining(buf, row, col)
    if not last or last.buf ~= buf then
        return
    end
    local before, after = text_around(buf, row, col, last.from)
    if not before or after ~= last.after or not vim.startswith(before, last.before) then
        return
    end
    local typed = before:sub(#last.before + 1)
    if vim.startswith(last.text, typed) and #typed < #last.text then
        return last.text:sub(#typed + 1)
    end
end

local function clean(text, req)
    text = text:gsub("^%s*```[^\n]*\n", ""):gsub("\n```%s*$", ""):gsub("%s+$", "")
    if text:find("<NONE/>", 1, true) then
        return ""
    end
    -- models like to repeat the line around the cursor
    local prefix = req.before:match("[^\n]*$")
    local typed = vim.trim(prefix)
    if #typed > 2 and vim.startswith(vim.trim(text), typed) then
        text = vim.trim(text):sub(#typed + 1)
        if prefix:match("%s$") then
            text = text:gsub("^%s+", "")
        end
    end
    local suffix = vim.trim(req.after:match("^[^\n]*"))
    if suffix ~= "" and vim.endswith(text, suffix) then
        text = text:sub(1, -#suffix - 1)
    end
    return text
end

local function respond(req)
    local buf = vim.api.nvim_get_current_buf()
    if buf ~= req.buf then
        return req.callback(nil, nil)
    end
    local cursor = vim.api.nvim_win_get_cursor(0)
    local row, col = cursor[1] - 1, cursor[2]
    local text = remaining(buf, row, col)
    if not text then
        -- an empty list clears the ghost text, which no longer fits
        return req.callback(nil, { items = {} })
    end
    local position = { line = row, character = col }
    req.callback(nil, { items = { { insertText = text, range = { start = position, ["end"] = position } } } })
end

local send

local function finish(text)
    local req = active
    active = nil
    if not req then
        return
    end
    last = { buf = req.buf, from = req.from, before = req.before, after = req.after, text = clean(text, req) }
    respond(req)

    if session.sent > session_limit then
        stop_session()
    end
    local next_req = waiting
    waiting = nil
    if next_req then
        send(next_req)
    end
end

local function start_session()
    local this = { sent = 0 }
    local partial = ""
    local cmd = {
        "claude",
        "--print",
        "--model=" .. model,
        "--effort=low",
        "--tools=",
        "--input-format=stream-json",
        "--output-format=stream-json",
        "--verbose",
        "--no-session-persistence",
        "--strict-mcp-config",
        "--setting-sources=",
        '--settings={"disableAllHooks":true}',
        "--system-prompt=" .. system_prompt,
    }
    local ok, proc = pcall(
        vim.system,
        cmd,
        {
            cwd = vim.fn.stdpath("cache"),
            env = { MAX_THINKING_TOKENS = "0" },
            stdin = true,
            text = true,
            stdout = vim.schedule_wrap(function(_, data)
                if not data or this.stopped then
                    return
                end
                local lines = vim.split(partial .. data, "\n")
                partial = table.remove(lines)
                for _, line in ipairs(lines) do
                    local decoded, msg = pcall(vim.json.decode, line, { luanil = { object = true } })
                    if decoded and msg.type == "result" then
                        if msg.is_error then
                            return fail(msg.result or "claude returned an error")
                        end
                        finish(msg.result or "")
                    end
                end
            end),
        },
        vim.schedule_wrap(function(out)
            if not this.stopped then
                local reason = vim.trim(out.stderr or "")
                fail(reason ~= "" and reason or ("claude exited with code " .. out.code))
            end
        end)
    )
    if not ok then
        fail(proc)
        return
    end
    this.proc = proc
    session = this
    return this
end

function send(req)
    if remaining(req.buf, req.row, req.col) then
        return respond(req)
    end
    active = req
    local current = session or start_session()
    if not current then
        return
    end
    idle:start(idle_ms, 0, vim.schedule_wrap(stop_session))

    local prompt = ("<file path=%q type=%q>\n%s<CURSOR/>%s\n</file>"):format(
        vim.api.nvim_buf_get_name(req.buf),
        vim.bo[req.buf].filetype,
        req.before,
        req.after
    )
    current.sent = current.sent + #prompt
    current.proc:write(vim.json.encode({ type = "user", message = { role = "user", content = prompt } }) .. "\n")
end

local function complete(params, callback)
    local buf = vim.uri_to_bufnr(params.textDocument.uri)
    local row, col = params.position.line, params.position.character
    local before, after, from = text_around(buf, row, col)
    -- in the middle of a word there is nothing to finish
    if not before or after:match("^[%w_]") or #before + #after > session_limit / 2 then
        return callback(nil, { items = {} })
    end

    local req = { buf = buf, row = row, col = col, before = before, after = after, from = from, callback = callback }
    if not active then
        return send(req)
    end
    -- one at a time: only the newest waits
    if waiting then
        waiting.callback(nil, nil)
    end
    waiting = req
end

local function server()
    local closing = false
    local id = 0
    return {
        request = function(method, params, callback)
            id = id + 1
            vim.schedule(function()
                if method == "initialize" then
                    callback(nil, { capabilities = { inlineCompletionProvider = true, positionEncoding = "utf-8" } })
                elseif method == "textDocument/inlineCompletion" then
                    complete(params, callback)
                else
                    callback(nil, nil)
                end
            end)
            return true, id
        end,
        notify = function(method)
            if method == "exit" then
                closing = true
                stop_session()
            end
            return true
        end,
        is_closing = function()
            return closing
        end,
        terminate = function()
            closing = true
            stop_session()
        end,
    }
end

function M.attach(buf)
    local path = vim.api.nvim_buf_get_name(buf)
    if vim.bo[buf].buftype ~= "" or path == "" or skipped_filetypes[vim.bo[buf].filetype] then
        return
    end
    for _, pattern in ipairs(private) do
        if path:match(pattern) then
            return
        end
    end
    vim.lsp.start({ name = "claude", cmd = server }, { bufnr = buf })
end

-- false when there is nothing to accept, or the ghost text no longer matches what was typed
function M.accept()
    local cursor = vim.api.nvim_win_get_cursor(0)
    if not remaining(vim.api.nvim_get_current_buf(), cursor[1] - 1, cursor[2]) then
        return false
    end
    return vim.lsp.inline_completion.get()
end

function M.toggle()
    local enable = not vim.lsp.inline_completion.is_enabled()
    vim.lsp.inline_completion.enable(enable)
    if not enable then
        stop_session()
        drop_requests()
    end
    notify(enable and "On" or "Off")
end

vim.lsp.inline_completion.enable()

-- nvim keeps showing a completion that no longer matches until the next one arrives
vim.api.nvim_create_autocmd({ "CursorMovedI", "TextChangedP" }, {
    group = vim.api.nvim_create_augroup("ClaudeCompletion", { clear = true }),
    desc = "Hide a completion the user typed away from",
    callback = vim.schedule_wrap(function()
        local buf = vim.api.nvim_get_current_buf()
        local cursor = vim.api.nvim_win_get_cursor(0)
        if last and last.buf == buf and not remaining(buf, cursor[1] - 1, cursor[2]) then
            local ghost = vim.api.nvim_create_namespace("nvim.lsp.inline_completion")
            vim.api.nvim_buf_clear_namespace(buf, ghost, 0, -1)
        end
    end),
})

return M
