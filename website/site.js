(function () {
  var header = document.querySelector('.site-header');
  if (header) {
    var heroIcon = document.querySelector('.hero-icon');
    var heroActions = document.querySelector('.hero .action-row');
    var still = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var row = header.querySelector('.site-header-row');
    var iconSlot = header.querySelector('.wordmark-icon');
    var actionSlot = header.querySelector('.nav-actions');
    var box = function (el) { return el.getBoundingClientRect(); };
    var mix = function (a, b, p) { return a + (b - a) * p; };
    var pair = function (hero, bar) {
      var clone = hero.cloneNode(true);
      clone.classList.add('fly-clone');
      clone.style.left = '0px';
      clone.style.top = '0px';
      clone.hidden = true;
      document.body.appendChild(clone);
      var span = hero.querySelector('span');
      return { hero: hero, bar: bar, clone: clone, label: clone.querySelector('span'), labelWidth: span ? span.getBoundingClientRect().width : 0 };
    };
    var pairs = [];
    if (heroIcon) {
      header.classList.add('scrubbed');
      pairs.push(pair(heroIcon, iconSlot));
      Array.prototype.slice.call(heroActions.querySelectorAll('.action-pill')).forEach(function (pill, i) {
        pairs.push(pair(pill, actionSlot.querySelectorAll('.action-pill')[i]));
      });
    }
    var progress = function (el) {
      if (still) { return box(el).top < box(row).bottom ? 1 : 0; }
      var p = (box(row).bottom + 56 - box(el).top) / 56;
      return Math.max(0, Math.min(1, p));
    };
    var place = function (item, p) {
      var e = p * p * (3 - 2 * p);
      item.hero.style.visibility = p > 0 ? 'hidden' : '';
      item.bar.style.visibility = p < 1 ? 'hidden' : '';
      item.clone.hidden = p <= 0 || p >= 1;
      if (item.clone.hidden) { return; }
      var f = item.hero.getBoundingClientRect();
      var g = item.bar.getBoundingClientRect();
      var w = mix(f.width, g.width, e);
      var h = mix(f.height, g.height, e);
      var k = h / f.height;
      item.clone.style.width = (w / k) + 'px';
      item.clone.style.height = f.height + 'px';
      item.clone.style.transform = 'translate(' + mix(f.left, g.left, e) + 'px,' + mix(f.top, g.top, e) + 'px) scale(' + k + ')';
      if (item.label) {
        item.label.style.opacity = Math.max(0, 1 - e * 2.5);
        item.label.style.maxWidth = (item.labelWidth * (1 - e)) + 'px';
        item.clone.style.gap = (6 * (1 - e)) + 'px';
      }
    };
    var sync = function () {
      header.classList.toggle('is-scrolled', window.scrollY > 0);
      if (!pairs.length) {
        header.classList.toggle('show-icon', window.scrollY > 0);
        header.classList.toggle('show-actions', window.scrollY > 0);
        return;
      }
      var pi = progress(heroIcon);
      var pa = progress(heroActions);
      var scrolled = window.scrollY > 0;
      iconSlot.style.width = (32 * pi) + 'px';
      iconSlot.style.marginRight = (-10 * (1 - pi)) + 'px';
      row.style.paddingLeft = scrolled ? (20 - 12 * pi) + 'px' : '';
      row.style.paddingRight = scrolled ? (20 - 12 * pa) + 'px' : '';
      iconSlot.style.opacity = 1;
      actionSlot.style.width = (72 * pa) + 'px';
      actionSlot.style.marginLeft = (16 * pa) + 'px';
      actionSlot.style.opacity = 1;
      actionSlot.style.visibility = 'visible';
      header.classList.toggle('show-actions', pa >= 0.5);
      place(pairs[0], pi);
      for (var i = 1; i < pairs.length; i++) { place(pairs[i], pa); }
    };
    var settling = null;
    var settle = function () {
      if (!pairs.length || still) { return; }
      var barBottom = box(row).bottom;
      var targets = [heroActions, heroIcon];
      for (var i = 0; i < targets.length; i++) {
        var p = progress(targets[i]);
        if (p > 0 && p < 1) {
          var top = box(targets[i]).top;
          var by = p >= 0.5 ? top - barBottom : top - barBottom - 56;
          var from = window.scrollY;
          var start = performance.now();
          var step = function (now) {
            if (settling !== step) { return; }
            var t = Math.min(1, (now - start) / 180);
            window.scrollTo(0, from + by * (1 - Math.pow(1 - t, 3)));
            if (t < 1) { requestAnimationFrame(step); } else { settling = null; }
          };
          settling = step;
          requestAnimationFrame(step);
          return;
        }
      }
    };
    var idle = null;
    var touching = false;
    var later = function () {
      clearTimeout(idle);
      idle = setTimeout(function () { if (!touching) { settle(); } }, 110);
    };
    window.addEventListener('wheel', function () { settling = null; }, { passive: true });
    window.addEventListener('touchstart', function () { settling = null; touching = true; }, { passive: true });
    window.addEventListener('touchend', function () { touching = false; later(); }, { passive: true });
    window.addEventListener('scroll', function () { if (!settling) { later(); } }, { passive: true });
    var queued = false;
    var onScroll = function () {
      if (queued) { return; }
      queued = true;
      requestAnimationFrame(function () { queued = false; sync(); });
    };
    window.addEventListener('scroll', onScroll, { passive: true });
    window.addEventListener('resize', onScroll);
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

  var stage = document.querySelector('.stage');
  if (stage && 'IntersectionObserver' in window) {
    new IntersectionObserver(function (entries) {
      stage.classList.toggle('is-offscreen', !entries[0].isIntersecting);
    }).observe(stage);
  }

  var carousel = document.querySelector('.carousel');
  if (carousel) {
    var track = carousel.querySelector('.carousel-track');
    var slides = Array.prototype.slice.call(track.querySelectorAll('.slide'));
    var dotsBox = carousel.querySelector('.carousel-dots');
    var current = 0;
    var moving = null;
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
      var step = function (now) {
        if (moving !== step) { return; }
        var t = Math.min(1, (now - start) / 220);
        track.scrollLeft = from + (to - from) * (1 - Math.pow(1 - t, 3));
        if (t < 1 && moving === step) { requestAnimationFrame(step); }
      };
      moving = step;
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
    var clampTo = function (i) { go(Math.max(0, Math.min(slides.length - 1, i))); };
    var drag = null;
    track.addEventListener('pointerdown', function (event) {
      moving = null;
      drag = { x: event.clientX, left: track.scrollLeft, from: current, time: event.timeStamp, moved: false };
      track.setPointerCapture(event.pointerId);
    });
    track.addEventListener('pointermove', function (event) {
      if (!drag) { return; }
      var dx = event.clientX - drag.x;
      if (Math.abs(dx) > 4) { drag.moved = true; }
      track.scrollLeft = drag.left - dx;
    });
    var release = function (event) {
      if (!drag) { return; }
      var dx = event.clientX - drag.x;
      var fast = Math.abs(dx) / Math.max(1, event.timeStamp - drag.time) > 0.3;
      var step = Math.abs(dx) > 40 || (fast && Math.abs(dx) > 10) ? (dx < 0 ? 1 : -1) : 0;
      clampTo(drag.from + step);
      drag = null;
    };
    track.addEventListener('pointerup', release);
    track.addEventListener('pointercancel', release);
    var wheelLock = null;
    var wheelSum = 0;
    track.addEventListener('wheel', function (event) {
      if (Math.abs(event.deltaX) <= Math.abs(event.deltaY)) { return; }
      event.preventDefault();
      if (wheelLock) {
        clearTimeout(wheelLock);
        wheelLock = setTimeout(function () { wheelLock = null; }, 140);
        return;
      }
      wheelSum += event.deltaX;
      if (Math.abs(wheelSum) > 24) {
        clampTo(current + (wheelSum > 0 ? 1 : -1));
        wheelSum = 0;
        wheelLock = setTimeout(function () { wheelLock = null; }, 140);
      }
    }, { passive: false });
    track.querySelectorAll('img').forEach(function (img) { img.draggable = false; });
    carousel.querySelector('.carousel-prev').addEventListener('click', function () { go(current - 1); });
    carousel.querySelector('.carousel-next').addEventListener('click', function () { go(current + 1); });
    nearest();
  }
})();
