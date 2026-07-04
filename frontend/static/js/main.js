/**
 * ProVision OS — Global JS
 * Toast helper + health polling + modal utilities
 */
(function () {
    "use strict";

    // ── Toast ──────────────────────────────────────────────────────────
    window.toast = function (msg, type = "info", duration = 3500) {
        let container = document.getElementById("toast-container");
        if (!container) {
            container = document.createElement("div");
            container.id = "toast-container";
            document.body.appendChild(container);
        }
        const t = document.createElement("div");
        const icons = { success: "fa-check-circle", error: "fa-triangle-exclamation", info: "fa-circle-info" };
        t.className = `toast ${type}`;
        t.innerHTML = `<i class="fa-solid ${icons[type] || icons.info}"></i><span>${msg}</span>`;
        container.appendChild(t);
        setTimeout(() => { t.style.opacity = "0"; t.style.transform = "translateY(8px)"; t.style.transition = ".3s"; setTimeout(() => t.remove(), 300); }, duration);
    };

    // ── Modal ──────────────────────────────────────────────────────────
    window.openModal = function (id) {
        const el = document.getElementById(id);
        if (el) el.classList.add("open");
    };
    window.closeModal = function (id) {
        const el = document.getElementById(id);
        if (el) el.classList.remove("open");
    };
    document.addEventListener("click", function (e) {
        if (e.target.classList.contains("modal-overlay")) e.target.classList.remove("open");
    });

    // ── Health Polling ─────────────────────────────────────────────────
    async function pingHealth() {
        const dot  = document.getElementById("statusDot");
        const text = document.getElementById("statusText");
        const badge = document.getElementById("sysBadge");
        try {
            const res = await fetch("/health", { cache: "no-store" });
            if (res.ok) {
                if (dot)  { dot.style.background = "var(--primary)"; dot.style.boxShadow = "0 0 6px var(--primary-glow)"; }
                if (text) text.textContent = "System Online";
                if (badge) badge.className = "sys-badge online";
            } else throw new Error();
        } catch {
            if (dot)  { dot.style.background = "var(--color-danger)"; dot.style.boxShadow = "none"; }
            if (text) text.textContent = "Offline";
            if (badge) badge.className = "sys-badge offline";
        }
    }

    pingHealth();
    setInterval(pingHealth, 10_000);
})();
