// Botón «Descargar para Mac»: apunta directo al .dmg del último release (Ghost-X.Y.Z.dmg).
// Si la API de GitHub no responde, el botón conserva su href: la página del último release.
const API = "https://api.github.com/repos/josseed/ghost/releases/latest";
const CACHE_KEY = "ghost-latest-release";

async function latestRelease() {
  try {
    const cached = JSON.parse(sessionStorage.getItem(CACHE_KEY) || "null");
    if (cached && Date.now() - cached.at < 10 * 60 * 1000) return cached.release;
  } catch {}
  const res = await fetch(API, { headers: { Accept: "application/vnd.github+json" } });
  if (!res.ok) throw new Error(`GitHub API ${res.status}`);
  const data = await res.json();
  const dmg = data.assets.find((a) => /^Ghost-.*\.dmg$/.test(a.name));
  const release = dmg && {
    version: data.tag_name.replace(/^v/, ""),
    url: dmg.browser_download_url,
    mb: Math.max(1, Math.round(dmg.size / 1e6)),
  };
  try { sessionStorage.setItem(CACHE_KEY, JSON.stringify({ at: Date.now(), release })); } catch {}
  return release;
}

async function setupDownloads() {
  const release = await latestRelease().catch(() => null);
  if (!release) return;
  for (const block of document.querySelectorAll("[data-download]")) {
    const main = block.querySelector("[data-download-main]");
    const meta = block.querySelector("[data-download-meta]");
    main.href = release.url;
    main.setAttribute("aria-label", `Descargar Ghost ${release.version} para Mac`);
    if (meta) meta.textContent = `v${release.version} · Apple Silicon e Intel · ${release.mb} MB · macOS 14+`;
  }
}

// Demo del hero: la descarga avanza siempre; ⇧⌘G (o el botón) apaga y enciende la pantalla.
function setupDemo() {
  const screen = document.querySelector("[data-screen]");
  if (!screen) return;
  const bar = screen.querySelector("[data-bar]");
  const pct = screen.querySelector("[data-pct]");
  const eyes = screen.querySelector("[data-eyes]");
  const status = document.querySelector("[data-status]");
  const label = document.querySelector("[data-try-label]");
  let progress = 12;
  let off = false;

  const render = () => {
    bar.style.width = `${progress}%`;
    pct.textContent = progress >= 100 ? "Completada" : `${progress} %`;
    status.textContent = off
      ? `Mac despierto · pantalla apagada · descarga ${progress >= 100 ? "completada" : `${progress} %`}`
      : "Mac despierto · pantalla encendida";
  };
  const toggle = () => {
    off = !off;
    screen.classList.toggle("off", off);
    eyes.style.opacity = off ? "0" : "1";
    label.textContent = off ? "Encender la pantalla" : "Probar el Modo Ghost";
    render();
  };

  setInterval(() => {
    progress = progress >= 100 ? 12 : Math.min(100, progress + 2);
    render();
  }, 900);
  document.querySelector("[data-try]").addEventListener("click", toggle);
  document.addEventListener("keydown", (e) => {
    if (e.shiftKey && (e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "g") {
      e.preventDefault();
      toggle();
    }
  });
  render();
}

function setupCopy() {
  for (const btn of document.querySelectorAll("[data-copy]")) {
    btn.addEventListener("click", async () => {
      const label = btn.querySelector(".copy-label");
      try {
        await navigator.clipboard.writeText(btn.dataset.copy);
        if (label) label.textContent = "Copiado";
      } catch {
        if (label) label.textContent = "No se pudo copiar";
      }
      setTimeout(() => { if (label) label.textContent = "Copiar"; }, 1800);
    });
  }
}

setupDownloads();
setupDemo();
setupCopy();
