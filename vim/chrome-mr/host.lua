#!/opt/homebrew/bin/nvim -l
-- Native messaging host of the VimR MR Chrome extension (manifest.json here; vimr.mr.json registers it with Chrome).
-- One request per run: 4-byte length (little endian) + JSON on stdin, the reply the same way on stdout.
--   {cmd = 'list'}                      -> {projects = {...}}   startify sessions, as Space P lists them
--   {cmd = 'open', project = , url = }  -> {ok = true} | {error = ...}
-- open: the VimR window holding the project comes to front and runs :MR url (ProjectMR in mappings.vim);
-- with none, a new VimR window loads the project first, like Space P's "New window"
vim.env.PATH = '/opt/homebrew/bin:' .. vim.env.PATH -- Chrome starts it with the bare system PATH; vimr's python3 is brew's

local function projects()
  return vim.tbl_filter(function(n) return n ~= '__LAST__' and not n:find('%.json$') end, -- .diffview.json: layouts, not sessions
    vim.fn.readdir(vim.fn.stdpath('data') .. '/session'))
end

local function run(cmd) return vim.system(cmd, { text = true, timeout = 3000 }):wait() end
local function q(s) return "'" .. s:gsub("'", "''") .. "'" end -- vim string literal

-- nvims of open VimR windows; not stray ones a crashed VimR left (their parent is then launchd)
local function vimr_pipes()
  local vimr, pipes = vim.split(vim.trim(run({ 'pgrep', '-x', 'VimR' }).stdout), '\n'), {}
  for l in run({ 'ps', '-axwwo', 'ppid=,command=' }).stdout:gmatch('[^\n]+') do
    local ppid, pipe = l:match('^%s*(%d+) %S+/NvimServer .*%-%-listen (%S+)')
    if pipe and vim.tbl_contains(vimr, ppid) then table.insert(pipes, pipe) end
  end
  return pipes
end
local function remote(pipe, expr)
  local r = run({ vim.v.progpath, '--server', pipe, '--remote-expr', expr })
  return r.code == 0 and vim.trim(r.stdout) or nil, r.stderr
end

local function open(project, url)
  if not vim.tbl_contains(projects(), project) then return 'no project ' .. tostring(project) end
  -- the url ends up in vim commands: only plain MR urls
  if type(url) ~= 'string' or not url:match('^https://ezhee%.net/[%w%-%._/]+/%-/merge_requests/%d+$') then
    return 'not an MR url: ' .. tostring(url)
  end
  for _, pipe in ipairs(vimr_pipes()) do
    if remote(pipe, "ProjectLabel('')") == project then
      run({ 'open', '-a', 'VimR' })
      local res, err = remote(pipe, 'ProjectMR(' .. q(url) .. ')')
      return not res and 'VimR window of ' .. project .. ': ' .. err or nil
    end
  end
  -- after the session's SessionLoadPost timer, which cds to the project (mappings.vim)
  local r = run({ 'vimr', '--nvim', '-c', 'call startify#session_load(0, ' .. q(project) .. ')',
    '-c', 'call timer_start(0, {-> nvim_command(' .. q('MR ' .. url) .. ')})' })
  return r.code ~= 0 and 'vimr: ' .. r.stderr or nil
end

local ok, res = pcall(function()
  local len = assert(io.stdin:read(4), 'no request')
  local msg = vim.json.decode(io.stdin:read(len:byte(1) + len:byte(2) * 256 + len:byte(3) * 65536 + len:byte(4) * 16777216))
  if msg.cmd == 'list' then return { projects = projects() } end
  if msg.cmd ~= 'open' then error('unknown cmd ' .. tostring(msg.cmd)) end
  local err = open(msg.project, msg.url)
  return err and { error = err } or { ok = true }
end)
local out = vim.json.encode(ok and res or { error = tostring(res) })
local n = #out
io.stdout:write(string.char(n % 256, math.floor(n / 256) % 256, math.floor(n / 65536) % 256, math.floor(n / 16777216)), out)
io.stdout:flush()
