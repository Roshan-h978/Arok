/* =====================================================================
   Arok Shoe Store - client-side behaviour (plain ECMAScript, no plug-ins)
   ===================================================================== */
(function () {
    "use strict";

    function $(sel, root) { return (root || document).querySelector(sel); }
    function $all(sel, root) { return Array.prototype.slice.call((root || document).querySelectorAll(sel)); }

    function storageGet(key) { try { return window.localStorage.getItem(key); } catch (e) { return null; } }
    function storageSet(key, value) { try { window.localStorage.setItem(key, value); } catch (e) { /* private mode */ } }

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

    /* ---------- Home hero video: pause button + respect reduced motion ---------- */
    var video = $(".hero-video");
    var heroToggle = $("#heroToggle");
    if (video) {
        var reduce = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
        if (reduce) video.pause();
        var syncLabel = function () {
            if (!heroToggle) return;
            heroToggle.innerHTML = video.paused ? "&#9654;" : "&#10074;&#10074;";
            heroToggle.setAttribute("aria-label", video.paused ? "Play background video" : "Pause background video");
        };
        if (heroToggle) heroToggle.addEventListener("click", function () { if (video.paused) video.play(); else video.pause(); syncLabel(); });
        video.addEventListener("play", syncLabel);
        video.addEventListener("pause", syncLabel);
        syncLabel();
    }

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

    /* ---------- Admin sales chart (canvas, no chart library) ---------- */
    var canvas = $("#salesChart");
    function drawChart() {
        if (!canvas || !canvas.getContext) return;
        var labels = JSON.parse(canvas.getAttribute("data-labels") || "[]");
        var values = JSON.parse(canvas.getAttribute("data-values") || "[]");
        var ratio = window.devicePixelRatio || 1;
        var w = canvas.clientWidth, h = canvas.clientHeight;
        canvas.width = w * ratio; canvas.height = h * ratio;
        var ctx = canvas.getContext("2d");
        ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
        ctx.clearRect(0, 0, w, h);

        var padL = 44, padB = 28, padT = 18, padR = 8;
        var max = Math.max.apply(null, values.concat([1]));
        var step = Math.pow(10, Math.floor(Math.log(max) / Math.LN10));
        max = Math.ceil(max / step) * step;
        var chartH = h - padB - padT, chartW = w - padL - padR;

        ctx.font = "11px Segoe UI, system-ui, sans-serif";
        ctx.fillStyle = "#6f6b66"; ctx.strokeStyle = "rgba(18,18,18,.07)"; ctx.lineWidth = 1;
        for (var g = 0; g <= 4; g++) {
            var gy = padT + chartH - (chartH * g / 4);
            ctx.beginPath(); ctx.moveTo(padL, gy); ctx.lineTo(w - padR, gy); ctx.stroke();
            ctx.textAlign = "right"; ctx.fillText(Math.round(max * g / 4), padL - 6, gy + 4);
        }

        var slot = chartW / values.length, barW = Math.min(36, slot * 0.6);
        values.forEach(function (v, i) {
            var bh = chartH * v / max;
            var x = padL + slot * i + (slot - barW) / 2, y = padT + chartH - bh;
            ctx.fillStyle = i === values.length - 1 ? "#b9531f" : "#121212";
            ctx.beginPath();
            if (ctx.roundRect) ctx.roundRect(x, y, barW, bh, [6, 6, 0, 0]); else ctx.rect(x, y, barW, bh);
            ctx.fill();
            ctx.fillStyle = "#6f6b66"; ctx.textAlign = "center";
            ctx.fillText(labels[i], x + barW / 2, h - 9);
            if (v > 0) { ctx.fillStyle = "#121212"; ctx.fillText(Math.round(v), x + barW / 2, y - 5); }
        });
    }
    if (canvas) { drawChart(); window.addEventListener("resize", drawChart); }
})();
