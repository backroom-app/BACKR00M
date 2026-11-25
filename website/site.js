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
    var settleTo = function (to) {
      var from = window.scrollY;
      var start = performance.now();
      var step = function (now) {
        if (settling !== step) { return; }
        var t = Math.min(1, (now - start) / 650);
        var e = t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
        window.scrollTo(0, from + (to - from) * e);
        if (t < 1) { requestAnimationFrame(step); } else { settling = null; }
      };
      settling = step;
      requestAnimationFrame(step);
    };
    var gesture = null;
    var lastSize = 0;
    var prevSize = 0;
    window.addEventListener('wheel', function (event) {
      var size = Math.abs(event.deltaX) + Math.abs(event.deltaY);
      var rising = size > lastSize && lastSize > prevSize;
      prevSize = lastSize;
      lastSize = size;
      if (!gesture || (!settling && gesture.axis && rising)) { gesture = { x: 0, y: 0, axis: null, acted: false, quiet: null }; }
      var g = gesture;
      clearTimeout(g.quiet);
      g.quiet = setTimeout(function () { if (gesture === g) { gesture = null; } }, 140);
      g.x += event.deltaX;
      g.y += event.deltaY;
      if (!g.axis && Math.abs(g.x) + Math.abs(g.y) > 10) { g.axis = Math.abs(g.y) > Math.abs(g.x) * 1.5 ? 'y' : 'x'; }
      if (g.axis === 'x') { return; }
      var stop = screensStop();
      var y = window.scrollY;
      var down = g.y > 0;
      var inZone = down ? y < stop - 2 : y <= stop + 2 && y > 0;
      if (g.acted || settling) { event.preventDefault(); return; }
      if (!inZone) { return; }
      event.preventDefault();
      if (g.axis === 'y') {
        g.acted = true;
        settleTo(down ? stop : 0);
      }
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
      var step = Math.abs(dx) > 20 || (fast && Math.abs(dx) > 8) ? (dx < 0 ? 1 : -1) : 0;
      clampTo(drag.from + step);
      drag = null;
    };
    track.addEventListener('pointerup', release);
    track.addEventListener('pointercancel', release);
    var wheel = { quiet: null, moved: 0, done: false, last: 0, prev: 0, base: 0 };
    track.addEventListener('wheel', function (event) {
      if (Math.abs(event.deltaX) <= Math.abs(event.deltaY)) { return; }
      event.preventDefault();
      var size = Math.abs(event.deltaX);
      var rising = size > wheel.last && wheel.last > wheel.prev;
      if (wheel.done && (rising || size > wheel.last * 1.5 + 4)) { wheel.done = false; wheel.moved = 0; }
      wheel.prev = wheel.last;
      wheel.last = size;
      clearTimeout(wheel.quiet);
      wheel.quiet = setTimeout(function () {
        wheel.done = false;
        wheel.moved = 0;
        wheel.last = 0;
        wheel.prev = 0;
      }, 90);
      if (wheel.done) { return; }
      if (wheel.moved === 0) { wheel.base = current; }
      wheel.moved += event.deltaX;
      if (Math.abs(wheel.moved) > 8) {
        wheel.done = true;
        clampTo(wheel.base + (wheel.moved > 0 ? 1 : -1));
      }
    }, { passive: false });
    track.querySelectorAll('img').forEach(function (img) { img.draggable = false; });
    var auto = null;
    var hovering = false;
    var restartAuto = function () {
      clearInterval(auto);
      auto = setInterval(function () {
        if (!hovering && !document.hidden && carousel.getBoundingClientRect().bottom > 0 && carousel.getBoundingClientRect().top < window.innerHeight) { go(current + 1); }
      }, 10000);
    };
    carousel.addEventListener('pointerenter', function (event) { if (event.pointerType === 'mouse') { hovering = true; } });
    carousel.addEventListener('pointerleave', function () { hovering = false; restartAuto(); });
    ['pointerdown', 'wheel', 'click'].forEach(function (type) { carousel.addEventListener(type, restartAuto, { passive: true }); });
    restartAuto();
    carousel.querySelector('.carousel-prev').addEventListener('click', function () { go(current - 1); });
    carousel.querySelector('.carousel-next').addEventListener('click', function () { go(current + 1); });
    nearest();
  }
})();
