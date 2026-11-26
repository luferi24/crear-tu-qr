const CACHE = "crear-tu-qr-v1";
const CORE = ["./", "index.html", "privacidad.html", "acerca-de.html", "contacto.html", "manifest.json", "icon-192.png", "icon-512.png", "apple-touch-icon.png"];
const QRLIB = "https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js";

self.addEventListener("install", e => {
  e.waitUntil(caches.open(CACHE).then(async c => {
    await c.addAll(CORE);
    try { await c.add(new Request(QRLIB, { mode: "no-cors" })); } catch (_) {}
  }));
  self.skipWaiting();
});

self.addEventListener("activate", e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))));
  self.clients.claim();
});

self.addEventListener("fetch", e => {
  const req = e.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);
  // Anuncios: nunca desde caché
  if (/googlesyndication|doubleclick|adsterra|monetag|propeller/i.test(url.hostname)) return;
  // Páginas: red primero, caché si no hay conexión
  if (req.mode === "navigate") {
    e.respondWith(fetch(req).then(r => { const cp = r.clone(); caches.open(CACHE).then(c => c.put(req, cp)); return r; })
      .catch(() => caches.match(req).then(r => r || caches.match("index.html"))));
    return;
  }
  // Resto (librería QR, fuentes, íconos): caché primero
  e.respondWith(caches.match(req).then(hit => hit || fetch(req).then(r => {
    const cp = r.clone(); caches.open(CACHE).then(c => c.put(req, cp)); return r;
  }).catch(() => hit)));
});
