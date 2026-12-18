// Contact links, put together in the browser. Pages never carry the email address or the WhatsApp number whole
// (see PagesHelper): the address comes reversed, in two parts; the number reversed. Plain scrapers that read a
// page's code find neither.
//
// Email: [data-email-user][data-email-domain] becomes a mailto: link; with data-email-show, its text becomes the
// address too. WhatsApp: [data-whatsapp] becomes the wa.me link. Either way, on a link it's the href; on a button,
// its data-target (read by the navigate action on click).
const reversed = (text) => text.split('').reverse().join('');

// A link gets the address as its href; a button, as the data-target its navigate action opens
const setTarget = (el, url) => {
  if (el.tagName === 'A') {
    el.href = url;
  } else {
    el.dataset.target = url;
  }
};

export const ContactLinks = {
  init() {
    document.querySelectorAll('[data-email-user][data-email-domain]').forEach((el) => {
      const address = `${reversed(el.dataset.emailUser)}@${reversed(el.dataset.emailDomain)}`;
      setTarget(el, `mailto:${address}`);
      if (el.dataset.emailShow === 'true') {
        const text = el.querySelector('.js-email-text') || el;
        text.textContent = address;
      }
    });

    document.querySelectorAll('[data-whatsapp]').forEach((el) => {
      setTarget(el, `https://wa.me/${reversed(el.dataset.whatsapp)}`);
    });
  }
};
