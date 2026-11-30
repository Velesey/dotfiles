// content scripts can't reach the native host (host.lua): relay their messages to it
chrome.runtime.onMessage.addListener((msg, _sender, reply) => {
  chrome.runtime.sendNativeMessage('vimr.mr', msg, r => reply(r || { error: chrome.runtime.lastError?.message }));
  return true; // reply comes later
});
