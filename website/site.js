(function () {
  var header = document.querySelector('.site-header');
  if (header) {
    var heroIcon = document.querySelector('.hero-icon');
    var heroActions = document.querySelector('.hero .action-row');
    var still = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var box = function (el) { return el.getBoundingClientRect(); };
    var fly = function (source, getFrom, getTo, done) {
      var base = box(source);
      var clone = source.cloneNode(true);
      clone.classList.remove('is-flown');
      clone.classList.add('fly-clone');
      clone.style.left = '0px';
      clone.style.top = '0px';
      clone.style.width = base.width + 'px';
      clone.style.height = base.height + 'px';
      document.body.appendChild(clone);
      var label = clone.querySelector('span');
      var start = performance.now();
      var live = true;
      var frame = function (now) {
        if (!live) { return; }
        var t = Math.min(1, (now - start) / 340);
        var e = 1 - Math.pow(1 - t, 3);
        var f = getFrom();
        var g = getTo();
        var x = f.left + (g.left - f.left) * e;
        var y = f.top + (g.top - f.top) * e;
        var w = f.width + (g.width - f.width) * e;
        var h = f.height + (g.height - f.height) * e;
        var k = h / base.height;
        clone.style.width = (w / k) + 'px';
        clone.style.transform = 'translate(' + x + 'px,' + y + 'px) scale(' + k + ')';
        if (label) { label.style.opacity = Math.max(0, 1 - (base.width > g.width ? e : 1 - e) * 2); }
        if (t < 1) { requestAnimationFrame(frame); } else { clone.remove(); done(); }
      };
      frame(start);
      return function () { live = false; clone.remove(); };
    };
    var link = function (hero, bar, cls) {
      var inBar = false;
      var cancel = null;
      return function (wantBar) {
        if (wantBar === inBar) { return; }
        inBar = wantBar;
        if (cancel) { cancel(); cancel = null; }
        if (still) {
          header.classList.toggle(cls, wantBar);
          hero.classList.toggle('is-flown', wantBar);
          return;
        }
        bar.style.visibility = 'hidden';
        if (wantBar) {
          header.classList.add(cls);
          hero.classList.add('is-flown');
          cancel = fly(hero, function () { return box(hero); }, function () { return box(bar); }, function () {
            cancel = null;
            bar.style.visibility = '';
          });
        } else {
          var from = box(bar);
          header.classList.remove(cls);
          cancel = fly(hero, function () { return from; }, function () { return box(hero); }, function () {
            cancel = null;
            hero.classList.remove('is-flown');
            bar.style.visibility = '';
          });
        }
      };
    };
    var setIcon = heroIcon ? link(heroIcon, header.querySelector('.wordmark-icon'), 'show-icon') : null;
    var heroPills = heroActions ? Array.prototype.slice.call(heroActions.querySelectorAll('.action-pill')) : [];
    var barPills = Array.prototype.slice.call(header.querySelectorAll('.nav-actions .action-pill'));
    var pillLinks = heroPills.map(function (pill, i) { return link(pill, barPills[i], 'show-actions'); });
    var setActions = heroActions ? function (wantBar) { pillLinks.forEach(function (go) { go(wantBar); }); } : null;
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
