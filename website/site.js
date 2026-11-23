(function () {
  var header = document.querySelector('.site-header');
  if (!header) { return; }
  var motion = window.matchMedia('(prefers-reduced-motion: reduce)');
  var queued = false;
  var lastP = -1;
  var settleTimer = 0;

  function progressFor(y) {
    if (motion.matches) { return y >= 40 ? 1 : 0; }
    return Math.min(Math.max(y / 120, 0), 1);
  }

  function update() {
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
  }

  function request() {
    if (!queued) {
      queued = true;
      window.requestAnimationFrame(update);
    }
  }

  window.addEventListener('scroll', request, { passive: true });
  window.addEventListener('resize', request);
  if (motion.addEventListener) {
    motion.addEventListener('change', request);
  } else {
    motion.addListener(request);
  }
  update();
})();
