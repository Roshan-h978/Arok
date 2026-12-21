/* =====================================================================
   Arok Shoe Store - client-side behaviour (plain ECMAScript, no plug-ins)
   ===================================================================== */
(function () {
    "use strict";

    function $(sel, root) { return (root || document).querySelector(sel); }
    function $all(sel, root) { return Array.prototype.slice.call((root || document).querySelectorAll(sel)); }

    function storageGet(key) { try { return window.localStorage.getItem(key); } catch (e) { return null; } }
    function storageSet(key, value) { try { window.localStorage.setItem(key, value); } catch (e) { /* private mode */ } }

    var motionQuery = window.matchMedia ? window.matchMedia("(prefers-reduced-motion: reduce)") : null;
    var reduceMotion = motionQuery && motionQuery.matches;
    if (!reduceMotion) document.body.classList.add("motion-ready");

    var finePointer = window.matchMedia && window.matchMedia("(hover: hover) and (pointer: fine)").matches;
    if (!reduceMotion && finePointer) {
        $all("[data-pointer-scene]").forEach(function (scene) {
            var raf = 0, px = 0, py = 0;
            scene.addEventListener("pointermove", function (e) {
                var r = scene.getBoundingClientRect();
                px = ((e.clientX - r.left) / r.width - 0.5) * 2;
                py = ((e.clientY - r.top) / r.height - 0.5) * 2;
                if (!raf) raf = window.requestAnimationFrame(function () {
                    scene.style.setProperty("--mx", px.toFixed(3));
                    scene.style.setProperty("--my", py.toFixed(3));
                    raf = 0;
                });
            });
            scene.addEventListener("pointerleave", function () {
                scene.style.setProperty("--mx", "0");
                scene.style.setProperty("--my", "0");
            });
        });
    }

    /* ---------- Hero slideshow ----------
       Full-screen photos that wipe across the hero. The brand photo opens;
       featured pairs follow. Photos too small to look sharp full-screen are
       dropped, bright studio shots get a deeper shade (data-tone="light"),
       and the caption names and links the pair on screen. Autoplays every
       6.5s, pauses while the caption/controls are hovered or focused and when
       the tab is hidden; swipe on touch; no autoplay with reduced motion. */
    $all("[data-hero-slides]").forEach(function (hero) {
        var holder = $(".hero-slides", hero);
        var ui = $(".hero-slide-ui", hero);
        if (!holder || !ui) return;
        var caption = $(".slide-caption", ui);
        var capBrand = $("small", caption), capName = $("strong", caption), capPrice = $(".slide-price", caption);
        var countNow = $(".slide-count b", ui), countAll = $(".slide-count i", ui), bar = $(".slide-bar i", ui);
        var slides = [], current = 0, timer = null, held = false, ms = 6500, minWidth = 900;
        hero.style.setProperty("--slide-ms", ms + "ms");

        function pad(n) { return (n < 10 ? "0" : "") + n; }

        // Average brightness of a downscaled copy decides whether the slide needs extra shade
        function toneOf(img) {
            try {
                var c = document.createElement("canvas"); c.width = 24; c.height = 16;
                var x = c.getContext("2d"); x.drawImage(img, 0, 0, 24, 16);
                var d = x.getImageData(0, 0, 24, 16).data, sum = 0, edge = 0, edges = 0;
                for (var i = 0; i < d.length; i += 4) {
                    var lum = d[i] * 0.299 + d[i + 1] * 0.587 + d[i + 2] * 0.114, px = (i / 4) % 24, py = Math.floor(i / 4 / 24);
                    sum += lum;
                    if (px === 0 || px === 23 || py === 0 || py === 15) { edge += lum; edges++; }
                }
                // Near-white border all round = studio shot on a plain background.
                // Remember how far off pure white it is, so it can be lifted to white
                // and disappear completely when multiplied onto the set.
                if (edge / edges > 215) { img.style.setProperty("--lift", Math.min(1.12, 255 / (edge / edges)).toFixed(3)); return "studio"; }
                return sum / (d.length / 4) > 150 ? "light" : "dark";
            } catch (e) { return "dark"; }
        }

        // Studio shots often leave the shoe small in a sea of white. Find the
        // shoe's bounding box and frame the picture to it (object-view-box),
        // so the product fills its space. Browsers without support keep the full photo.
        function trimToProduct(img) {
            if (!("objectViewBox" in document.documentElement.style)) return;
            try {
                var W = 96, H = Math.max(1, Math.round(96 * img.naturalHeight / img.naturalWidth));
                var c = document.createElement("canvas"); c.width = W; c.height = H;
                var x = c.getContext("2d"); x.drawImage(img, 0, 0, W, H);
                var d = x.getImageData(0, 0, W, H).data, minX = W, minY = H, maxX = -1, maxY = -1;
                for (var i = 0; i < d.length; i += 4) {
                    if (d[i] * 0.299 + d[i + 1] * 0.587 + d[i + 2] * 0.114 > 222) continue;
                    var px = (i / 4) % W, py = Math.floor(i / 4 / W);
                    if (px < minX) minX = px; if (px > maxX) maxX = px;
                    if (py < minY) minY = py; if (py > maxY) maxY = py;
                }
                if (maxX < 0) return;
                var pad = 0.1, w = (maxX - minX + 1) / W, h = (maxY - minY + 1) / H;
                var l = Math.max(0, minX / W - w * pad), r = Math.max(0, 1 - (maxX + 1) / W - w * pad);
                var t = Math.max(0, minY / H - h * pad), b = Math.max(0, 1 - (maxY + 1) / H - h * pad);
                if (l + r > 0.85 || t + b > 0.85) return; // nothing sensible found
                img.style.objectViewBox = "inset(" + [t, r, b, l].map(function (v) { return (v * 100).toFixed(1) + "%"; }).join(" ") + ")";
                img.__aspect = ((1 - l - r) * img.naturalWidth) / ((1 - t - b) * img.naturalHeight);
            } catch (e) { /* keep the full photo */ }
        }

        // Fit the line drawing to the picture actually shown on this slide.
        // Positions come from layout offsets (not on-screen rects) so the
        // entrance lift and the parallax never skew the measurement.
        var geo = $(".hero-geo", holder);
        function drawGeo(restart) {
            if (!geo) return;
            var slide = slides[current], img = slide && $("img", slide.el);
            if (!img || current === 0) { geo.classList.remove("is-on", "is-drawing"); return; }
            var bw = img.offsetWidth, bh = img.offsetHeight, bx = img.offsetLeft, by = img.offsetTop;
            var tf = getComputedStyle(img).transform;
            if (tf && tf !== "none" && window.DOMMatrixReadOnly) bx += new DOMMatrixReadOnly(tf).m41;
            var aspect = img.__aspect || (img.naturalWidth / img.naturalHeight), studio = slide.tone === "studio";
            // object-fit: contain inside the box; studio shots stand on the box floor
            var cw = bw, ch = bw / aspect;
            if (ch > bh) { ch = bh; cw = bh * aspect; }
            var cx = bx + (bw - cw) / 2, cy = studio ? by + (bh - ch) : by + (bh - ch) / 2;
            var small = window.innerWidth < 640; // tighter spacing so the lines stay on a phone screen
            var m = small ? 24 : 40, gap = studio ? (small ? 8 : 18) : (small ? 8 : 16), arm = small ? 16 : 22;
            geo.style.left = (cx - m) + "px"; geo.style.top = (cy - m) + "px";
            geo.style.width = (cw + m * 2) + "px"; geo.style.height = (ch + m * 2) + "px";
            geo.setAttribute("viewBox", "0 0 " + (cw + m * 2) + " " + (ch + m * 2));
            var f = $(".geo-frame", geo);
            f.setAttribute("x", m - gap); f.setAttribute("y", m - gap);
            f.setAttribute("width", cw + gap * 2); f.setAttribute("height", ch + gap * 2);
            var o = studio ? (small ? 4 : 6) : (small ? 12 : 28), L = m - o, T = m - o, R = m + cw + o, B = m + ch + o;
            $(".geo-corners", geo).setAttribute("d",
                "M" + L + " " + (T + arm) + "V" + T + "H" + (L + arm) +
                "M" + (R - arm) + " " + T + "H" + R + "V" + (T + arm) +
                "M" + R + " " + (B - arm) + "V" + B + "H" + (R - arm) +
                "M" + (L + arm) + " " + B + "H" + L + "V" + (B - arm));
            var fl = $(".geo-floor", geo), mid = m + cw / 2, span = cw * 0.55;
            fl.setAttribute("x1", mid - span); fl.setAttribute("x2", mid + span);
            fl.setAttribute("y1", m + ch + 2); fl.setAttribute("y2", m + ch + 2);
            geo.classList.toggle("is-studio", studio);
            geo.classList.add("is-on");
            if (restart) { geo.classList.remove("is-drawing"); void geo.getBoundingClientRect(); geo.classList.add("is-drawing"); }
        }
        window.addEventListener("resize", function () { drawGeo(false); });

        function render(withCaptionFade) {
            var slide = slides[current];
            hero.setAttribute("data-tone", slide.tone || "dark");
            hero.setAttribute("data-kind", current === 0 ? "poster" : "product");
            // Studio slides are bright: the header drops its white-on-photo styling
            document.body.classList.toggle("hero-studio", slide.tone === "studio");
            window.dispatchEvent(new Event("scroll"));
            if (countNow) countNow.textContent = pad(current + 1);
            if (countAll) countAll.textContent = pad(slides.length);
            var apply = function () {
                caption.href = slide.el.getAttribute("data-url");
                capBrand.textContent = slide.el.getAttribute("data-brand");
                capName.textContent = slide.el.getAttribute("data-name");
                capPrice.textContent = slide.el.getAttribute("data-price");
                caption.setAttribute("aria-label", capName.textContent + (capPrice.textContent ? ", " + capPrice.textContent : ""));
                caption.classList.remove("is-changing");
            };
            if (withCaptionFade && !reduceMotion) { caption.classList.add("is-changing"); setTimeout(apply, 380); }
            else apply();
            drawGeo(true);
        }

        function go(dir) {
            if (slides.length < 2) return;
            var from = slides[current];
            current = (current + dir + slides.length) % slides.length;
            var to = slides[current];
            slides.forEach(function (sl) { if (sl !== from && sl !== to) sl.el.classList.remove("is-leaving", "is-active", "from-left"); });
            from.el.classList.remove("is-active");
            from.el.classList.add("is-leaving");
            to.el.classList.remove("is-leaving", "is-active");
            to.el.classList.toggle("from-left", dir < 0);
            void to.el.offsetWidth; // start the wipe from the hidden edge
            to.el.classList.add("is-active");
            setTimeout(function () {
                if (!from.el.classList.contains("is-active")) from.el.classList.remove("is-leaving", "from-left");
            }, 1300);
            render(true);
            schedule();
        }

        function schedule() {
            if (timer) { clearTimeout(timer); timer = null; }
            hero.classList.remove("is-playing");
            if (reduceMotion || slides.length < 2 || held || document.hidden) return;
            timer = setTimeout(function () { go(1); }, ms);
            if (bar) void bar.offsetWidth; // restart the progress line
            hero.classList.add("is-playing");
        }
        function hold(on) { held = on; hero.classList.toggle("is-paused", on); schedule(); }

        // Collect slides once each photo has loaded; drop broken or low-resolution ones
        var figures = $all(".hero-slide", holder), pending = figures.length;
        function settle() {
            if (--pending > 0) return;
            slides = figures.filter(function (f) { return f.__ok; }).map(function (f) { return { el: f, tone: f.__tone }; });
            figures.forEach(function (f) { if (!f.__ok) f.parentNode.removeChild(f); });
            if (!slides.length) return;
            current = 0;
            slides[0].el.classList.add("is-active");
            if (slides.length > 1) ui.hidden = false;
            render(false);
            schedule();
        }
        figures.forEach(function (f, i) {
            var img = $("img", f);
            var done = function () {
                f.__ok = !!img && img.naturalWidth > 0 && (i === 0 || img.naturalWidth >= minWidth);
                if (f.__ok) {
                    f.__tone = i === 0 ? "dark" : toneOf(img);
                    if (f.__tone === "light") f.__tone = "dark"; // photos sit on their own darkened backdrop
                    f.classList.toggle("is-studio", f.__tone === "studio");
                    f.classList.toggle("is-photo", f.__tone !== "studio");
                    f.classList.toggle("is-poster", i === 0);
                    // The blurred backdrop is the same picture, so the colours always match
                    if (f.__tone !== "studio") f.style.setProperty("--bg", 'url("' + (img.currentSrc || img.src).replace(/"/g, "%22") + '")');
                    else trimToProduct(img);
                    // Wide pictures are sized by width, tall ones by height, so the frame always hugs the picture
                    var shape = img.__aspect || img.naturalWidth / img.naturalHeight;
                    f.classList.toggle("is-wide", shape > 1.15);
                }
                settle();
            };
            if (!img) { f.__ok = false; settle(); return; }
            if (img.complete) done();
            else { img.addEventListener("load", done); img.addEventListener("error", done); }
        });

        var next = $("[data-slide-next]", ui), prev = $("[data-slide-prev]", ui);
        if (next) next.addEventListener("click", function () { go(1); });
        if (prev) prev.addEventListener("click", function () { go(-1); });
        ui.addEventListener("mouseenter", function () { hold(true); });
        ui.addEventListener("mouseleave", function () { hold(false); });
        ui.addEventListener("focusin", function () { hold(true); });
        ui.addEventListener("focusout", function (e) { if (!ui.contains(e.relatedTarget)) hold(false); });
        document.addEventListener("visibilitychange", schedule);

        // Touch swipe anywhere on the photo (not on links or buttons)
        var startX = null, startY = null;
        hero.addEventListener("touchstart", function (e) {
            if (e.target.closest("a, button")) { startX = null; return; }
            startX = e.touches[0].clientX; startY = e.touches[0].clientY;
        }, { passive: true });
        hero.addEventListener("touchend", function (e) {
            if (startX === null) return;
            var dx = e.changedTouches[0].clientX - startX, dy = e.changedTouches[0].clientY - startY;
            startX = null;
            if (Math.abs(dx) > 50 && Math.abs(dx) > Math.abs(dy) * 1.5) go(dx < 0 ? 1 : -1);
        });
    });

    /* ---------- Password strength meter (register) ---------- */
    $all("[data-pw-meter]").forEach(function (meter) {
        var input = document.getElementById(meter.getAttribute("data-pw-meter"));
        var label = $(".pw-label", meter);
        if (!input) return;
        var words = ["", "Weak", "Fair", "Good", "Strong"];
        function score(v) {
            if (!v) return 0;
            var s = 0;
            if (v.length >= 8) s++;
            if (/[A-Za-z]/.test(v) && /\d/.test(v)) s++;
            if (/[A-Z]/.test(v) && /[a-z]/.test(v)) s++;
            if (/[^A-Za-z0-9]/.test(v) || v.length >= 12) s++;
            return Math.max(1, s);
        }
        function update() {
            var s = score(input.value);
            meter.setAttribute("data-score", s);
            if (label) label.textContent = words[s];
        }
        input.addEventListener("input", update);
        update();
    });

    /* ---------- Password visibility controls ---------- */
    $all("[data-password-toggle]").forEach(function (toggle) {
        var input = document.getElementById(toggle.getAttribute("data-target"));
        if (!input) return;
        toggle.addEventListener("click", function () {
            var show = input.type === "password";
            input.type = show ? "text" : "password";
            toggle.setAttribute("aria-pressed", show ? "true" : "false");
            toggle.setAttribute("aria-label", (show ? "Hide" : "Show") + " password");
            toggle.textContent = show ? "Hide" : "Show";
        });
    });

    /* ---------- Slide-out menu ---------- */
    var menuBtn = $("#menuBtn");
    function setDrawer(open) {
        document.body.classList.toggle("drawer-open", open);
        if (menuBtn) menuBtn.setAttribute("aria-expanded", open ? "true" : "false");
        if (open) { var first = $("#drawer a, #drawer button"); if (first) first.focus(); }
    }
    if (menuBtn) menuBtn.addEventListener("click", function () { setDrawer(true); });
    var closeBtn = $("#drawerClose");
    if (closeBtn) closeBtn.addEventListener("click", function () { setDrawer(false); if (menuBtn) menuBtn.focus(); });
    var overlay = $("#drawerOverlay");
    if (overlay) overlay.addEventListener("click", function () { setDrawer(false); });
    document.addEventListener("keydown", function (e) { if (e.key === "Escape") setDrawer(false); });

    /* ---------- Sound effects toggle (off by default) ---------- */
    var soundToggle = $("#soundToggle");
    var soundOn = storageGet("arok-sound") === "on";
    if (soundToggle) {
        soundToggle.checked = soundOn;
        soundToggle.addEventListener("change", function () {
            soundOn = soundToggle.checked;
            storageSet("arok-sound", soundOn ? "on" : "off");
        });
    }

    /* ---------- Toast messages ---------- */
    var toast = $("#toast");
    if (toast) {
        var hide = function () { toast.classList.add("hide"); setTimeout(function () { toast.style.display = "none"; }, 300); };
        var close = $(".toast-close", toast);
        if (close) close.addEventListener("click", hide);
        setTimeout(hide, 4500);
        if (toast.getAttribute("data-sound") === "cart" && soundOn) {
            var audio = $("#cartSound");
            if (audio && audio.play) { var p = audio.play(); if (p && p.catch) p.catch(function () { }); }
        }
    }

    /* ---------- Loading bar while the next page loads ---------- */
    var bar = $("#progressBar");
    window.addEventListener("beforeunload", function () { if (bar) bar.classList.add("loading"); });
    window.addEventListener("pageshow", function () { if (bar) bar.classList.remove("loading"); });

    /* ---------- Product gallery (main image + thumbnails) ---------- */
    var mainImg = $("#galleryMain");
    $all(".thumb").forEach(function (btn) {
        btn.addEventListener("click", function () {
            if (!mainImg) return;
            $all(".thumb").forEach(function (t) { t.classList.remove("active"); });
            btn.classList.add("active");
            mainImg.classList.add("fade");
            setTimeout(function () { mainImg.src = btn.getAttribute("data-src"); mainImg.classList.remove("fade"); }, 150);
        });
    });

    /* ---------- Quantity stepper (- / +) ---------- */
    $all(".stepper").forEach(function (stepper) {
        var input = $("input", stepper);
        $all("button", stepper).forEach(function (b) {
            b.addEventListener("click", function () {
                var min = parseInt(input.getAttribute("min") || "1", 10);
                var max = parseInt(input.getAttribute("max") || "10", 10);
                var v = parseInt(input.value || "1", 10) + parseInt(b.getAttribute("data-step"), 10);
                input.value = Math.max(min, Math.min(max, isNaN(v) ? min : v));
            });
        });
    });

    /* ---------- Checkout: show card fields only for card payment ---------- */
    var payList = $(".pay-options");
    var cardFields = $("#cardFields");
    function syncPayment() {
        if (!payList || !cardFields) return;
        var checked = $("input:checked", payList);
        cardFields.style.display = checked && checked.value === "Credit / Debit Card" ? "" : "none";
    }
    if (payList) { payList.addEventListener("change", syncPayment); syncPayment(); }

    /* ---------- Live order tracking: check the status every 15 seconds ---------- */
    var live = $("#liveTrack");
    if (live && window.fetch) {
        var url = live.getAttribute("data-url");
        var current = live.getAttribute("data-status");
        var poll = function () {
            fetch(url, { credentials: "same-origin", cache: "no-store" })
                .then(function (r) { return r.ok ? r.json() : null; })
                .then(function (data) {
                    if (data && data.status && data.status !== current) { window.location.reload(); }
                })
                .catch(function () { });
        };
        setInterval(poll, 15000);
    }

    /* ---------- Header: compact once scrolled, tucks away when scrolling down ---------- */
    var header = $(".site-header");
    var lastY = window.pageYOffset || 0, ticking = false;
    var heroImg = $(".hero-slides") || $(".hero-media");
    var heroBox = $(".hero");

    /* Scrollbar width lets the full-bleed hero use 100vw without spilling under the scrollbar */
    function setScrollbarWidth() {
        var sbw = Math.max(0, window.innerWidth - document.documentElement.clientWidth);
        document.documentElement.style.setProperty("--sbw", sbw + "px");
    }
    setScrollbarWidth();
    window.addEventListener("resize", setScrollbarWidth);

    /* Scroll buttons (hero "Explore"): smooth scroll to the target section */
    $all("[data-scroll-to]").forEach(function (btn) {
        btn.addEventListener("click", function () {
            var target = $(btn.getAttribute("data-scroll-to"));
            if (target) target.scrollIntoView({ behavior: reduceMotion ? "auto" : "smooth", block: "start" });
        });
    });

    function onScroll() {
        var y = window.pageYOffset || 0;
        if (heroBox && header) {
            // Header stays light while it sits over the photo, switches to ink once past it
            document.body.classList.toggle("header-on-hero", y < heroBox.offsetHeight - header.offsetHeight - 10 && !document.body.classList.contains("hero-studio"));
        }
        var down = y > lastY && y > 240;
        if (header) {
            header.classList.toggle("is-scrolled", y > 8);
            if (Math.abs(y - lastY) > 4) header.classList.toggle("is-hidden", down && !document.body.classList.contains("drawer-open"));
        }
        if (Math.abs(y - lastY) > 4) document.body.classList.toggle("scrolling-down", down);
        if (heroImg && heroBox && !reduceMotion) {
            // The image has 14% of spare height above the frame; never shift past it or a gap shows
            var maxShift = heroBox.offsetHeight * 0.13;
            heroImg.style.setProperty("--parallax", Math.min(y * 0.15, maxShift).toFixed(1) + "px");
        }
        lastY = y; ticking = false;
    }
    window.addEventListener("scroll", function () {
        if (!ticking) { ticking = true; window.requestAnimationFrame ? window.requestAnimationFrame(onScroll) : onScroll(); }
    }, { passive: true });
    onScroll();

    /* ---------- Scroll reveals ----------
       Elements are only hidden once JS knows it can show them again, so the
       page never ends up blank without IntersectionObserver or with reduced motion. */
    if (!reduceMotion && "IntersectionObserver" in window) {
        var io = new IntersectionObserver(function (entries) {
            entries.forEach(function (e) {
                if (e.isIntersecting) { e.target.classList.add("in"); io.unobserve(e.target); }
            });
        }, { rootMargin: "0px 0px -8% 0px", threshold: 0.12 });

        var mark = function (el, cls, delay) {
            if (el.getBoundingClientRect().top < window.innerHeight * 0.9) return; // already on screen: leave it alone
            el.classList.add(cls);
            if (delay) el.style.setProperty("--d", delay + "s");
            io.observe(el);
        };

        $all(".section-head, .page-head, .perk, .marquee, .card, .kpi, .loyalty, .quick-links, .search-bar, .footer-inner, .footer-word").forEach(function (el) { mark(el, "reveal"); });
        $all(".product-grid, .cat-grid, .h-scroll").forEach(function (grid) {
            $all(".product-img, .cat-tile, .mini-card", grid).forEach(function (el, i) { mark(el, "reveal-img", (i % 4) * 0.08); });
            $all(".product-body", grid).forEach(function (el, i) { mark(el, "reveal", 0.15 + (i % 4) * 0.08); });
        });
    }

    /* ---------- Soft fade when following an ordinary link to another page ---------- */
    document.addEventListener("click", function (e) {
        if (reduceMotion || e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
        var a = e.target.closest ? e.target.closest("a[href]") : null;
        if (!a || a.target || a.hasAttribute("download")) return;
        var href = a.getAttribute("href");
        if (!href || href.charAt(0) === "#" || href.indexOf("javascript:") === 0) return; // WebForms postback links
        if (a.origin !== window.location.origin) return;
        if (a.pathname === window.location.pathname && a.search === window.location.search && a.hash) return;
        e.preventDefault();
        document.body.classList.add("is-leaving");
        if (bar) bar.classList.add("loading");
        setTimeout(function () { window.location.href = a.href; }, 220);
    });
    window.addEventListener("pageshow", function (e) { if (e.persisted) document.body.classList.remove("is-leaving"); });

    /* ---------- Count numbers up when they first appear (KPIs, points) ---------- */
    function countUp(el) {
        var text = el.textContent, match = text.match(/[\d,]+(\.\d+)?/);
        if (!match) return;
        var target = parseFloat(match[0].replace(/,/g, "")), decimals = match[1] ? match[1].length - 1 : 0;
        if (!isFinite(target) || target === 0) return;
        var useCommas = match[0].indexOf(",") !== -1;
        var start = null, dur = 1400;
        function fmt(v) {
            var s = v.toFixed(decimals);
            if (useCommas) { var parts = s.split("."); parts[0] = parts[0].replace(/\B(?=(\d{3})+(?!\d))/g, ","); s = parts.join("."); }
            return text.replace(match[0], s);
        }
        function step(now) {
            if (start === null) start = now;
            var p = Math.min(1, (now - start) / dur), eased = 1 - Math.pow(1 - p, 4);
            el.textContent = fmt(target * eased);
            if (p < 1) window.requestAnimationFrame(step); else el.textContent = text;
        }
        window.requestAnimationFrame(step);
    }
    if (!reduceMotion && "IntersectionObserver" in window && window.requestAnimationFrame) {
        var numIo = new IntersectionObserver(function (entries) {
            entries.forEach(function (e) { if (e.isIntersecting) { countUp(e.target); numIo.unobserve(e.target); } });
        }, { threshold: 0.4 });
        $all(".kpi strong, .loyalty .points, .quick-links strong").forEach(function (el) {
            if (el.children.length === 0) numIo.observe(el);
        });
    }

    /* ---------- Admin sales chart (canvas, no chart library) ---------- */
    var canvas = $("#salesChart");
    function drawChart(progress) {
        if (!canvas || !canvas.getContext) return;
        progress = typeof progress === "number" ? progress : 1;
        var labels = JSON.parse(canvas.getAttribute("data-labels") || "[]");
        var values = JSON.parse(canvas.getAttribute("data-values") || "[]");
        var ratio = window.devicePixelRatio || 1;
        var w = canvas.clientWidth, h = canvas.clientHeight;
        canvas.width = w * ratio; canvas.height = h * ratio;
        var ctx = canvas.getContext("2d");
        ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
        ctx.clearRect(0, 0, w, h);

        var padL = 76, padB = 28, padT = 18, padR = 8;
        var max = Math.max.apply(null, values.concat([1]));
        var step = Math.pow(10, Math.floor(Math.log(max) / Math.LN10));
        max = Math.ceil(max / step) * step;
        var chartH = h - padB - padT, chartW = w - padL - padR;

        ctx.font = "11px Segoe UI, system-ui, sans-serif";
        ctx.fillStyle = "#6f6b66"; ctx.strokeStyle = "rgba(18,18,18,.07)"; ctx.lineWidth = 1;
        for (var g = 0; g <= 4; g++) {
            var gy = padT + chartH - (chartH * g / 4);
            ctx.beginPath(); ctx.moveTo(padL, gy); ctx.lineTo(w - padR, gy); ctx.stroke();
            ctx.textAlign = "right"; ctx.fillText(chartMoney(max * g / 4), padL - 6, gy + 4);
        }

        var slot = chartW / values.length, barW = Math.min(36, slot * 0.6);
        values.forEach(function (v, i) {
            var bh = chartH * v / max * progress;
            var x = padL + slot * i + (slot - barW) / 2, y = padT + chartH - bh;
            ctx.fillStyle = i === values.length - 1 ? "#b9531f" : "#121212";
            ctx.beginPath();
            if (ctx.roundRect) ctx.roundRect(x, y, barW, bh, [6, 6, 0, 0]); else ctx.rect(x, y, barW, bh);
            ctx.fill();
            ctx.fillStyle = "#6f6b66"; ctx.textAlign = "center";
            ctx.fillText(labels[i], x + barW / 2, h - 9);
            if (v > 0) { ctx.fillStyle = "#121212"; ctx.fillText(chartMoney(v), x + barW / 2, y - 5); }
        });
    }
    function chartMoney(value) {
        if (value >= 1000000) return "Rs " + (value / 1000000).toFixed(1) + "m";
        if (value >= 1000) return "Rs " + (value / 1000).toFixed(value >= 10000 ? 0 : 1) + "k";
        return "Rs " + Math.round(value).toLocaleString("en-IN");
    }
    function animateChart() {
        if (!canvas) return;
        if (reduceMotion || !window.requestAnimationFrame || !window.performance) { drawChart(1); return; }
        var start = window.performance.now();
        function frame(now) {
            var progress = Math.min(1, (now - start) / 650);
            var eased = 1 - Math.pow(1 - progress, 3);
            drawChart(eased);
            if (progress < 1) window.requestAnimationFrame(frame);
        }
        window.requestAnimationFrame(frame);
    }
    if (canvas) { animateChart(); window.addEventListener("resize", function () { drawChart(1); }); }
})();
