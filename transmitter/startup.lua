local fv = require("filevars")

local d = peripheral.find("drive")
local modems = {peripheral.find("modem")}
for i, v in ipairs(modems) do

    if v.isWireless() then

        local modem = v
        break
    end
end

local FILE = "pocket_program.lua"

local sd = fv.get("session_details")
if sd == nil then
    
    sd = {

        channel = math.random(10, 65535),
        auth = math.random(-1000000, 1000000),
        input_events = {

            char = "",
            file_transfer = "",
            key = "",
            key_up = "",
            mouse_click = "",
            mouse_drag = "",
            mouse_scroll = "",
            mouse_up = "",
            paste = ""
        }
    }

    fv.set(sd, "session_details")
end

modem.closeAll()
modem.open(sd.channel - 1)

local term_ = {}
term_.blit = term.blit
term_.clear = term.clear
term_.clearLine = term.clearLine
term_.scroll = term.scroll
term_.setBackgroundColor = term.setBackgroundColor
term_.setBackgroundColour = term.setBackgroundColour
term_.setCursorBlink = term.setCursorBlink
term_.setCursorPos = term.setCursorPos
term_.setPaletteColor = term.setPaletteColor
term_.setPaletteColour = term.setPaletteColour
term_.setTextColor = term.setTextColor
term_.setTextColour = term.setTextColour
term_.write = term.write

function term.blit(...)

    modem.transmit(sd.channel, 0, {sd.auth, {"blit", {...}}})
    term_.blit(...)
end

function term.clear(...)

    modem.transmit(sd.channel, 0, {sd.auth, {"clear", {...}}})
    term_.clear(...)
end

function term.clearLine(...)

    modem.transmit(sd.channel, 0, {sd.auth, {"clearLine", {...}}})
    term_.clearLine(...)
end

function term.scroll(...)

    modem.transmit(sd.channel, 0, {sd.auth, {"scroll", {...}}})
    term_.scroll(...)
end

function term.setBackgroundColor(...)

    modem.transmit(sd.channel, 0, {sd.auth, {"setBackgroundColor", {...}}})
    term_.setBackgroundColor(...)
end

function term.setBackgroundColour(...)

    modem.transmit(sd.channel, 0, {sd.auth, {"setBackgroundColour", {...}}})
    term_.setBackgroundColour(...)
end

function term.setCursorBlink(...)

    modem.transmit(sd.channel, 0, {sd.auth, {"setCursorBlink", {...}}})
    term_.setCursorBlink(...)
end

function term.setCursorPos(...)

    modem.transmit(sd.channel, 0, {sd.auth, {"setCursorPos", {...}}})
    term_.setCursorPos(...)
end

function term.setPaletteColor(...)

    modem.transmit(sd.channel, 0, {sd.auth, {"setPaletteColor", {...}}})
    term_.setPaletteColor(...)
end

function term.setPaletteColour(...)

    modem.transmit(sd.channel, 0, {sd.auth, {"setPaletteColour", {...}}})
    term_.setPaletteColour(...)
end

function term.setTextColor(...)

    modem.transmit(sd.channel, 0, {sd.auth, {"setTextColor", {...}}})
    term_.setTextColor(...)
end

function term.setTextColour(...)

    modem.transmit(sd.channel, 0, {sd.auth, {"setTextColour", {...}}})
    term_.setTextColour(...)
end

function term.write(...)

    modem.transmit(sd.channel, 0, {sd.auth, {"write", {...}}})
    term_.write(...)
end

local function MODEM_LISTENER()

    term.clear()
    term.setCursorPos(1, 1)

    while true do

        local event = {os.pullEvent("modem_message")}

        if event[5][1] == sd.auth then

            os.queueEvent(table.unpack(event[5][2]))
        elseif event[5][1] == sd.auth - 1 then

            os.reboot()
        end
    end
end

local function SHELL()
    
    shell.run("shell")
    os.shutdown()
end

local function MAIN()

    --sleep(0)

    term.clearLine()
    term.setCursorPos(1, 2)
    if settings.get("motd.enable") == true then
        
        shell.run("motd")
    end

    if term.isColor() then
        
        local bgc = term.getBackgroundColor()
        term.blit("> ", "40", colors.toBlit(bgc)..colors.toBlit(bgc))
    else

        term.write("> ")
    end

    while true do

        if d.isDiskPresent() then

            local files = fs.list(d.getMountPath())

            fs.delete(d.getMountPath().."/fv/session_details")

            fs.copy("fv/session_details", d.getMountPath().."/fv/session_details")
            d.ejectDisk()
        end

        sleep(0)
    end
end

parallel.waitForAny(MODEM_LISTENER, SHELL, MAIN)
