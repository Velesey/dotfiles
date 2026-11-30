// MR page: project (startify session) picker + button; the host opens it in VimR and runs :MR with this MR's url
const mr = location.pathname.match(/^\/(.+?)\/-\/merge_requests\/\d+/);
if (mr) chrome.runtime.sendMessage({ cmd: 'list' }, r => {
  const box = document.createElement('div');
  box.style.cssText = 'position:fixed;right:16px;bottom:16px;z-index:10000;display:flex;gap:6px;padding:6px;'
    + 'background:#fff;color:#333;border:1px solid #ccc;border-radius:6px;box-shadow:0 2px 8px #0003;font:13px sans-serif';
  document.body.append(box);
  if (!r?.projects) return box.append('VimR MR: ' + (r?.error || 'host не ответил'));
  // only review projects (Space P sessions with Review in the name)
  const projects = r.projects.filter(p => p.includes('Review'));
  if (!projects.length) return box.append('VimR MR: нет проектов с Review в имени (Space P)');
  const sel = document.createElement('select');
  for (const p of projects) sel.add(new Option(p));
  // last choice for this GitLab project; one no longer listed leaves the first
  const key = 'vimr-mr:' + mr[1];
  sel.value = localStorage.getItem(key);
  if (!sel.value) sel.selectedIndex = 0;
  const btn = document.createElement('button');
  btn.textContent = 'Открыть в VimR';
  btn.onclick = () => {
    localStorage.setItem(key, sel.value);
    btn.disabled = true;
    chrome.runtime.sendMessage({ cmd: 'open', project: sel.value, url: location.origin + mr[0] }, r => {
      btn.disabled = false;
      if (!r?.ok) alert('VimR MR: ' + (r?.error || 'host не ответил'));
    });
  };
  box.append(sel, btn);
});
