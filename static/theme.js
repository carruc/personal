// Minimal progressive-enhancement light/dark theme toggle.
(function () {
  var root = document.documentElement;
  var storageKey = "carruc-theme";
  var btn = document.querySelector(".theme-toggle");

  function currentTheme() {
    var attr = root.getAttribute("data-theme");
    if (attr === "light" || attr === "dark") return attr;
    return window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches
      ? "dark"
      : "light";
  }

  function applyTheme(theme) {
    root.setAttribute("data-theme", theme);
    if (btn) {
      btn.setAttribute("aria-pressed", theme === "dark" ? "true" : "false");
    }
  }

  try {
    var saved = localStorage.getItem(storageKey);
    if (saved === "light" || saved === "dark") {
      applyTheme(saved);
    } else if (btn) {
      btn.setAttribute("aria-pressed", currentTheme() === "dark" ? "true" : "false");
    }
  } catch (_) {}

  if (btn) {
    btn.addEventListener("click", function () {
      var next = currentTheme() === "dark" ? "light" : "dark";
      applyTheme(next);
      try {
        localStorage.setItem(storageKey, next);
      } catch (_) {}
    });
  }
})();
