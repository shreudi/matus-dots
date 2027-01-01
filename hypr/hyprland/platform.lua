-- Internal runtime/hardware environment detection.

local function read_first_line(path)
    local f = io.open(path, "r")
    if not f then
        return nil
    end
    local line = f:read("*l")
    f:close()
    return line
end

local sys_vendor = read_first_line("/sys/class/dmi/id/sys_vendor")
local isVMware = sys_vendor ~= nil and sys_vendor:lower():find("vmware", 1, true) ~= nil

local nvidia_version = read_first_line("/proc/driver/nvidia/version")
local isNvidia = nvidia_version ~= nil and nvidia_version:find("NVRM", 1, true) ~= nil

return {
    isVMware = isVMware,
    isNvidia = isNvidia,
}
