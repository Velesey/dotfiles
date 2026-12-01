#!/opt/homebrew/bin/nvim -l
-- Native messaging host of the VimR MR Chrome extension (manifest.json here; vimr.mr.json registers it with Chrome).
-- One request per run: 4-byte length (little endian) + JSON on stdin, the reply the same way on stdout.
--   {cmd = 'list'}                      -> {projects = {...}}   startify sessions, as Space P lists them
--   {cmd = 'open', project = , url = }  -> {ok = true} | {error = ...}
-- open: the VimR window holding the project comes to front and runs :MR url (ProjectMR in mappings.vim);
-- with none, a new VimR window loads the project first, like Space P's "New window"
local V = dofile(vim.fs.dirname(arg[0]) .. '/../vimr-windows.lua')

local function open(project, url)
  if not vim.tbl_contains(V.projects(), project) then return 'no project ' .. tostring(project) end
  -- the url ends up in vim commands: only plain MR urls
  if type(url) ~= 'string' or not url:match('^https://ezhee%.net/[%w%-%._/]+/%-/merge_requests/%d+$') then
    return 'not an MR url: ' .. tostring(url)
  end
  local pipe = V.window(project)
  if pipe then
    V.run({ 'open', '-a', 'VimR' })
    local res, err = V.remote(pipe, 'ProjectMR(' .. V.q(url) .. ')')
    return not res and 'VimR window of ' .. project .. ': ' .. err or nil
  end
  -- after the session's SessionLoadPost timer, which cds to the project (mappings.vim)
  local r = V.run({ 'vimr', '--nvim', '-c', 'call startify#session_load(0, ' .. V.q(project) .. ')',
    '-c', 'call timer_start(0, {-> nvim_command(' .. V.q('MR ' .. url) .. ')})' })
  return r.code ~= 0 and 'vimr: ' .. r.stderr or nil
end

local ok, res = pcall(function()
  local len = assert(io.stdin:read(4), 'no request')
  local msg = vim.json.decode(io.stdin:read(len:byte(1) + len:byte(2) * 256 + len:byte(3) * 65536 + len:byte(4) * 16777216))
  if msg.cmd == 'list' then return { projects = V.projects() } end
  if msg.cmd ~= 'open' then error('unknown cmd ' .. tostring(msg.cmd)) end
  local err = open(msg.project, msg.url)
  return err and { error = err } or { ok = true }
end)
local out = vim.json.encode(ok and res or { error = tostring(res) })
local n = #out
io.stdout:write(string.char(n % 256, math.floor(n / 256) % 256, math.floor(n / 65536) % 256, math.floor(n / 16777216)), out)
io.stdout:flush()
