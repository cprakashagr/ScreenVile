// scripts/content.js

let config = {
  enabled: false,
  sneakMode: false,
  sneakLines: 2,
  animate: true
};

const CHARS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*()_+';
const MASK_CHAR = '█';

const nodeData = new WeakMap();
const revealedNodes = new Set();
const allManagedNodes = new Set(); // Track all text nodes we've touched

/**
 * Optimized Scramble animation engine
 */
function scramble(textNode, targetText, instant = false) {
  const data = nodeData.get(textNode);
  if (!data) return;

  if (textNode.textContent === targetText) {
    if (data.timer) {
      clearInterval(data.timer);
      data.timer = null;
    }
    return;
  }

  if (instant || !config.animate) {
    if (data.timer) clearInterval(data.timer);
    textNode.textContent = targetText;
    data.timer = null;
    return;
  }

  if (data.timer) clearInterval(data.timer);

  const steps = 3; // Fewer steps for faster response
  let currentStep = 0;

  data.timer = setInterval(() => {
    if (currentStep >= steps) {
      textNode.textContent = targetText;
      clearInterval(data.timer);
      data.timer = null;
      return;
    }

    let scrambled = '';
    const len = targetText.length;
    for (let i = 0; i < len; i++) {
      const char = targetText[i];
      if (char === ' ' || char === '\n' || char === '\t') {
        scrambled += char;
      } else {
        scrambled += CHARS[Math.floor(Math.random() * CHARS.length)];
      }
    }
    textNode.textContent = scrambled;
    currentStep++;
  }, 40); // Fast interval
}

function obfuscateNode(node, forceInstant = false) {
  if (!nodeData.has(node)) {
    nodeData.set(node, { original: node.textContent, status: 'visible', timer: null });
  }
  const data = nodeData.get(node);
  allManagedNodes.add(node);

  if (data.status === 'obfuscated' && !forceInstant) return;

  const mask = MASK_CHAR.repeat(data.original.length);
  data.status = 'obfuscated';
  revealedNodes.delete(node);
  scramble(node, mask, forceInstant);
}

function revealNode(node) {
  const data = nodeData.get(node);
  if (!data || data.status === 'visible') return;

  data.status = 'visible';
  revealedNodes.add(node);
  scramble(node, data.original);
}

/**
 * DOM Observer
 */
function processNewNodes(root) {
  const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, null, false);
  let node;
  while (node = walker.nextNode()) {
    const parent = node.parentElement;
    if (!parent) continue;
    const tag = parent.tagName;
    if (tag === 'SCRIPT' || tag === 'STYLE' || tag === 'NOSCRIPT') continue;
    if (node.textContent.trim().length === 0) continue;
    
    obfuscateNode(node, true);
  }
}

const observer = new MutationObserver((mutations) => {
  if (!config.enabled) return;
  for (const mutation of mutations) {
    for (const node of mutation.addedNodes) {
      processNewNodes(node);
    }
  }
});

/**
 * Optimized Sneak Mode Logic
 */
let isProcessing = false;

function handleMouseMove(e) {
  if (!config.enabled || isProcessing) return;

  isProcessing = true;
  requestAnimationFrame(() => {
    updateRevealZone(e.clientX, e.clientY);
    isProcessing = false;
  });
}

function updateRevealZone(x, y) {
  const nodesToReveal = new Set();
  
  if (config.sneakMode) {
    const el = document.elementFromPoint(x, y);
    if (el) {
      const style = window.getComputedStyle(el);
      const lineHeight = parseInt(style.lineHeight) || parseInt(style.fontSize) * 1.2 || 20;
      const halfRange = (config.sneakLines + 0.5) * lineHeight;
      const minY = y - halfRange;
      const maxY = y + halfRange;

      // Only check managed nodes that are potentially in view
      for (const node of allManagedNodes) {
        // Simple vertical check first for speed
        const range = document.createRange();
        range.selectNodeContents(node);
        const rect = range.getBoundingClientRect();

        if (rect.bottom > minY && rect.top < maxY) {
          nodesToReveal.add(node);
          revealNode(node);
        }
      }
    }
  }

  // Always check for nodes that should be re-obfuscated
  for (const node of revealedNodes) {
    if (!nodesToReveal.has(node)) {
      obfuscateNode(node);
    }
  }
}

/**
 * Settings Sync
 */
chrome.storage.local.get(['enabled', 'sneakMode', 'sneakLines', 'animate'], (res) => {
  config = { ...config, ...res };
  if (config.enabled) {
    processNewNodes(document.body);
  }
});

chrome.storage.onChanged.addListener((changes) => {
  for (let key in changes) {
    config[key] = changes[key].newValue;
  }

  if (config.enabled) {
    processNewNodes(document.body);
  } else {
    for (const node of allManagedNodes) {
      revealNode(node);
    }
    revealedNodes.clear();
  }
});

document.addEventListener('mousemove', handleMouseMove);
observer.observe(document.body, { childList: true, subtree: true });
if (config.enabled) processNewNodes(document.body);
