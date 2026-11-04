local mp = require("mp")
local msg = require("mp.msg")
local utils = require("mp.utils")

local parse_json = utils.parse_json
local format_json = utils.format_json

local options = {
  store_file = "",
}
require("mp.options").read_options(options)

local store = {}

local function osd(text, duration)
  mp.osd_message(text, duration or 2)
end

local function sanitize(name)
  if not name then
    return "unknown"
  end
  name = name:gsub("[\\/:*?\"<>|]", "_")
  if name == "" then
    return "unknown"
  end
  return name
end

local function current_key()
  local path = mp.get_property("path")
  if path then
    local id = path:match("/[Vv]ideos/([^/%?]+)")
    if id then
      return id
    end
  end
  return sanitize(mp.get_property("media-title") or mp.get_property("filename"))
end

local function ensure_parent(path)
  local dir = utils.split_path(path)
  if dir and dir ~= "" then
    utils.subprocess({args = {"mkdir", "-p", dir}, playback_only = false})
  end
end

local function load()
  store = {}
  if not options.store_file or options.store_file == "" then
    return
  end
  local f = io.open(options.store_file, "r")
  if not f then
    return
  end
  local data = f:read("*a")
  f:close()
  if not data or data == "" or not parse_json then
    return
  end
  local ok, parsed = pcall(parse_json, data)
  if ok and type(parsed) == "table" then
    store = parsed
  end
end

local function save()
  if not options.store_file or options.store_file == "" or not format_json then
    return
  end
  ensure_parent(options.store_file)
  local f = io.open(options.store_file, "w")
  if not f then
    msg.error("Cannot write bookmark store")
    return
  end
  f:write(format_json(store))
  f:close()
end

local function list()
  local key = current_key()
  if type(store[key]) ~= "table" then
    store[key] = {}
  end
  return store[key]
end

local function format_hms(seconds)
  seconds = math.max(0, math.floor(seconds + 0.5))
  local s = seconds % 60
  local m = math.floor(seconds / 60) % 60
  local h = math.floor(seconds / 3600)
  if h > 0 then
    return string.format("%d:%02d:%02d", h, m, s)
  end
  return string.format("%02d:%02d", m, s)
end

local function seek_to(t)
  mp.commandv("seek", tostring(t), "absolute+exact")
end

local function add()
  local t = mp.get_property_number("time-pos")
  if not t then
    return
  end
  local arr = list()
  arr[#arr + 1] = t
  table.sort(arr)
  save()
  osd("Bookmark: " .. format_hms(t), 2)
end

local function next_bookmark()
  local t = mp.get_property_number("time-pos")
  if not t then
    return
  end
  local best = nil
  for _, b in ipairs(list()) do
    if b > t + 0.5 and (not best or b < best) then
      best = b
    end
  end
  if best then
    seek_to(best)
  else
    osd("No next bookmark", 1.5)
  end
end

local function prev_bookmark()
  local t = mp.get_property_number("time-pos")
  if not t then
    return
  end
  local best = nil
  for _, b in ipairs(list()) do
    if b < t - 0.5 and (not best or b > best) then
      best = b
    end
  end
  if best then
    seek_to(best)
  else
    osd("No previous bookmark", 1.5)
  end
end

local function remove(index)
  index = tonumber(index)
  local arr = list()
  if not index or not arr[index] then
    return
  end
  table.remove(arr, index)
  save()
  osd("Bookmark removed", 1.5)
end

local function menu()
  local arr = list()
  if #arr == 0 then
    osd("No bookmarks", 1.5)
    return
  end
  local jump_items = {}
  local delete_items = {}
  for i, b in ipairs(arr) do
    jump_items[#jump_items + 1] = {
      title = format_hms(b),
      value = string.format("seek %s absolute+exact", tostring(b)),
    }
    delete_items[#delete_items + 1] = {
      title = format_hms(b),
      value = string.format("script-message-to jfbookmarks remove %d", i),
    }
  end
  local data = {
    items = {
      {title = "Jump to", items = jump_items},
      {title = "Delete", items = delete_items},
    },
  }
  if not format_json then
    osd("Bookmark menu unavailable", 1.5)
    return
  end
  mp.commandv("script-message-to", "uosc", "open-menu", format_json(data))
end

mp.add_key_binding(nil, "add", add)
mp.add_key_binding(nil, "next", next_bookmark)
mp.add_key_binding(nil, "prev", prev_bookmark)
mp.add_key_binding(nil, "menu", menu)
mp.register_script_message("remove", remove)
mp.register_event("file-loaded", load)
load()
