// The homepage's capabilities, on phones. On desktop they stand still, wrapped, all in view (CSS alone). On phones
// they become two rows (.is-live): each can be swiped or dragged either way, looping without end, and both drift
// slowly left to right, with the hero's flow, once the visitor starts scrolling, so the headline is read first.
//
// A tap without swiping stops the drift until the next tap; a swipe glides to a stop, then the drift picks up again
// a moment later. With reduced motion (or no .motion-ok) the rows never drift on their own, but they still swipe.
const PHONES = '(max-width: 720px)';
const SPEED = 10;            // drift, in px per second
const RESUME_AFTER = 2500;   // ms after a swipe or key before the drift starts again
const TAP_SLOP = 6;          // px a press may move and still count as a tap
const KEY_STEP = 120;        // px per arrow key

// One row: its position, and the swipe or glide under way
class Row {
  constructor(window) {
    this.window = window;
    this.track = window.querySelector('.tag-marquee-track');
    this.list = window.querySelector('.tag-marquee-list');
    this.pos = 0;
    this.velocity = 0;
    this.pressed = null;
    this.resumeAt = 0;
  }

  // One copy's width (its tags and the gap after them): the distance after which the row repeats. If it changes
  // (the web font arriving, a rotated phone), the position scales with it, so the row keeps its place in the loop.
  measure() {
    const previous = this.width;
    this.width = this.list.getBoundingClientRect().width || 1;
    if (previous) this.pos *= this.width / previous;
    this.wrap();
  }

  // Keep the position within one copy, so the loop never runs out in either direction
  wrap() {
    this.pos = ((this.pos % this.width) + this.width) % this.width - this.width;
  }

  render() {
    this.wrap();
    this.track.style.transform = `translate3d(${this.pos}px, 0, 0)`;
  }
}

class Marquee {
  constructor(root) {
    this.root = root;
    this.rows = [...root.querySelectorAll('.tag-marquee-window')].map((w) => new Row(w));
    this.motion = document.documentElement.classList.contains('motion-ok') &&
      !window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    this.drifting = window.scrollY > 0;
    this.stopped = false;     // a tap stopped it
    this.focused = false;
    this.live = false;

    window.addEventListener('scroll', () => { this.drifting = true; }, { once: true, passive: true });
    new ResizeObserver(() => this.rows.forEach((row) => row.measure())).observe(root);
    document.fonts?.ready.then(() => this.rows.forEach((row) => row.measure()));
    this.rows.forEach((row) => this.bindPointer(row));
    this.bindWheelAndKeys();
    root.addEventListener('focusin', () => { this.focused = root.matches(':focus-visible'); });
    root.addEventListener('focusout', () => { this.focused = false; });

    const phones = window.matchMedia(PHONES);
    phones.addEventListener('change', (e) => this.setLive(e.matches));
    this.setLive(phones.matches);
  }

  // Phones get the rows; wider screens the still list
  setLive(live) {
    if (live === this.live) return;
    this.live = live;
    this.root.classList.toggle('is-live', live);
    if (live) {
      this.root.setAttribute('tabindex', '0');
      this.rows.forEach((row) => { row.measure(); row.pos = -row.width; row.render(); });
      this.last = performance.now();
      requestAnimationFrame((now) => this.frame(now));
    } else {
      this.root.removeAttribute('tabindex');
      this.rows.forEach((row) => { row.track.style.transform = ''; });
    }
  }

  frame(now) {
    if (!this.live) return;
    const dt = Math.min((now - this.last) / 1000, 0.1);
    this.last = now;
    const drift = this.motion && this.drifting && !this.stopped && !this.focused;

    this.rows.forEach((row) => {
      if (row.pressed) return;
      if (Math.abs(row.velocity) > 1) {
        row.pos += row.velocity * dt;              // gliding after a swipe
        row.velocity *= Math.pow(0.04, dt);        // slows to a stop in about a second
      } else if (drift && now >= row.resumeAt) {
        row.pos += SPEED * dt;                     // the drift, left to right
      }
      row.render();
    });
    requestAnimationFrame((t) => this.frame(t));
  }

  bindPointer(row) {
    const win = row.window;
    win.addEventListener('pointerdown', (e) => {
      if (!this.live || (e.pointerType === 'mouse' && e.button !== 0)) return;
      row.pressed = { id: e.pointerId, startX: e.clientX, lastX: e.clientX, lastTime: e.timeStamp, moved: false };
      row.velocity = 0;
      win.setPointerCapture(e.pointerId);
    });

    win.addEventListener('pointermove', (e) => {
      const press = row.pressed;
      if (!press || press.id !== e.pointerId) return;
      const dx = e.clientX - press.lastX;
      const dt = Math.max(e.timeStamp - press.lastTime, 1) / 1000;
      if (!press.moved && Math.abs(e.clientX - press.startX) > TAP_SLOP) {
        press.moved = true;
        win.classList.add('is-dragging');
      }
      if (press.moved) {
        row.pos += dx;
        row.velocity = dx / dt;
        row.render();
      }
      press.lastX = e.clientX;
      press.lastTime = e.timeStamp;
    });

    const release = (e) => {
      const press = row.pressed;
      if (!press || press.id !== e.pointerId) return;
      row.pressed = null;
      win.classList.remove('is-dragging');
      if (press.moved) {
        // A swipe: glide on from the last speed, unless the finger had stopped before letting go
        const still = e.timeStamp - press.lastTime > 80;
        row.velocity = still || !this.motion ? 0 : Math.max(-2500, Math.min(2500, row.velocity));
        row.resumeAt = performance.now() + RESUME_AFTER;
      } else if (e.type === 'pointerup') {
        this.toggle();                             // a tap: stop, or start again
      }
    };
    win.addEventListener('pointerup', release);
    win.addEventListener('pointercancel', release);
  }

  bindWheelAndKeys() {
    // A sideways trackpad scroll moves the row under it; an up-and-down one still scrolls the page
    this.rows.forEach((row) => {
      row.window.addEventListener('wheel', (e) => {
        if (!this.live || Math.abs(e.deltaX) <= Math.abs(e.deltaY)) return;
        e.preventDefault();
        row.pos -= e.deltaX;
        row.velocity = 0;
        row.resumeAt = performance.now() + RESUME_AFTER;
      }, { passive: false });
    });

    this.root.addEventListener('keydown', (e) => {
      if (!this.live) return;
      if (e.key === 'ArrowLeft' || e.key === 'ArrowRight') {
        e.preventDefault();
        this.rows.forEach((row) => {
          row.pos += e.key === 'ArrowRight' ? KEY_STEP : -KEY_STEP;
          row.resumeAt = performance.now() + RESUME_AFTER;
        });
      } else if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault();
        this.toggle();
      }
    });
  }

  toggle() {
    this.stopped = !this.stopped;
    this.root.classList.toggle('is-paused', this.stopped);
  }
}

export const TagMarquee = {
  init() {
    document.querySelectorAll('.js-tag-marquee').forEach((root) => new Marquee(root));
  }
};
