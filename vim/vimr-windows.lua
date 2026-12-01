-- Space P projects and VimR windows for scripts run outside VimR with nvim -l (chrome-mr/host.lua, unity-vimr/open.lua):
-- local V = dofile(vim.fs.dirname(arg[0]) .. '/../vimr-windows.lua')
local M = {}
vim.env.PATH = '/opt/homebrew/bin:' .. vim.env.PATH -- Chrome / Unity start them with the bare system PATH; vimr's python3 is brew's

-- startify sessions, as Space P lists them
function M.projects()
  return vim.tbl_filter(function(n) return n ~= '__LAST__' and not n:find('%.json$') end, -- .diffview.json: layouts, not sessions
    vim.fn.readdir(vim.fn.stdpath('data') .. '/session'))
end

function M.run(cmd) return vim.system(cmd, { text = true, timeout = 3000 }):wait() end
function M.q(s) return "'" .. s:gsub("'", "''") .. "'" end -- vim string literal

-- nvims of open VimR windows; not stray ones a crashed VimR left (their parent is then launchd)
local function pipes()
  local vimr, res = vim.split(vim.trim(M.run({ 'pgrep', '-x', 'VimR' }).stdout), '\n'), {}
  for l in M.run({ 'ps', '-axwwo', 'ppid=,command=' }).stdout:gmatch('[^\n]+') do
    local ppid, pipe = l:match('^%s*(%d+) %S+/NvimServer .*%-%-listen (%S+)')
    if pipe and vim.tbl_contains(vimr, ppid) then table.insert(res, pipe) end
  end
  return res
end
function M.remote(pipe, expr)
  local r = M.run({ vim.v.progpath, '--server', pipe, '--remote-expr', expr })
  return r.code == 0 and vim.trim(r.stdout) or nil, r.stderr
end
-- the nvim of the VimR window holding the project
function M.window(project)
  for _, pipe in ipairs(pipes()) do
    if M.remote(pipe, "ProjectLabel('')") == project then return pipe end
  end
end

return M
