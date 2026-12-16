import { buttonActions } from 'logic/actions';
import { setupImageLightbox } from 'logic/lightbox';

export const ButtonManager = {
  init() {
    this.setupButtons();
    this.setupAnimatedButtons();
    this.setupScrollToTop();
    this.setupSectionNav();
    setupImageLightbox();
  },

  setupButtons() {
    const buttons = document.querySelectorAll('.js-button');

    buttons.forEach((button) => {
      button.addEventListener('pointerdown', () => {
        if (button.disabled) return;
        this.executeAction(button);
      });
    });
  },

  setupAnimatedButtons() {
    const buttons = document.querySelectorAll('.js-animated-button');

    buttons.forEach((button) => {
      const handlePressStart = () => {
        if (button.disabled) return;
        button.classList.remove('highlight')
        button.style.setProperty('transition', 'none');
        button.classList.add('pressed');

        const handlePressEnd = () => {
          button.style.setProperty('transition', 'var(--btn-transition)');
          button.classList.remove('pressed');
          window.removeEventListener('pointerup', handlePressEnd);
          window.removeEventListener('pointercancel', handlePressEnd);

          this.executeAction(button);
        };

        window.addEventListener('pointerup', handlePressEnd);
        window.addEventListener('pointercancel', handlePressEnd);
      };

      button.addEventListener('pointerdown', handlePressStart);
    });
  },

  setupScrollToTop() {
    const btn = document.querySelector('.js-return-to-top');
    if (!btn) return;

    window.addEventListener('scroll', () => {
      requestAnimationFrame(() => {
        btn.classList.toggle('hidden', window.scrollY <= 600);
      });
    }, { passive: true });

    btn.addEventListener('click', () => {
      window.scrollTo({ top: 0, behavior: 'smooth' });
    });
  },

  setupSectionNav() {
    // The page title (a case study's h1) starts the sequence, so the first section can go back up to it.
    const headings = Array.from(document.querySelectorAll('.post-section .post-heading.title, .post-section .post-heading[id]'));
    if (headings.length === 0) return;

    const firstLine = (el) => (el.innerText || el.textContent).split('\n')[0].trim();
    const sections = headings.map((el) => ({ id: el.id, title: firstLine(el), el }));

    const prevBtn = document.querySelector('.js-prev-section');
    const nextBtn = document.querySelector('.js-next-section');
    if (!prevBtn || !nextBtn) return;

    const TOP_OFFSET = 150;
    const HEADER_OFFSET = 60;
    const HIDE_TRANSITION_MS = 300;
    const endMarker = document.querySelector('.post-references-section');
    let currentIndex = -1;
    let pastThreshold = false;

    const setButtonVisible = (btn, visible) => {
      if (visible) {
        clearTimeout(btn._hideTimeout);
        if (btn.style.display === 'none') btn.style.display = '';
        requestAnimationFrame(() => btn.classList.remove('hidden'));
      } else {
        if (btn.classList.contains('hidden')) return;
        btn.classList.add('hidden');
        btn._hideTimeout = setTimeout(() => {
          if (btn.classList.contains('hidden')) btn.style.display = 'none';
        }, HIDE_TRANSITION_MS);
      }
    };

    const scrollToSection = (el) => {
      const top = el.getBoundingClientRect().top + window.scrollY - HEADER_OFFSET;
      window.scrollTo({ top, behavior: 'smooth' });
    };

    const updateCurrentIndex = () => {
      let index = -1;
      sections.forEach((section, i) => {
        if (section.el.getBoundingClientRect().top <= TOP_OFFSET) index = i;
      });
      if (endMarker && endMarker.getBoundingClientRect().top <= TOP_OFFSET) {
        index = sections.length;
      }
      currentIndex = index;
    };

    const updateButtons = () => {
      const prevSection = sections[currentIndex - 1];
      const nextSection = sections[currentIndex + 1];

      prevBtn.querySelector('.js-section-nav-title').textContent = prevSection ? prevSection.title : '';
      nextBtn.querySelector('.js-section-nav-title').textContent = nextSection ? nextSection.title : '';

      setButtonVisible(prevBtn, pastThreshold && !!prevSection);
      setButtonVisible(nextBtn, pastThreshold && !!nextSection);
    };

    window.addEventListener('scroll', () => {
      requestAnimationFrame(() => {
        pastThreshold = window.scrollY > 600;
        updateCurrentIndex();
        updateButtons();
      });
    }, { passive: true });

    prevBtn.addEventListener('click', () => {
      const target = sections[currentIndex - 1];
      if (target) scrollToSection(target.el);
    });

    nextBtn.addEventListener('click', () => {
      const target = sections[currentIndex + 1];
      if (target) scrollToSection(target.el);
    });
  },

  executeAction(button) {
    const actionType = button.dataset.action;
    const action = buttonActions[actionType];

    if (typeof action === 'function') {
      action(button);
    } else if (actionType) {
      console.warn(`No action found for type "${actionType}"`);
    }
  }
};