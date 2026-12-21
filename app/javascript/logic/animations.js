import { Elements } from 'logic/uiElements';

export const Animations = {
  restart(el, className) {
    if (!el) return;
    el.classList.remove(className);
    void el.offsetWidth;
    el.classList.add(className);
  },

  highlightSummaryCoinContainer() {
      this.restart(Elements.summaryCoinContainer, 'highlight');
  },

  fadeUpdate(element, newHTML) {
    return new Promise((resolve) => {
      if (!element) return resolve();

      element.classList.add('hidden');

      const handler = (e) => {
        if (e.target !== element) return;

        element.innerHTML = newHTML;

        void element.offsetWidth;

        element.classList.remove('hidden');

        element.removeEventListener('transitionend', handler);
        resolve();
      };

      const style = window.getComputedStyle(element);
      if (style.transitionDuration === '0s' || style.opacity === '0') {
        element.innerHTML = newHTML;
        element.classList.remove('hidden');
        return resolve();
      }

      element.addEventListener('transitionend', handler);
    });
  },

  get coinStaticSrc() { return document.body.dataset.iconCoinGold; },
  get coinSpinSrc() { return document.body.dataset.iconCoinSpin; },
  get coinIdleSrc() { return document.body.dataset.iconCoinIdle; },
  coinGifDuration: 3000,

  playIdleCoinSpin(idleEl, spinEl, onComplete) {
    spinEl.src = '';
    spinEl.style.opacity = '1';
    spinEl.src = this.coinSpinSrc;
    idleEl.style.opacity = '0';

    setTimeout(() => {
      idleEl.src = this.coinIdleSrc;
      idleEl.style.opacity = '1';
      spinEl.style.opacity = '0';
      if (onComplete) onComplete();
    }, this.coinGifDuration);
  },
  
  playCoinSpin(el, onComplete) {
    if (!el) return;

    el.src = ''; 
    void el.offsetWidth;
    el.src = this.coinSpinSrc;

    setTimeout(() => {
      el.src = this.coinStaticSrc;
      if (onComplete) onComplete();
    }, this.coinGifDuration);
  },
};