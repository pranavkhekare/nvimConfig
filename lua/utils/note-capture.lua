-- capture daily notes
local M = {}
local config = {
    vaultPath = vim.fn.expand("~/ObsidianTmp"),
    workLogFile = "worklog.md",
}

local function getLogPath()
    return config.vaultPath .. "/" .. config.workLogFile
end

local function getDate()
    return os.date("%Y-%m-%d (%A)")
end

local function initWorkLog()
    local logPath = getLogPath()

    if vim.fn.filereadable(logPath) == 0 then
        local initContent = {
            "# Work Log",
            "",
            "## Tasks",
            "",
            "---",
            "",
            "## Completed Tasks",
            "",
            "---",
            "",
            "## Notes",
            "",
        }
        vim.fn.writefile(initContent, logPath)
    end
end

-- Read file contents
local function readFile()
    local log_path = getLogPath()
    return vim.fn.readfile(log_path)
end

-- Write file contents
local function writeFile(lines)
    local log_path = getLogPath()
    vim.fn.writefile(lines, log_path)
end

-- Find section boundaries
local function findSection(lines)
    local sections = {
        todo_start = nil,
        todo_end = nil,
        completed_start = nil,
        completed_end = nil,
        notes_start = nil,
        notes_end = nil,
    }

    for i, line in ipairs(lines) do
        if line:match("^## Tasks") then
            sections.todo_start = i
        elseif line:match("^## Completed Tasks") then
            sections.completed_start = i
            if sections.todo_start then
                sections.todo_end = i - 1
            end
        elseif line:match("^## Notes") then
            sections.notes_start = i
            if sections.completed_start then
                sections.completed_end = i - 1
            end
            sections.notes_end = #lines
        end
    end

    return sections
end


