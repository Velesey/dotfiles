#!/opt/homebrew/bin/nvim -l
-- Unity's External Script Editor (UnityVimR.app runs it with what Unity passed): in any order a number (the line),
-- a dir (the Unity project, $(ProjectPath)) and a file; with no dir, the project is the file's folder with ProjectSettings.
-- The project is the Space P one named like the Unity project's folder, case and - _ spaces aside (Madout_V22 → Madout-V22):
-- its VimR window comes to front and opens the file (ProjectEdit in mappings.vim); with none, a new VimR window loads it;
-- no such project → a new window cds to the Unity project, opens the file and saves it as a project named like the folder
local V = dofile(vim.fs.dirname(arg[0]) .. '/../vimr-windows.lua')

local function main(args)
  local line, paths = 0, {}
  for _, a in ipairs(args) do
    if a:match('^%d+$') then line = tonumber(a) elseif a ~= '' then table.insert(paths, a) end
  end
  -- a Console row whose top frame is Unity's own (Debug.bindings.h, below a [HideInCallstack] logger): Unity sends nothing
  if #paths == 0 then return 'Unity sent no file. For a Console log, click the (at Assets/….cs:line) link in its stack trace' end
  local root = vim.iter(paths):find(function(p) return vim.fn.isdirectory(p) == 1 end)
  local file = vim.iter(paths):find(function(p) return vim.fn.isdirectory(p) == 0 end) or ''
  if file ~= '' and root and not vim.startswith(file, '/') then file = root .. '/' .. file end
  root = root or file ~= '' and vim.fs.root(file, 'ProjectSettings')
  if not root then return 'no Unity project in ' .. vim.inspect(args) end
  -- a stack-trace link into Unity's own code (/Users/bokken/..., where Unity was built) has no file here
  if file ~= '' and vim.fn.filereadable(file) == 0 then
    return 'no file ' .. file .. '\n\nUnity\'s own code? Click a stack-trace link into Assets/ further down'
  end
  local name = vim.fs.basename(vim.fs.normalize(root))
  local function norm(s) return (s:lower():gsub('[%s_-]', '')) end
  local project = vim.iter(V.projects()):find(function(p) return norm(p) == norm(name) end)
  local function edit(focus) return 'ProjectEdit(' .. V.q(file) .. ', ' .. line .. ', ' .. focus .. ')' end
  local pipe = project and V.window(project)
  if pipe then
    V.run({ 'open', '-a', 'VimR' })
    local res, err = V.remote(pipe, edit(1))
    return not res and 'VimR window of ' .. project .. ': ' .. err or nil
  end
  local r = project
      -- after the session's SessionLoadPost timer, which cds to the project (mappings.vim)
      and V.run({ 'vimr', '--nvim', '-c', 'call startify#session_load(0, ' .. V.q(project) .. ')',
        '-c', 'call timer_start(0, {-> ' .. edit(0) .. '})' })
      or V.run({ 'vimr', '--nvim', '-c', 'cd ' .. vim.fn.fnameescape(root), '-c', 'call ' .. edit(0), '-c', 'ProjectSave ' .. name })
  return r.code ~= 0 and 'vimr: ' .. r.stderr or nil
end

-- started by Unity, nowhere to print: errors (returned or thrown) in an alert; not V.run, its timeout would close it
local _, err = pcall(main, vim.list_slice(arg, 1, #arg))
if err then
  vim.system({ 'osascript', '-e', 'on run argv', '-e', 'display alert "UnityVimR" message (item 1 of argv)', '-e', 'end run',
    tostring(err) }):wait()
end
