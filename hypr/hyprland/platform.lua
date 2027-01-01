-- Internal runtime/hardware environment detection.

local isVMware = false
do
    local f = io.open("/sys/class/dmi/id/sys_vendor", "r")
    if f then
        isVMware = (f:read("*l") or ""):lower():find("vmware", 1, true) ~= nil
        f:close()
    end
end

return {
    isVMware = isVMware,
}
