// Case studies on wide screens (post.css, .post-side-index): the overview card's actions and contents again, in a
// box beside the content that stays in view as the reader scrolls, with the current section highlighted. It shows
// once the overview card has scrolled away, so the index never sits twice side by side. It takes over from the
// floating section buttons there; narrower screens keep those (the margin is too small for the box).
// Runs before ButtonManager, so the copied action buttons get their press handlers too.
const WIDE = '(min-width: 1440px)';
// As the floating section buttons (buttons.js): a heading this close to the top of the window is the current section
const TOP_OFFSET = 150;
const FADE_CLASSES = ['fade-up', 'fade-in', 'fade-left', 'fade-right'];

export const SideIndex = {
  init() {
    const overview = document.querySelector('.post-overview');
    const contents = overview && overview.querySelector('.post-contents');
    if (!contents) return;

    const label = overview.querySelector('.post-overview-label');
    const nav = document.createElement('nav');
    nav.className = 'post-side-index';
    if (label) nav.setAttribute('aria-label', label.textContent.trim());

    const box = document.createElement('div');
    box.className = 'post-side-index-box is-hidden';

    const actions = overview.querySelector('.post-overview-actions');
    if (actions && actions.children.length > 0) {
      const copy = actions.cloneNode(true);
      copy.className = 'post-side-index-actions';
      box.appendChild(copy);
    }
    if (label) {
      const heading = document.createElement('p');
      heading.className = 'post-overview-label';
      heading.textContent = label.textContent;
      heading.setAttribute('aria-hidden', 'true');
      box.appendChild(heading);
    }
    const list = contents.cloneNode(true);
    box.appendChild(list);

    // A copy: no repeated ids, and nothing waiting on an entrance animation
    box.querySelectorAll('[id]').forEach((el) => el.removeAttribute('id'));
    box.querySelectorAll(FADE_CLASSES.map((c) => `.${c}`).join(',')).forEach((el) => el.classList.remove(...FADE_CLASSES));

    nav.appendChild(box);
    overview.parentElement.appendChild(nav);

    this.followOverview(overview, box);
    this.followSections(list, box);
  },

  // Shown only once the overview card (with the same index) has scrolled up past the header: not while it's in view,
  // and not on a short window where it still sits below the fold at the top of the page
  followOverview(overview, box) {
    const header = parseInt(getComputedStyle(document.documentElement).getPropertyValue('--header-height'), 10) || 64;
    const observer = new IntersectionObserver(([entry]) => {
      const passed = !entry.isIntersecting && entry.boundingClientRect.bottom <= header;
      box.classList.toggle('is-hidden', !passed);
    }, { rootMargin: `-${header}px 0px 0px 0px` });
    observer.observe(overview);
  },

  followSections(list, box) {
    const sections = Array.from(list.querySelectorAll('.post-contents-link'))
      .map((link) => ({ link, el: document.getElementById(decodeURIComponent(link.hash.slice(1))) }))
      .filter(({ el }) => el);
    if (sections.length === 0) return;

    const wide = window.matchMedia(WIDE);
    let current = null;

    // On a short window the box scrolls inside: keep the current item in it
    const keepInView = (link) => {
      if (box.scrollHeight <= box.clientHeight) return;
      const top = link.offsetTop;
      const bottom = top + link.offsetHeight;
      if (top < box.scrollTop) box.scrollTop = top - 8;
      else if (bottom > box.scrollTop + box.clientHeight) box.scrollTop = bottom - box.clientHeight + 8;
    };

    const update = () => {
      if (!wide.matches) return;
      let index = -1;
      sections.forEach(({ el }, i) => {
        if (el.getBoundingClientRect().top <= TOP_OFFSET) index = i;
      });
      // A last section too short to reach the top still counts once the page can't scroll further
      const atEnd = window.innerHeight + window.scrollY >= document.documentElement.scrollHeight - 2;
      if (atEnd) index = sections.length - 1;

      const next = index >= 0 ? sections[index].link : null;
      if (next === current) return;
      if (current) {
        current.classList.remove('is-current');
        current.removeAttribute('aria-current');
      }
      if (next) {
        next.classList.add('is-current');
        next.setAttribute('aria-current', 'location');
        keepInView(next);
      }
      current = next;
    };

    let pending = false;
    const schedule = () => {
      if (pending) return;
      pending = true;
      requestAnimationFrame(() => {
        pending = false;
        update();
      });
    };
    window.addEventListener('scroll', schedule, { passive: true });
    // Images loading above the reader move the sections without a scroll: follow the page's height too
    new ResizeObserver(schedule).observe(document.body);
    wide.addEventListener('change', update);
    update();
  }
};
