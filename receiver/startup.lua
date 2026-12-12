local fv = require("filevars")
local modems = {peripheral.find("modem")}
for i, v in ipairs(modems) do

    if v.isWireless() then

        local modem = v
        break
    end
end

if modem == nil then error("No wireless modem was found") end

local sd = fv.get("session_details") or {channel = 1, auth = 0, input_events = {}}

modem.open(sd.channel)

local function EVENT_LISTENER()

    while true do

        local event = {os.pullEvent()}


        if event[1] == "modem_message" and event[5][1] == sd.auth then

            _ENV.term[event[5][2][1]](table.unpack(event[5][2][2]))
        elseif sd.input_events[event[1]] then

            modem.transmit(sd.channel - 1, 0, {sd.auth, event})
        end
    end
end

local function MAIN()

    modem.transmit(sd.channel - 1, 0, {sd.auth - 1, nil})

    while true do

        if sd.channel ~= fv.get("session_details", "channel") then os.reboot() end
        sleep(0)
    end
end

parallel.waitForAny(EVENT_LISTENER, MAIN)
