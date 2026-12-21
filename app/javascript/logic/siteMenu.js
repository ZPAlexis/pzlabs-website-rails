// The header's menu on phones: the button opens the links and LinkedIn as a dropdown below the bar.
// On desktop the menu's contents sit inline in the bar and the button is hidden, so none of this applies.
export const SiteMenu = {
  init() {
    this.menu = document.querySelector('.js-site-menu');
    this.toggle = document.querySelector('.js-site-menu-toggle');
    if (!this.menu || !this.toggle) return;

    this.toggle.addEventListener('click', (e) => {
      e.stopPropagation();
      this.setOpen(!this.isOpen());
    });

    // Choosing a link (Contact jumps within the homepage) closes the menu.
    this.menu.addEventListener('click', (e) => {
      if (e.target.closest('a')) this.setOpen(false);
    });

    document.addEventListener('click', (e) => {
      if (this.isOpen() && !e.target.closest('.js-site-header')) this.setOpen(false);
    });

    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape' && this.isOpen()) {
        this.setOpen(false);
        this.toggle.focus();
      }
    });

    // Back on a wide window, the dropdown has no meaning: reset it.
    window.matchMedia('(max-width: 720px)').addEventListener('change', (e) => {
      if (!e.matches) this.setOpen(false);
    });
  },

  isOpen() {
    return this.toggle.getAttribute('aria-expanded') === 'true';
  },

  setOpen(open) {
    this.toggle.setAttribute('aria-expanded', String(open));
    this.menu.classList.toggle('is-open', open);
  }
};
