import { ButtonManager } from 'logic/buttons';
import { SiteMenu } from 'logic/siteMenu';
import { ContactLinks } from 'logic/contactLinks';
import { TagMarquee } from 'logic/tagMarquee';
import { SideIndex } from 'logic/sideIndex';
import { HeroBubble } from 'logic/heroBubble';
import { fetchAndDisplayMetrics } from 'logic/api';
import { trackEvent } from 'logic/utils';

const CommonInit = {
  init() {
      SideIndex.init();
      ButtonManager.init();
      SiteMenu.init();
      ContactLinks.init();
      TagMarquee.init();
      HeroBubble.init();
      this.setupLinkTracking();
      if (document.querySelector('.api-total-coins')) fetchAndDisplayMetrics();
  },

  setupLinkTracking() {
    document.addEventListener('click', (e) => {
      const link = e.target.closest('a[data-tracking]');
      if (link) trackEvent(link.dataset.tracking);
    });
  }
};

document.addEventListener('DOMContentLoaded', () => {
  CommonInit.init();
});