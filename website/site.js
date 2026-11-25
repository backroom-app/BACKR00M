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

  if (document.body.classList.contains('snap-page')) {
    var stops = function () {
      var max = document.documentElement.scrollHeight - window.innerHeight;
      var list = [0];
      var carouselBox = document.querySelector('.carousel');
      if (carouselBox) {
        var r = carouselBox.getBoundingClientRect();
        list.push(window.scrollY + r.top + r.height / 2 - (window.innerHeight + 72) / 2);
      }
      document.querySelectorAll('main > section:not(.hero)').forEach(function (section) {
        list.push(window.scrollY + section.getBoundingClientRect().top - 72);
      });
      list.push(max);
      return list.map(function (y) { return Math.max(0, Math.min(max, Math.round(y))); })
        .sort(function (a, b) { return a - b; })
        .filter(function (y, i, all) { return i === 0 || y - all[i - 1] > 40; });
    };
    var gliding = null;
    var glide = function (to) {
      var from = window.scrollY;
      if (Math.abs(to - from) < 2) { return; }
      var start = performance.now();
      var span = Math.min(700, 300 + Math.abs(to - from) * 0.6);
      var step = function (now) {
        if (gliding !== step) { return; }
        var t = Math.min(1, (now - start) / span);
        var e = 1 - Math.pow(1 - t, 3);
        window.scrollTo(0, from + (to - from) * e);
        if (t < 1) { requestAnimationFrame(step); } else { gliding = null; }
      };
      gliding = step;
      requestAnimationFrame(step);
    };
    var touchIdle = null;
    var touching = false;
    var settle = function () {
      if (touching || gliding) { return; }
      var y = window.scrollY;
      var list = stops();
      var best = list.reduce(function (a, b) { return Math.abs(b - y) < Math.abs(a - y) ? b : a; });
      glide(best);
    };
    window.addEventListener('touchstart', function () { touching = true; gliding = null; }, { passive: true });
    window.addEventListener('wheel', function () { gliding = null; }, { passive: true });
    window.addEventListener('touchend', function () { touching = false; }, { passive: true });
    window.addEventListener('scroll', function () {
      if (gliding) { return; }
      clearTimeout(touchIdle);
      touchIdle = setTimeout(settle, 180);
    }, { passive: true });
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
