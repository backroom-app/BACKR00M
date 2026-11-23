(function () {
  var header = document.querySelector('.site-header');
  if (header) {
    var motion = window.matchMedia('(prefers-reduced-motion: reduce)');
    var queued = false;
    var lastP = -1;
    var settleTimer = 0;

    var progressFor = function (y) {
      if (motion.matches) { return y >= 40 ? 1 : 0; }
      return Math.min(Math.max(y / 120, 0), 1);
    };

    var update = function () {
      queued = false;
      var y = window.scrollY || window.pageYOffset || 0;
      var p = progressFor(y);
      if (p === lastP) { return; }
      var atRest = p === 0 || p === 1;
      var settle = atRest && lastP !== -1 && !motion.matches;
      clearTimeout(settleTimer);
      header.classList.toggle('settle', settle);
      header.style.setProperty('--p', String(p));
      lastP = p;
      if (settle) {
        settleTimer = setTimeout(function () {
          header.classList.remove('settle');
        }, 300);
      }
    };

    var request = function () {
      if (!queued) {
        queued = true;
        window.requestAnimationFrame(update);
      }
    };

    window.addEventListener('scroll', request, { passive: true });
    window.addEventListener('resize', request);
    if (motion.addEventListener) {
      motion.addEventListener('change', request);
    } else {
      motion.addListener(request);
    }
    update();
  }

  var tabs = Array.prototype.slice.call(document.querySelectorAll('[role="tab"]'));
  var panel = document.querySelector('[role="tabpanel"]');
  if (tabs.length && panel) {
    var text = panel.querySelector('p');

    var select = function (tab, moveFocus) {
      tabs.forEach(function (item) {
        var on = item === tab;
        item.setAttribute('aria-selected', on ? 'true' : 'false');
        item.tabIndex = on ? 0 : -1;
      });
      panel.setAttribute('aria-labelledby', tab.id);
      if (text) { text.textContent = tab.getAttribute('data-description'); }
      if (moveFocus) { tab.focus(); }
    };

    tabs.forEach(function (tab) {
      tab.addEventListener('click', function () { select(tab, false); });
      tab.addEventListener('keydown', function (event) {
        var index = tabs.indexOf(tab);
        var next = -1;
        if (event.key === 'ArrowRight') { next = (index + 1) % tabs.length; }
        if (event.key === 'ArrowLeft') { next = (index - 1 + tabs.length) % tabs.length; }
        if (event.key === 'Home') { next = 0; }
        if (event.key === 'End') { next = tabs.length - 1; }
        if (next >= 0) {
          event.preventDefault();
          select(tabs[next], true);
        }
      });
    });
  }
})();
