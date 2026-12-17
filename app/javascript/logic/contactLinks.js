// Contact links, put together in the browser. Pages never carry the email address or the WhatsApp number whole
// (see PagesHelper): the address comes reversed, in two parts; the number reversed. Plain scrapers that read a
// page's code find neither.
//
// Email: <a data-email-user data-email-domain> becomes a mailto: link; with data-email-show, its text becomes the
// address too. WhatsApp: [data-whatsapp] becomes the wa.me link: a link's href, or a button's data-target (read by
// the navigate action on click).
const reversed = (text) => text.split('').reverse().join('');

export const ContactLinks = {
  init() {
    document.querySelectorAll('a[data-email-user][data-email-domain]').forEach((link) => {
      const address = `${reversed(link.dataset.emailUser)}@${reversed(link.dataset.emailDomain)}`;
      link.href = `mailto:${address}`;
      if (link.dataset.emailShow === 'true') {
        const text = link.querySelector('.js-email-text') || link;
        text.textContent = address;
      }
    });

    document.querySelectorAll('[data-whatsapp]').forEach((el) => {
      const url = `https://wa.me/${reversed(el.dataset.whatsapp)}`;
      if (el.tagName === 'A') {
        el.href = url;
      } else {
        el.dataset.target = url;
      }
    });
  }
};
