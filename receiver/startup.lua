local fv = require("filevars")
local modem = peripheral.wrap("back")

local sd = fv.get("session_details")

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

    modem.transmit(sd.channel - 1, 0, {sd.auth - 1, event})

    local a
    local b = fv.get("session_details", "channel")
    while true do

        a = fv.get("session_details", "channel")
        if a ~= b then os.reboot() end
        b = a
        sleep(0)
    end
end

parallel.waitForAny(EVENT_LISTENER, MAIN)