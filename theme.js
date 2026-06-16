// ─── BetCircle Theme Manager ─────────────────────────────────────
// Einmal einbinden, überall funktioniert Dark/Light Mode.
// Verwendung: <script src="../js/theme.js"></script> (oder ohne ../ für index.html)

(function () {
  // Theme sofort anwenden (verhindert FOUC – flash of unstyled content)
  const saved = localStorage.getItem('bc-theme') || 'dark';
  document.documentElement.setAttribute('data-theme', saved);

  // Alle Theme-Buttons aktualisieren sobald DOM bereit ist
  function updateBtns(theme) {
    document.querySelectorAll('.theme-toggle').forEach(b => {
      b.textContent = theme === 'dark' ? '☀️' : '🌙';
      b.title = theme === 'dark' ? 'Light Mode' : 'Dark Mode';
    });
  }

  // Global toggle-Funktion – von onclick="toggleTheme()" aufgerufen
  window.toggleTheme = function () {
    const cur  = document.documentElement.getAttribute('data-theme');
    const next = cur === 'dark' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-theme', next);
    localStorage.setItem('bc-theme', next);
    updateBtns(next);
  };

  // Buttons aktualisieren sobald DOM geladen
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', () => updateBtns(saved));
  } else {
    updateBtns(saved);
  }
})();
