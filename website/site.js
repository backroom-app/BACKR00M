(function () {
  var header = document.querySelector('.site-header');
  if (header) {
    var heroIcon = document.querySelector('.hero-icon');
    var heroActions = document.querySelector('.hero .action-row');
    var still = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var fly = function (from, to, done) {
      if (still) { done(); return; }
      var a = from.getBoundingClientRect();
      var b = to.getBoundingClientRect ? to.getBoundingClientRect() : to;
      var clone = from.cloneNode(true);
      clone.classList.remove('is-flown');
      clone.classList.add('fly-clone');
      clone.style.left = a.left + 'px';
      clone.style.top = a.top + 'px';
      clone.style.width = a.width + 'px';
      clone.style.height = a.height + 'px';
      document.body.appendChild(clone);
      var move = 'translate(' + (b.left - a.left) + 'px,' + (b.top - a.top) + 'px) scale(' + (b.width / a.width) + ',' + (b.height / a.height) + ')';
      clone.animate([{ transform: 'none' }, { transform: move }], { duration: 320, easing: 'cubic-bezier(0.2, 0.8, 0.2, 1)' }).onfinish = function () {
        clone.remove();
        done();
      };
    };
    var link = function (from, to, cls) {
      var inBar = false;
      return function (wantBar) {
        if (wantBar === inBar) { return; }
        inBar = wantBar;
        if (wantBar) {
          header.classList.add('no-motion', cls);
          var end = to.getBoundingClientRect();
          header.classList.remove(cls);
          void header.offsetWidth;
          header.classList.remove('no-motion');
          header.classList.add(cls);
          to.style.visibility = 'hidden';
          from.classList.add('is-flown');
          fly(from, end, function () { if (inBar) { to.style.visibility = ''; } });
        } else {
          to.style.visibility = 'hidden';
          fly(to, from, function () {
            if (!inBar) { from.classList.remove('is-flown'); header.classList.remove(cls); }
            to.style.visibility = '';
          });
        }
      };
    };
    var setIcon = heroIcon ? link(heroIcon, header.querySelector('.wordmark-icon'), 'show-icon') : null;
    var setActions = heroActions ? link(heroActions, header.querySelector('.nav-actions'), 'show-actions') : null;
    var sync = function () {
      header.classList.toggle('is-scrolled', window.scrollY > 0);
      var bar = header.querySelector('.site-header-row').getBoundingClientRect().bottom;
      if (setIcon) { setIcon(heroIcon.getBoundingClientRect().top < bar); } else { header.classList.toggle('show-icon', window.scrollY > 0); }
      if (setActions) { setActions(heroActions.getBoundingClientRect().top < bar); } else { header.classList.toggle('show-actions', window.scrollY > 0); }
    };
    window.addEventListener('scroll', sync, { passive: true });
    window.addEventListener('resize', sync);
    sync();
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

  var carousel = document.querySelector('.carousel');
  if (carousel) {
    var track = carousel.querySelector('.carousel-track');
    var slides = Array.prototype.slice.call(track.querySelectorAll('.slide'));
    var dotsBox = carousel.querySelector('.carousel-dots');
    var current = 0;
    var dots = slides.map(function (slide, i) {
      var dot = document.createElement('button');
      dot.type = 'button';
      dot.setAttribute('role', 'tab');
      dot.setAttribute('aria-label', 'Slide ' + (i + 1));
      dot.addEventListener('click', function () { go(i); });
      dotsBox.appendChild(dot);
      return dot;
    });
    var go = function (i) {
      var n = (i + slides.length) % slides.length;
      var slide = slides[n];
      var from = track.scrollLeft;
      var to = slide.offsetLeft - (track.clientWidth - slide.clientWidth) / 2;
      var start = performance.now();
      track.style.scrollSnapType = 'none';
      var step = function (now) {
        var t = Math.min(1, (now - start) / 220);
        track.scrollLeft = from + (to - from) * (1 - Math.pow(1 - t, 3));
        if (t < 1) { requestAnimationFrame(step); } else { track.style.scrollSnapType = ''; }
      };
      requestAnimationFrame(step);
    };
    var mark = function (n) {
      current = n;
      slides.forEach(function (slide, i) {
        var on = i === n;
        slide.classList.toggle('is-active', on);
        dots[i].setAttribute('aria-selected', on ? 'true' : 'false');
        var video = slide.querySelector('video');
        if (video) { if (on) { video.play(); } else { video.pause(); } }
      });
    };
    var nearest = function () {
      var mid = track.scrollLeft + track.clientWidth / 2;
      var best = 0;
      slides.forEach(function (slide, i) {
        var d = Math.abs(slide.offsetLeft + slide.clientWidth / 2 - mid);
        var b = Math.abs(slides[best].offsetLeft + slides[best].clientWidth / 2 - mid);
        if (d < b) { best = i; }
      });
      if (best !== current || !slides[best].classList.contains('is-active')) { mark(best); }
    };
    track.addEventListener('scroll', nearest, { passive: true });
    carousel.querySelector('.carousel-prev').addEventListener('click', function () { go(current - 1); });
    carousel.querySelector('.carousel-next').addEventListener('click', function () { go(current + 1); });
    nearest();
  }
})();
