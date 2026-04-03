const settings = ['enabled', 'sneakMode', 'sneakLines', 'animate'];

// Load settings
chrome.storage.local.get(settings, (res) => {
  document.getElementById('enabled').checked = res.enabled ?? false;
  document.getElementById('sneakMode').checked = res.sneakMode ?? false;
  document.getElementById('animate').checked = res.animate ?? true;
  document.getElementById('sneakLines').value = res.sneakLines ?? 2;
});

// Save settings on change
settings.forEach(id => {
  const el = document.getElementById(id);
  el.addEventListener('change', () => {
    const val = el.type === 'checkbox' ? el.checked : parseInt(el.value, 10);
    chrome.storage.local.set({ [id]: val });
  });
});
