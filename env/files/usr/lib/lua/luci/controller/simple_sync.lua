module("luci.controller.simple_sync", package.seeall)

function index()
    if not nixio.fs.access("/usr/lib/lua/luci/model/cbi/simple_sync.lua") then
        return
    end

    entry({"admin", "services", "simple_sync"}, cbi("simple_sync"), "Simple sync", 10).dependent = true
end