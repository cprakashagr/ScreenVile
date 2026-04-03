import { describe, it, expect, vi, beforeEach } from 'vitest';
import { JSDOM } from 'jsdom';

describe('PrivacyBrowser Core Logic', () => {
  let dom;
  let document;

  beforeEach(() => {
    dom = new JSDOM('<!DOCTYPE html><html><body><div id="test">Hello World</div></body></html>');
    document = dom.window.document;
    global.document = document;
    global.window = dom.window;
    global.NodeFilter = dom.window.NodeFilter;
    global.setInterval = vi.fn();
    global.clearInterval = vi.fn();
  });

  it('should prepare text for obfuscation', () => {
    const node = document.getElementById('test').firstChild;
    const MASK_CHAR = '█';
    const targetText = MASK_CHAR.repeat(node.textContent.length);
    
    expect(targetText.length).toBe(11);
    expect(targetText).toBe('███████████');
  });

  it('should maintain original text in a data structure (simulated)', () => {
    const node = document.getElementById('test').firstChild;
    const nodeData = new Map();
    nodeData.set(node, { original: node.textContent, status: 'visible' });

    expect(nodeData.get(node).original).toBe('Hello World');
  });
});
