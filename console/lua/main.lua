--  Индивидуальная работа: 20 программ на 20 языках программирования.
--  Раздел 3.1 — Lua. Консольный редактор расписания.
--
--  Записи расписания (дата, время, описание) хранятся в schedule.txt
--  в формате: YYYY-MM-DD|HH:MM|описание
--  При запуске файл загружается, после каждого изменения сохраняется.
--
--  Команды:
--    add YYYY-MM-DD HH:MM описание
--    edit INDEX YYYY-MM-DD HH:MM описание
--    delete INDEX
--    list
--    help
--    quit
--
--  Запуск:
--    lua main.lua
--    lua main.lua < commands.txt

local FILE = "schedule.txt"
local records = {}

local function trim(value)
    return (value:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function load()
    local file = io.open(FILE, "r")
    if not file then
        return
    end

    for line in file:lines() do
        local date, time, description = line:match("^([^|]*)|([^|]*)|(.*)$")
        if date and time and description then
            records[#records + 1] = {
                date = trim(date),
                time = trim(time),
                description = description,
            }
        end
    end

    file:close()
end

local function save()
    local file = io.open(FILE, "w")
    if not file then
        io.stderr:write("ERROR: cannot write " .. FILE .. "\n")
        return
    end

    for _, record in ipairs(records) do
        file:write(record.date, "|", record.time, "|", record.description, "\n")
    end

    file:close()
end

local function valid_date(value)
    return value:match("^%d%d%d%d%-%d%d%-%d%d$") ~= nil
end

local function valid_time(value)
    return value:match("^%d%d:%d%d$") ~= nil
end

local function list()
    if #records == 0 then
        print("Schedule is empty.")
        return
    end

    for index, record in ipairs(records) do
        print(string.format("%d. %s %s %s", index, record.date, record.time, record.description))
    end
end

local function add(rest)
    local date, time, description = rest:match("^(%S+)%s+(%S+)%s+(.+)$")
    if not date then
        print("Usage: add YYYY-MM-DD HH:MM description")
        return
    end

    if not valid_date(date) or not valid_time(time) then
        print("ERROR: invalid date or time")
        return
    end

    records[#records + 1] = { date = date, time = time, description = description }
    save()
    print("Added record " .. #records .. ".")
end

local function edit(rest)
    local index, date, time, description = rest:match("^(%d+)%s+(%S+)%s+(%S+)%s+(.+)$")
    if not index then
        print("Usage: edit INDEX YYYY-MM-DD HH:MM description")
        return
    end

    index = tonumber(index)
    if not records[index] then
        print("ERROR: no record with index " .. index)
        return
    end

    if not valid_date(date) or not valid_time(time) then
        print("ERROR: invalid date or time")
        return
    end

    records[index] = { date = date, time = time, description = description }
    save()
    print("Record " .. index .. " updated.")
end

local function delete(rest)
    local index = tonumber(rest)
    if not index or not records[index] then
        print("ERROR: no record with this index")
        return
    end

    table.remove(records, index)
    save()
    print("Record " .. index .. " deleted.")
end

local function help()
    print("Commands:")
    print("  add YYYY-MM-DD HH:MM description")
    print("  edit INDEX YYYY-MM-DD HH:MM description")
    print("  delete INDEX")
    print("  list")
    print("  help")
    print("  quit")
end

load()
print("Schedule editor. Type 'help' for commands.")

while true do
    io.write("> ")
    io.flush()

    local line = io.read("l")
    if not line then
        break
    end

    line = trim(line)
    if line ~= "" then
        local command, rest = line:match("^(%a+)%s*(.*)$")
        command = command and command:lower() or ""
        rest = trim(rest or "")

        if command == "add" then
            add(rest)
        elseif command == "edit" then
            edit(rest)
        elseif command == "delete" then
            delete(rest)
        elseif command == "list" then
            list()
        elseif command == "help" then
            help()
        elseif command == "quit" or command == "exit" then
            break
        else
            print("ERROR: unknown command")
        end
    end
end

save()
print("Schedule saved to " .. FILE .. ".")
