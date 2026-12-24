local fs  = require "nixio.fs"
local sys = require "luci.sys"

m = Map("simple_sync", "Simple sync", "Secure data sync with rsync over SSH")

k = m:section(TypedSection, "global", "SSH key management")
k.anonymous = true
k.addremove = false

local key_val = sys.exec("dropbearkey -y -f /root/.ssh/id_ed25519 | grep ssh-ed25519")
local_key = k:option(DummyValue, "_local_key", "Your public key", "Copy this key and enter it on another device")
local_key.rawhtml = true
local_key.value = "<textarea readonly style='width: 100%; height: 30px; resize: none;'>" .. key_val .. "</textarea>"

remote_key = k:option(TextValue, "_remote_key", "Add public key", "Insert public key from another devie and press 'Save & Apply'.")
remote_key.wrap = "off"
remote_key.rows = 1

function remote_key.write(self, section, value)
    if value and value ~= "" then
        fs.mkdir("/etc/dropbear", 700)
        local auth_file = "/etc/dropbear/authorized_keys"
        local current_keys = fs.readfile(auth_file) or ""
        
        if not current_keys:find(value, 1, true) then
            local f = io.open(auth_file, "a")
            if f then
                f:write("\n" .. value .. "\n")
                f:close()
            end
        end
        self.map:set(section, "_remote_key", "")
    end
end

function remote_key.cfgvalue(self, section)
    return ""
end

s = m:section(TypedSection, "peer", "Connected devices")
s.addremove = true
s.anonymous = false
s.template  = "cbi/tsection"

en = s:option(Flag, "enabled", "Enabled")
en.rmempty = false

ip = s:option(Value, "remote_ip", "Remote device IP")
ip.datatype = "ip4addr"

port = s:option(Value, "port", "Port")
port.datatype = "port"
port.default = "22"
port.rmempty = false

ldir = s:option(Value, "local_dir", "Local dir")
rdir = s:option(Value, "remote_dir", "Remote dir")

cron = s:option(Value, "cron_schedule", "Cron schedule", "Example: 0 * * * * (every hour)")
cron.default = "0 2 * * *" -- Default at 02:00 every day

-- Show status
status = s:option(DummyValue, "_status", "Last sync status")
function status.cfgvalue(self, section)
    local stat = fs.readfile("/var/run/simple_sync_" .. section .. ".status")
    return stat or "Waiting..."
end

-- Manual start
btn = s:option(Button, "_sync", "Sync now")
btn.inputstyle = "apply"
function btn.write(self, section)
    sys.call("/usr/bin/simple_sync.sh " .. section .. " &")
end

function m.on_after_commit(self)
    sys.call("/usr/bin/simple_sync_cron.sh")
end

return m