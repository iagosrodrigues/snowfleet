-- Explain a visual selection with Claude, streamed into a floating window.
local M = {}

-- Read the current visual selection without touching any registers.
local function get_visual_selection()
    local mode = vim.fn.mode()
    if mode ~= "v" and mode ~= "V" and mode ~= "\22" then
        return ""
    end
    local lines = vim.fn.getregion(vim.fn.getpos "v", vim.fn.getpos ".", { type = mode })
    vim.api.nvim_feedkeys(vim.keycode "<Esc>", "nx", false)
    return table.concat(lines, "\n")
end

local function build_prompt(code, ft)
    return table.concat({
        "Explain the following " .. ft .. " code snippet clearly and concisely.",
        "Describe what it does, how it works, and call out anything notable",
        "(bugs, edge cases, performance). Respond in GitHub-flavored Markdown.",
        "Do not use any tools; just answer directly.",
        "",
        "```" .. ft,
        code,
        "```",
    }, "\n")
end

local function open_float()
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].filetype = "markdown"

    local width = math.floor(vim.o.columns * 0.7)
    local height = math.floor(vim.o.lines * 0.7)
    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = math.floor((vim.o.lines - height) / 2),
        col = math.floor((vim.o.columns - width) / 2),
        style = "minimal",
        border = "rounded",
        title = " Claude: Explain ",
        title_pos = "center",
    })
    vim.wo[win].wrap = true
    vim.wo[win].linebreak = true
    vim.wo[win].conceallevel = 2

    for _, key in ipairs { "q", "<Esc>" } do
        vim.keymap.set("n", key, function()
            if vim.api.nvim_win_is_valid(win) then
                vim.api.nvim_win_close(win, true)
            end
        end, { buf = buf, nowait = true, silent = true })
    end

    return buf, win
end

local function render(buf, win, text)
    if not vim.api.nvim_buf_is_valid(buf) then
        return
    end
    local lines = vim.split(text, "\n", { plain = true })
    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false
    -- Keep the newest text in view as it streams in.
    if win and vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_set_cursor(win, { #lines, 0 })
    end
end

function M.explain()
    local code = get_visual_selection()
    if not code or code == "" then
        vim.notify("Explain: nothing selected", vim.log.levels.WARN)
        return
    end

    local ft = vim.bo.filetype
    if ft == "" then
        ft = "text"
    end

    local buf, win = open_float()
    render(buf, win, "_Asking Claude..._")

    local acc = ""
    local started = false
    local pending = ""

    local function handle_line(line)
        if line == "" then
            return
        end
        local ok, obj = pcall(vim.json.decode, line)
        if not ok or type(obj) ~= "table" then
            return
        end
        if
            obj.type == "stream_event"
            and obj.event
            and obj.event.type == "content_block_delta"
            and obj.event.delta
            and obj.event.delta.type == "text_delta"
        then
            if not started then
                acc = ""
                started = true
            end
            acc = acc .. (obj.event.delta.text or "")
            render(buf, win, acc)
        elseif obj.type == "result" and not started then
            -- Fallback if no partial deltas were emitted.
            acc = obj.result or "(no output)"
            render(buf, win, acc)
        end
    end

    local function on_stdout(_, data)
        if not data then
            return
        end
        pending = pending .. data
        while true do
            local nl = pending:find "\n"
            if not nl then
                break
            end
            handle_line(pending:sub(1, nl - 1))
            pending = pending:sub(nl + 1)
        end
    end

    local cmd = {
        "claude",
        "-p",
        build_prompt(code, ft),
        "--output-format",
        "stream-json",
        "--verbose",
        "--include-partial-messages",
    }

    vim.system(cmd, { text = true, stdout = vim.schedule_wrap(on_stdout) }, function(out)
        vim.schedule(function()
            if not started then
                local msg = "# Error\n\nclaude exited with code " .. tostring(out.code)
                if out.stderr and out.stderr ~= "" then
                    msg = msg .. "\n\n```\n" .. out.stderr .. "\n```"
                end
                render(buf, win, msg)
            end
        end)
    end)
end

return M
