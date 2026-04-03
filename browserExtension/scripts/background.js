chrome.runtime.onInstalled.addListener(() => {
  chrome.storage.local.set({
    enabled: false,
    sneakMode: false,
    sneakLines: 2
  });
});
