(function () {
  var header = document.querySelector('.site-header');
  if (header) {
    var row = header.querySelector('.site-header-row');
    var heroActions = document.querySelector('.hero .action-row');
    var queued = false;
    var sync = function () {
      queued = false;
      var inBar = heroActions ? heroActions.getBoundingClientRect().top < row.getBoundingClientRect().bottom + 28 : window.scrollY > 0;
      header.classList.toggle('is-scrolled', inBar);
      header.classList.toggle('show-icon', inBar);
      header.classList.toggle('show-actions', inBar);
      document.documentElement.classList.toggle('in-bar', inBar);
    };
    var onScroll = function () {
      if (!queued) { queued = true; requestAnimationFrame(sync); }
    };
    window.addEventListener('scroll', onScroll, { passive: true });
    window.addEventListener('resize', onScroll);
    sync();
  }

  var screens = document.querySelector('.hero .carousel');
  if (screens) {
    var screensStop = function () {
      var r = screens.getBoundingClientRect();
      return Math.max(0, Math.round(window.scrollY + r.top + r.height / 2 - (window.innerHeight + 72) / 2));
    };
    var settling = null;
    var setY = function (y) { window.scrollTo(0, y); };
    var settleTo = function (to) {
      var from = window.scrollY;
      var start = performance.now();
      var span = 160 + Math.abs(to - from) * 0.6;
      var step = function (now) {
        if (settling !== step) { return; }
        var t = Math.min(1, (now - start) / Math.min(360, span));
        var e = 1 - Math.pow(1 - t, 4);
        setY(from + (to - from) * e);
        if (t < 1) { requestAnimationFrame(step); } else { settling = null; }
      };
      settling = step;
      requestAnimationFrame(step);
    };
    var gesture = null;
    var lastSize = 0;
    var prevSize = 0;
    var release = function (g) {
      if (g.released) { return; }
      g.released = true;
      if (!g.tracking) { return; }
      var y = window.scrollY;
      var stop = screensStop();
      if (y > 0 && y < stop) { settleTo(g.dir > 0 ? stop : 0); }
    };
    window.addEventListener('wheel', function (event) {
      var size = Math.abs(event.deltaX) + Math.abs(event.deltaY);
      var rising = size > lastSize && lastSize > prevSize;
      var lastSizeBefore = lastSize;
      prevSize = lastSize;
      lastSize = size;
      var flipped = gesture && gesture.released && gesture.dir && event.deltaY * gesture.dir < -0.5;
      var surged = size > lastSizeBefore * 1.4 + 3;
      if (!gesture || (gesture.released && (rising || flipped || surged))) {
        gesture = { x: 0, y: 0, axis: null, tracking: false, released: false, dir: 0, peak: 0, decay: 0, quiet: null };
      }
      var g = gesture;
      clearTimeout(g.quiet);
      g.quiet = setTimeout(function () { release(g); if (gesture === g) { gesture = null; } }, 60);
      g.x += event.deltaX;
      g.y += event.deltaY;
      if (!g.axis && Math.abs(g.x) + Math.abs(g.y) > 4) { g.axis = Math.abs(g.y) > Math.abs(g.x) * 1.5 ? 'y' : 'x'; }
      if (g.axis === 'x') { return; }
      if (g.released) { if (g.tracking) { event.preventDefault(); } return; }
      var stop = screensStop();
      var y = window.scrollY;
      var d = event.deltaY;
      if (!g.tracking && d < 0 && y > stop + 1 && y + d <= stop) {
        event.preventDefault();
        settling = null;
        setY(stop);
        g.tracking = true;
        g.released = true;
        return;
      }
      var inZone = (y > 0 && y < stop) || (y <= 0 && d > 0) || (y >= stop - 1 && y <= stop + 1 && d < 0);
      if (!g.tracking && !inZone) { return; }
      event.preventDefault();
      g.tracking = true;
      settling = null;
      if (Math.abs(d) > 0.5) { g.dir = d > 0 ? 1 : -1; }
      setY(Math.max(0, Math.min(stop, y + d * 1.6)));
      g.peak = Math.max(g.peak, size);
      g.decay = size < g.peak * 0.6 && size <= prevSize ? g.decay + 1 : 0;
      if (g.decay >= 2) { release(g); }
    }, { passive: false });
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
        if (t < 1 && moving === step) { requestAnimationFrame(step); } else if (moving === step) { moving = null; track.style.scrollSnapType = ''; }
      };
      moving = step;
      track.style.scrollSnapType = 'none';
      requestAnimationFrame(step);
    };
    var mark = function (n) {
      var changed = current !== n;
      current = n;
      slides.forEach(function (slide, i) {
        var on = i === n;
        slide.classList.toggle('is-active', on);
        dots[i].setAttribute('aria-selected', on ? 'true' : 'false');
        var video = slide.querySelector('video');
        if (video) { if (on) { video.play(); } else { video.pause(); } }
        if (!on) { dots[i].classList.remove('is-timing'); }
      });
      if (changed && restartAuto) { restartAuto(); }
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
    track.querySelectorAll('img').forEach(function (img) { img.draggable = false; });
    var auto = null;
    var restartAuto = function () {
      clearTimeout(auto);
      var dot = dots[current];
      dot.classList.remove('is-timing');
      void dot.offsetWidth;
      dot.classList.add('is-timing');
      auto = setTimeout(function () {
        var seen = !document.hidden && carousel.getBoundingClientRect().bottom > 0 && carousel.getBoundingClientRect().top < window.innerHeight;
        if (seen) { go(current + 1); } else { restartAuto(); }
      }, 6000);
    };
    ['pointerdown', 'wheel', 'touchstart'].forEach(function (type) { carousel.addEventListener(type, function () { moving = null; track.style.scrollSnapType = ''; restartAuto(); }, { passive: true }); });
    restartAuto();
    carousel.querySelector('.carousel-prev').addEventListener('click', function () { go(current - 1); });
    carousel.querySelector('.carousel-next').addEventListener('click', function () { go(current + 1); });
    nearest();
  }
})();