local function createCaptureWindow(title, on_save)
    local buf = vim.api.nvim_create_buf(false, true)
    local width = 80
    local height = 15
    local saved = false

    local window = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        col = (vim.o.columns - width) / 2,
        row = (vim.o.lines - height) / 2,
        style = "minimal",
        border = "rounded",
        title = " " .. title .. " ",
        title_pos = "center",
    })

    vim.bo[buf].filetype = "markdown"

    -- start in insert mode
    vim.cmd("startinsert")

    local function saveAndClose()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

        -- remove empty lines from start and end
        while #lines > 0 and lines[1] == "" do
            table.remove(lines, 1)
        end

        while #lines > 0 and lines[#lines] == "" do
            table.remove(lines, #lines)
        end

        if #lines > 0 then
            on_save(lines)
            saved = true
        end

        vim.api.nvim_win_close(window, true)
    end

    vim.keymap.set({ "n", "i" }, "<C-s>", saveAndClose, { buffer = buf })
    vim.api.nvim_buf_create_user_command(buf, "W", saveAndClose, {})
    vim.api.nvim_buf_create_user_command(buf, "Wq", saveAndClose, {})

    local function closeAndConfirm()
        if saved then
            vim.api.nvim_win_close(window, true)
            return
        end

        -- check if buffer has content
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        local hasContent = false
        for _, line in ipairs(lines) do
            if line ~= "" then
                hasContent = true
                break
            end
        end

        if not hasContent then
            vim.api.nvim_win_close(window, true)
            return
        end

        -- Simple y/n prompt
        vim.ui.input({ prompt = "Save changes? (y/n): " }, function(input)
            if not input then
                return -- Cancel on Esc or no input
            end

            input = input:lower()

            if input == "y" or input == "yes" then
                -- Save
                local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
                while #lines > 0 and lines[1] == "" do
                    table.remove(lines, 1)
                end
                while #lines > 0 and lines[#lines] == "" do
                    table.remove(lines, #lines)
                end

                if #lines > 0 then
                    on_save(lines)
                end
                vim.api.nvim_win_close(window, true)
            elseif input == "n" or input == "no" then
                -- Discard and close
                vim.api.nvim_win_close(window, true)
            end
            -- Any other input, stay open
        end)
    end

    vim.keymap.set("n", "q", closeAndConfirm, { buffer = buf })
    vim.keymap.set("n", "<Esc>", closeAndConfirm, { buffer = buf })

    return buf, window
end

-- function to open work log file in the buffer
function M.workLogOpen()
    initWorkLog()
    vim.cmd("enew")
    vim.cmd("edit" .. getLogPath())
end

-- function to capture note within worklog
function M.workLogCaptureNote()
    initWorkLog()

    createCaptureWindow("Worklog: Capture Note - " .. getDate(), function(lines)
        local logLines = readFile()
        local sections = findSection(logLines)
        local date = getDate()

        local insertPos = sections.notes_start + 2
        local dateExists = false

        for i = sections.notes_start + 1, sections.notes_end do
            local line = logLines[i]
            local trimmedLine = line:gsub("^%s*(.-)%s*$", "%1")
            local expected = "### " .. date

            if trimmedLine == expected then
                dateExists = true
                insertPos = i + 1
                -- Skip to end of this date's notes
                while insertPos <= #logLines and not logLines[insertPos]:match("^###") and not logLines[insertPos]:match("^## ") do
                    insertPos = insertPos + 1
                end
                break
            end
        end

        -- Add date header if it doesn't exist
        if not dateExists then
            table.insert(logLines, insertPos, "### " .. date)
            table.insert(logLines, insertPos + 1, "")
            insertPos = insertPos + 2
        end

        -- Insert notes with bullet points
        for i, line in ipairs(lines) do
            -- Add bullet point if line doesn't already have one
            if line ~= "" and not line:match("^%s*[-*]%s") then
                line = "- " .. line
            end
            table.insert(logLines, insertPos + i - 1, line)
        end

        writeFile(logLines)
        vim.notify("Note added!", vim.log.levels.INFO)
    end)
end

function M.workLogCaptureTodo()
    initWorkLog()

    createCaptureWindow("Add TODO", function(lines)
        local logLines = readFile()
        local sections = findSection(logLines)

        local insertPos = sections.todo_start + 2
        while insertPos <= #logLines and logLines[insertPos] == "" do
            insertPos = insertPos + 1
        end

        for i, line in ipairs(lines) do
            if line ~= "" then
                if not line:match("^%- %[[ x]%]") then
                    line = "- [ ] " .. line
                end
                table.insert(logLines, insertPos + i - 1, line)
            end
        end

        writeFile(logLines)
        vim.notify(#lines .. " TODO(s) added!", vim.log.levels.INFO)
    end)
end

function M.toggleTodo()
    local line = vim.api.nvim_get_current_line()

    if line:match("^%- %[ %]") then
        -- Mark as complete
        local new_line = line:gsub("^%- %[ %]", "- [x]")
        vim.api.nvim_set_current_line(new_line)

        vim.cmd("silent write")
        vim.notify("TODO completed!", vim.log.levels.INFO)

        -- Auto-reset after completing
        vim.defer_fn(function()
            M.resetTodos()
        end, 200) -- Small delay to ensure file is updated
    elseif line:match("^%- %[x%]") then
        -- Mark as incomplete
        local new_line = line:gsub("^%- %[x%]", "- [ ]")
        vim.api.nvim_set_current_line(new_line)
        vim.cmd("silent write")
        vim.notify("TODO marked incomplete", vim.log.levels.INFO)
    else
        vim.notify("Not a TODO item", vim.log.levels.WARN)
    end
end

-- Reset TODOs (move completed to today's date section)
function M.resetTodos()
    initWorkLog()

    local lines = readFile()
    local sections = findSection(lines)
    local date = getDate()

    -- Extract completed and incomplete TODOs
    local completed = {}
    local incomplete = {}

    for i = sections.todo_start + 1, sections.todo_end do
        local line = lines[i]
        if line:match("^%- %[x%]") then
            table.insert(completed, line)
        elseif line:match("^%- %[ %]") then
            table.insert(incomplete, line)
        end
    end

    if #completed == 0 then
        vim.notify("No completed TODOs to reset", vim.log.levels.WARN)
        return
    end

    -- Rebuild file
    local new_lines = {}

    -- Header
    table.insert(new_lines, "# Work Log")
    table.insert(new_lines, "")

    -- TODO section with only incomplete items
    table.insert(new_lines, "## Tasks")
    table.insert(new_lines, "")
    for _, todo in ipairs(incomplete) do
        table.insert(new_lines, todo)
    end
    table.insert(new_lines, "")
    table.insert(new_lines, "---")
    table.insert(new_lines, "")

    -- Completed section
    table.insert(new_lines, "## Completed Tasks")
    table.insert(new_lines, "")

    -- Check if today's date exists and collect existing tasks by date
    local tasks_by_date = {}
    local current_date = nil

    if sections.completed_start then
        for i = sections.completed_start + 1, sections.completed_end do
            local line = lines[i]
            local trimmed = line:gsub("^%s*(.-)%s*$", "%1")

            -- Check for date header
            if trimmed:match("^###%s") then
                current_date = trimmed
                if not tasks_by_date[current_date] then
                    tasks_by_date[current_date] = {}
                end
            elseif current_date and line:match("^%- %[x%]") then
                -- Add task to current date
                table.insert(tasks_by_date[current_date], line)
            end
        end
    end

    -- Add new completed tasks to today's date
    local today_header = "### " .. date
    if not tasks_by_date[today_header] then
        tasks_by_date[today_header] = {}
    end
    for _, todo in ipairs(completed) do
        table.insert(tasks_by_date[today_header], todo)
    end

    -- Write all dates in order (today first, then older dates)
    local dates_written = {}

    -- Write today first
    if tasks_by_date[today_header] and #tasks_by_date[today_header] > 0 then
        table.insert(new_lines, today_header)
        table.insert(new_lines, "")
        for _, task in ipairs(tasks_by_date[today_header]) do
            table.insert(new_lines, task)
        end
        table.insert(new_lines, "")
        dates_written[today_header] = true
    end

    -- Write other dates in order they appeared
    if sections.completed_start then
        for i = sections.completed_start + 1, sections.completed_end do
            local line = lines[i]
            local trimmed = line:gsub("^%s*(.-)%s*$", "%1")

            if trimmed:match("^###%s") and not dates_written[trimmed] then
                if tasks_by_date[trimmed] and #tasks_by_date[trimmed] > 0 then
                    table.insert(new_lines, trimmed)
                    table.insert(new_lines, "")
                    for _, task in ipairs(tasks_by_date[trimmed]) do
                        table.insert(new_lines, task)
                    end
                    table.insert(new_lines, "")
                    dates_written[trimmed] = true
                end
            end
        end
    end

    table.insert(new_lines, "---")
    table.insert(new_lines, "")

    -- Notes section - preserve all notes
    table.insert(new_lines, "## Notes")
    table.insert(new_lines, "")

    if sections.notes_start then
        for i = sections.notes_start + 1, sections.notes_end do
            table.insert(new_lines, lines[i])
        end
    end

    writeFile(new_lines)
    vim.notify("Reset complete! " .. #completed .. " task(s) archived to " .. date, vim.log.levels.INFO)

    -- Reload file if it's open
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_get_name(buf) == getLogPath() then
            vim.api.nvim_buf_call(buf, function()
                vim.cmd("edit!")
            end)
        end
    end
end

function M.setup()
    vim.keymap.set("n", "<leader>wo", M.workLogOpen, { desc = "Worklog: Open" })
    vim.keymap.set("n", "<leader>wct", M.workLogCaptureTodo, { desc = "Worklog: Capture TODO" })
    vim.keymap.set("n", "<leader>wcn", M.workLogCaptureNote, { desc = "Worklog: Capture Note" })
    vim.keymap.set("n", "<leader>wtt", M.toggleTodo, { desc = "Worklog toggle TODO" })
    vim.keymap.set("n", "<leader>wrt", M.resetTodos, { desc = "Worklog reset TODO" })
end

M.setup()
return M
