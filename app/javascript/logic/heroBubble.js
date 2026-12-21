import { trackEvent } from 'logic/utils';

// The homepage hero's speech bubble (home.hero.bubble, then home.hero.bubble_lines). The bubble always fits its text.
// When the page opens it pops in small from its tail, and grows as the greeting types in. A click on the photo or the
// bubble erases the line, the bubble shrinking with it, and types the next, in order, looping back to the greeting
// after the last. When a line wraps to a second line (or back), the bubble's height eases instead of snapping; a
// two-line bubble is still shorter than the photo beside it, so nothing else on the page moves. Pressing the photo or
// the bubble shrinks both a little, like the project cards.
//
// Without motion (the system setting, or a page opened in the background: no .motion-ok), lines swap in whole. Mouse
// and touch only, like the site's buttons. Screen readers read the greeting from the page; the extra lines aren't
// announced.
const TYPE_MS = 40;
const ERASE_MS = 18;
const EASE_MS = 150;

const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

export const HeroBubble = {
  init() {
    const greeting = document.querySelector('.js-hero-greeting');
    const bubble = greeting && greeting.querySelector('.js-hero-bubble');
    const container = bubble && bubble.closest('.home-hero-bubble-container');
    if (!container) return;

    let extra = [];
    try {
      extra = JSON.parse(greeting.dataset.lines || '[]');
    } catch (_) {
      extra = [];
    }
    const lines = [bubble.textContent.trim(), ...extra.filter(Boolean)];
    const motion = document.documentElement.classList.contains('motion-ok');
    let index = 0;
    let run = 0; // each new line cancels the one before it
    let easing = null;

    // The bubble's text. With motion, a change of height (a line wrapping, or unwrapping) eases from the old height
    // to the new one; then the bubble goes back to fitting its text.
    const setText = (text) => {
      if (!motion) {
        bubble.textContent = text;
        return;
      }
      const before = bubble.offsetHeight;
      bubble.textContent = text;
      if (easing) return; // already easing: it settles on the text's own height when it ends
      const after = bubble.offsetHeight;
      if (after === before) return;
      bubble.style.height = `${before}px`;
      void bubble.offsetHeight; // the old height is where the ease starts from
      bubble.classList.add('is-easing');
      bubble.style.height = `${after}px`;
      easing = setTimeout(() => {
        easing = null;
        bubble.classList.remove('is-easing');
        bubble.style.height = '';
      }, EASE_MS);
    };

    const type = async (text, id) => {
      for (let i = 1; i <= text.length; i += 1) {
        if (id !== run) return false;
        setText(text.slice(0, i));
        if (i < text.length) await wait(TYPE_MS);
      }
      return id === run;
    };

    const erase = async (id) => {
      let text = bubble.textContent;
      while (text.length > 0) {
        if (id !== run) return false;
        text = text.slice(0, -1);
        setText(text);
        if (text.length > 0) await wait(ERASE_MS);
      }
      return id === run;
    };

    const show = async (text) => {
      run += 1;
      const id = run;
      if (!motion) {
        setText(text);
        return;
      }
      if (await erase(id)) await type(text, id);
    };

    greeting.classList.add('is-interactive');
    greeting.addEventListener('click', () => {
      index = (index + 1) % lines.length;
      trackEvent('heroBubbleClick');
      show(lines[index]);
    });

    // Pressed: a class rather than :active, which phones don't reliably show on something that isn't a link
    const release = () => greeting.classList.remove('is-pressed');
    greeting.addEventListener('pointerdown', () => greeting.classList.add('is-pressed'));
    ['pointerup', 'pointercancel', 'pointerleave'].forEach((name) => greeting.addEventListener(name, release));

    // The greeting: the bubble pops in empty (home.css) and grows as it types in
    if (motion) {
      run += 1;
      const id = run;
      bubble.textContent = '';
      container.classList.add('is-ready');
      type(lines[0], id);
    } else {
      container.classList.add('is-ready');
    }
  }
};
