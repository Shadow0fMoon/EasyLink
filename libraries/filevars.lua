local fv = {}

local fv_dir = "fv"

function fv.setDir(name)

    fv_dir = name
end

function fv.set(value, file, setting)

    file = fv_dir.."/"..file
    if fs.isDir(file) then error(file.." is a directory") end
    local f = fs.open(file, "w+")
    local t = textutils.unserialize(f.readAll()) or {}
    if setting then

        t[setting] = value
    else

        t = value
    end
    
    f.write(textutils.serialize(t))
    f.close()
end

function fv.get(file, setting)

    local f = fs.open(fv_dir.."/"..file, "r")
    if f == nil then return nil end
    local t = textutils.unserialize(f.readAll()) or {}
    f.close()
    if setting then

        return t[setting]
    else

        return t
    end
end

return fv