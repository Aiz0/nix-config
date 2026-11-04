local mp = require("mp")
local msg = require("mp.msg")
local utils = require("mp.utils")

local options = {
  save_directory = "",
  ffmpeg = "ffmpeg",
  profiles = "copy,mp4",
  vaapi_device = "/dev/dri/renderD128",
  crf = 20,
  preset = "medium",
  qp = 22,
  audio_bitrate = "192k",
}
require("mp.options").read_options(options)

local profiles = {}
for p in options.profiles:gmatch("[^,%s]+") do
  profiles[#profiles + 1] = p
end
if #profiles == 0 then
  profiles = {"copy"}
end
local profile_index = 1

local START_TIME = nil
local END_TIME = nil
local busy = false

local function osd(text, duration)
  mp.osd_message(text, duration or 2)
end

local function sanitize(name)
  if not name then
    return "clip"
  end
  name = name:gsub("[\\/:*?\"<>|]", "_")
  name = name:gsub("^%s+", ""):gsub("%s+$", "")
  if name == "" then
    return "clip"
  end
  return name
end

local function format_ts(seconds, sep)
  seconds = math.max(0, seconds)
  local ms = math.floor((seconds - math.floor(seconds)) * 1000 + 0.5)
  local total = math.floor(seconds)
  if ms == 1000 then
    ms = 0
    total = total + 1
  end
  local s = total % 60
  local m = math.floor(total / 60) % 60
  local h = math.floor(total / 3600)
  return string.format("%02d%s%02d%s%02d.%03d", h, sep, m, sep, s, ms)
end

local function current_profile()
  return profiles[profile_index]
end

local function expand_save_dir()
  return mp.command_native({"expand-path", options.save_directory})
end

local function ensure_dir(path)
  utils.subprocess({args = {"mkdir", "-p", path}, playback_only = false})
end

local function get_data()
  local path = mp.get_property("path")
  if not path then
    return nil
  end
  local d = {}
  d.inpath = path
  d.is_stream = path:match("^%a[%w+.-]*://") ~= nil
  local _, file = utils.split_path(path)
  d.infile = file or mp.get_property("filename") or "clip"
  d.title = mp.get_property("media-title") or d.infile
  local ext = d.infile:match("%.([^%.]+)$") or "mkv"
  d.ext = ext:lower()
  return d
end

local function append(dst, src)
  for _, v in ipairs(src) do
    dst[#dst + 1] = v
  end
  return dst
end

local function header_args()
  local hdrs = mp.get_property_native("http-header-fields")
  local list = {}
  if type(hdrs) == "table" then
    for _, h in ipairs(hdrs) do
      list[#list + 1] = h
    end
  else
    local s = mp.get_property("http-header-fields")
    if s and s ~= "" then
      list[1] = s
    end
  end
  if #list == 0 then
    return {}
  end
  return {"-headers", table.concat(list, "\r\n") .. "\r\n"}
end

local function selected_ff_index(kind, id_prop)
  local id = mp.get_property_number(id_prop)
  if not id then
    return nil
  end
  for _, track in ipairs(mp.get_property_native("track-list") or {}) do
    if track.type == kind and track.id == id then
      return track["ff-index"]
    end
  end
  return nil
end

local function build_output(d, profile, ext)
  local dir = utils.join_path(expand_save_dir(), sanitize(d.title))
  local name = string.format("%s_%s-%s_%s.%s", sanitize(d.title), format_ts(d.start_time, "-"), format_ts(d.end_time, "-"), profile, ext)
  return dir, utils.join_path(dir, name)
end

local function run_ffmpeg(args, done)
  mp.command_native_async({name = "subprocess", args = args, playback_only = false, capture_stdout = true, capture_stderr = true}, function(success)
    if done then
      done(success)
    end
  end)
end

local function parse_srt_ts(value)
  local h, m, s, ms = value:match("(%d+):(%d+):(%d+)[,%.](%d+)")
  if not h then
    return nil
  end
  return tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(s) + tonumber(ms) / 1000
end

local function fmt_srt_ts(seconds)
  seconds = math.max(0, seconds)
  local ms = math.floor((seconds - math.floor(seconds)) * 1000 + 0.5)
  local total = math.floor(seconds)
  if ms == 1000 then
    ms = 0
    total = total + 1
  end
  return string.format("%02d:%02d:%02d,%03d", math.floor(total / 3600), math.floor(total / 60) % 60, total % 60, ms)
end

local function fix_srt(path, offset, duration)
  local f = io.open(path, "r")
  if not f then
    return
  end
  local data = f:read("*a")
  f:close()
  data = data:gsub("\r\n", "\n")
  local lines = {}
  for line in (data .. "\n"):gmatch("(.-)\n") do
    lines[#lines + 1] = line
  end
  local out = {}
  local index = 0
  local i = 1
  while i <= #lines do
    while i <= #lines and lines[i]:match("^%s*$") do
      i = i + 1
    end
    local block = {}
    while i <= #lines and not lines[i]:match("^%s*$") do
      block[#block + 1] = lines[i]
      i = i + 1
    end
    local timing = nil
    for j, line in ipairs(block) do
      if line:find("-->") then
        timing = j
        break
      end
    end
    if timing then
      local a, b = block[timing]:match("([%d:,%.]+)%s*%-%->%s*([%d:,%.]+)")
      local start_ts = a and parse_srt_ts(a)
      local end_ts = b and parse_srt_ts(b)
      if start_ts and end_ts then
        local new_start = start_ts - offset
        local new_end = end_ts - offset
        if new_end > 0 and new_start <= duration then
          if new_start < 0 then
            new_start = 0
          end
          if new_end > duration then
            new_end = duration
          end
          local text = {}
          for j = timing + 1, #block do
            local line = block[j]:gsub("<[^>]*>", ""):gsub("{\\[^}]*}", "")
            text[#text + 1] = line
          end
          if #text > 0 then
            index = index + 1
            out[#out + 1] = tostring(index)
            out[#out + 1] = fmt_srt_ts(new_start) .. " --> " .. fmt_srt_ts(new_end)
            for _, line in ipairs(text) do
              out[#out + 1] = line
            end
            out[#out + 1] = ""
          end
        end
      end
    end
  end
  f = io.open(path, "w")
  if not f then
    return
  end
  f:write(table.concat(out, "\n"))
  f:close()
end

local function extract_subtitle(d, video_out)
  local sid = mp.get_property_number("sid")
  if not sid or sid < 0 then
    return
  end
  local track = nil
  for _, t in ipairs(mp.get_property_native("track-list") or {}) do
    if t.type == "sub" and t.id == sid then
      track = t
      break
    end
  end
  if not track then
    return
  end
  local external = track["external-filename"]
  local map
  if external then
    map = "0:0"
  else
    if not track["ff-index"] then
      return
    end
    map = "0:" .. tostring(track["ff-index"])
  end
  local source = external or d.inpath
  local delay = mp.get_property_number("sub-delay") or 0
  local seek = math.max(0, d.start_time - delay)
  msg.info(string.format("mpvcut: subtitle seek=%.3f delay=%.3f", seek, delay))
  local srt_path = video_out:gsub("%.[^%.]+$", ".srt")
  local args = {options.ffmpeg, "-nostdin", "-y", "-loglevel", "error"}
  append(args, header_args())
  args[#args + 1] = "-i"
  args[#args + 1] = source
  args[#args + 1] = "-ss"
  args[#args + 1] = tostring(seek)
  args[#args + 1] = "-t"
  args[#args + 1] = tostring(d.duration)
  args[#args + 1] = "-map"
  args[#args + 1] = map
  args[#args + 1] = "-c:s"
  args[#args + 1] = "srt"
  args[#args + 1] = srt_path
  run_ffmpeg(args, function(success)
    if success then
      fix_srt(srt_path, seek, d.duration)
      osd("Saved subtitles: " .. srt_path, 4)
    else
      msg.warn("Sidecar subtitle extraction failed")
    end
  end)
end

local function copy_action(d)
  local ext = d.is_stream and "mkv" or d.ext
  local out_dir, out_path = build_output(d, "copy", ext)
  ensure_dir(out_dir)
  local args = {options.ffmpeg, "-nostdin", "-y", "-loglevel", "error"}
  append(args, header_args())
  args[#args + 1] = "-ss"
  args[#args + 1] = tostring(d.start_time)
  args[#args + 1] = "-i"
  args[#args + 1] = d.inpath
  args[#args + 1] = "-t"
  args[#args + 1] = tostring(d.duration)
  args[#args + 1] = "-map"
  args[#args + 1] = "0"
  args[#args + 1] = "-dn"
  args[#args + 1] = "-c"
  args[#args + 1] = "copy"
  args[#args + 1] = "-avoid_negative_ts"
  args[#args + 1] = "make_zero"
  args[#args + 1] = out_path
  run_ffmpeg(args, function(success)
    if success then
      osd("Saved: " .. out_path, 5)
    else
      osd("Cut failed", 5)
    end
    busy = false
  end)
end

local function run_encode(d, use_vaapi)
  local out_dir, out_path = build_output(d, "mp4", "mp4")
  ensure_dir(out_dir)
  local vidx = selected_ff_index("video", "vid")
  local aidx = selected_ff_index("audio", "aid")
  local args = {options.ffmpeg, "-nostdin", "-y", "-loglevel", "error"}
  if use_vaapi then
    args[#args + 1] = "-vaapi_device"
    args[#args + 1] = options.vaapi_device
  end
  append(args, header_args())
  args[#args + 1] = "-i"
  args[#args + 1] = d.inpath
  args[#args + 1] = "-ss"
  args[#args + 1] = tostring(d.start_time)
  args[#args + 1] = "-t"
  args[#args + 1] = tostring(d.duration)
  args[#args + 1] = "-map"
  args[#args + 1] = vidx and ("0:" .. vidx) or "0:v:0?"
  args[#args + 1] = "-map"
  args[#args + 1] = aidx and ("0:" .. aidx) or "0:a:0?"
  if use_vaapi then
    args[#args + 1] = "-vf"
    args[#args + 1] = "format=nv12,hwupload"
    args[#args + 1] = "-c:v"
    args[#args + 1] = "h264_vaapi"
    args[#args + 1] = "-qp"
    args[#args + 1] = tostring(options.qp)
  else
    args[#args + 1] = "-c:v"
    args[#args + 1] = "libx264"
    args[#args + 1] = "-crf"
    args[#args + 1] = tostring(options.crf)
    args[#args + 1] = "-preset"
    args[#args + 1] = options.preset
  end
  args[#args + 1] = "-c:a"
  args[#args + 1] = "aac"
  args[#args + 1] = "-b:a"
  args[#args + 1] = options.audio_bitrate
  args[#args + 1] = "-movflags"
  args[#args + 1] = "+faststart"
  args[#args + 1] = out_path
  run_ffmpeg(args, function(success)
    if success then
      osd("Saved: " .. out_path, 5)
      extract_subtitle(d, out_path)
      busy = false
    elseif use_vaapi then
      msg.warn("VAAPI encode failed, retrying with libx264")
      run_encode(d, false)
    else
      osd("Encode failed", 5)
      busy = false
    end
  end)
end

local function encode_action(d)
  run_encode(d, true)
end

local ACTIONS = {
  copy = copy_action,
  mp4 = encode_action,
}

local function set_start()
  local t = mp.get_property_number("time-pos")
  if not t then
    return
  end
  START_TIME = t
  osd("Start: " .. format_ts(t, ":"), 2)
end

local function set_end()
  local t = mp.get_property_number("time-pos")
  if not t then
    return
  end
  END_TIME = t
  osd("End: " .. format_ts(t, ":"), 2)
end

local function cancel()
  START_TIME = nil
  END_TIME = nil
  osd("Selection cleared", 2)
end

local function cycle_profile()
  profile_index = profile_index % #profiles + 1
  osd("Profile: " .. current_profile(), 2)
end

local function make_clip()
  if busy then
    osd("Already working", 2)
    return
  end
  if not START_TIME or not END_TIME then
    osd("Set start and end first", 2)
    return
  end
  local d = get_data()
  if not d then
    return
  end
  local s, e = START_TIME, END_TIME
  if s > e then
    s, e = e, s
  end
  if e - s < 0.05 then
    osd("Selection too short", 2)
    return
  end
  d.start_time = s
  d.end_time = e
  d.duration = e - s
  local action = ACTIONS[current_profile()]
  if not action then
    osd("Unknown profile: " .. current_profile(), 3)
    return
  end
  busy = true
  osd(string.format("%s %s-%s", current_profile(), format_ts(s, ":"), format_ts(e, ":")), 3)
  action(d)
end

mp.add_key_binding(nil, "set-start", set_start)
mp.add_key_binding(nil, "set-end", set_end)
mp.add_key_binding(nil, "make-clip", make_clip)
mp.add_key_binding(nil, "cycle-profile", cycle_profile)
mp.add_key_binding(nil, "cancel", cancel)