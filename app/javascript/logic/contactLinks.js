// Contact links, put together only when someone clicks them. Pages never carry the email address or the WhatsApp
// number whole (see PagesHelper): the address comes reversed, in two parts; the number reversed. And nothing puts
// them together when the page loads: a link gets its mailto: or wa.me address at the moment it's pressed with a
// mouse, a finger or a pen. Scrapers that read a page's code find neither, and nor do bots that run a browser
// without clicking. Like the site's other buttons, they don't respond to the keyboard: Enter on one does nothing.
//
// Email: [data-email-user][data-email-domain] becomes a mailto: link. With data-email-reveal, the click that opens
// the mail app also shows the address in place of the link's label, for anyone without a mail app to copy it.
// WhatsApp: [data-whatsapp] becomes the wa.me link (its own target, a new tab, opens it).
const SELECTOR = '[data-email-user][data-email-domain], [data-whatsapp]';
const reversed = (text) => text.split('').reverse().join('');

const addressOf = (el) => `${reversed(el.dataset.emailUser)}@${reversed(el.dataset.emailDomain)}`;

// The link's real address, set just before the browser follows it
const arm = (el) => {
  el.href = el.dataset.whatsapp ? `https://wa.me/${reversed(el.dataset.whatsapp)}` : `mailto:${addressOf(el)}`;
};

export const ContactLinks = {
  init() {
    // A press comes before the click, a middle click or the context menu's "copy link"
    document.addEventListener('pointerdown', (e) => {
      const el = e.target.closest(SELECTOR);
      if (el) arm(el);
    }, true);

    // A click: the browser follows the link after this, to the address set here. A click that no press started
    // (Enter on the keyboard, or a script's el.click(): its detail is 0) does nothing.
    document.addEventListener('click', (e) => {
      const el = e.target.closest(SELECTOR);
      if (!el) return;
      if (e.detail === 0) {
        e.preventDefault();
        return;
      }
      arm(el);
      if (el.dataset.emailReveal === 'true') {
        const text = el.querySelector('.js-email-text') || el;
        text.textContent = addressOf(el);
      }
    }, true);
  }
};
