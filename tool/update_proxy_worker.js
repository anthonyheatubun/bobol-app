// Cloudflare Worker proxy untuk update APK Bobol.
//
// Tujuan: PAT GitHub TIDAK perlu di-embed ke APK. Token disimpan sebagai
// secret Worker; aplikasi cukup memakai URL proxy + PROXY_KEY.
//
// Deploy:
//   wrangler secret put GITHUB_TOKEN      # fine-grained PAT: Contents Read
//   wrangler secret put PROXY_KEY         # kunci acak, dipakai app via X-Bobol-Key
//   wrangler deploy
//
// Endpoint yang dilayani (samakan dengan AppUpdateConfig):
//   GET /releases/latest
//   GET /releases/assets/:id   (meneruskan 302 GitHub ke CDN)
//
// Build app:
//   flutter build apk --release \
//     --dart-define=BOBOL_UPDATE_PROXY_URL=https://<worker>.workers.dev \
//     --dart-define=BOBOL_UPDATE_PROXY_KEY=<PROXY_KEY>
//
// Rotasi kunci: PROXY_KEY bisa berupa daftar dipisah koma di sisi Worker
// (mis. "baru,lama") agar APK lama tetap bisa update selama transisi.

const OWNER = 'anthonyheatubun';
const REPO = 'bobol-app-releases';

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (request.method !== 'GET' && request.method !== 'HEAD') {
      return new Response('Method not allowed', { status: 405 });
    }

    const allowedKeys = (env.PROXY_KEY || '')
      .split(',')
      .map((k) => k.trim())
      .filter(Boolean);
    if (allowedKeys.length > 0) {
      const given = request.headers.get('X-Bobol-Key') || '';
      if (!allowedKeys.includes(given)) {
        return new Response('Unauthorized', { status: 401 });
      }
    }

    let target;
    if (url.pathname === '/releases/latest') {
      target = `https://api.github.com/repos/${OWNER}/${REPO}/releases/latest`;
    } else if (/^\/releases\/assets\/\d+$/.test(url.pathname)) {
      target = `https://api.github.com/repos/${OWNER}/${REPO}${url.pathname}`;
    } else {
      return new Response('Not found', { status: 404 });
    }

    const upstream = await fetch(target, {
      method: request.method,
      redirect: 'manual',
      headers: {
        Authorization: `Bearer ${env.GITHUB_TOKEN}`,
        Accept: request.headers.get('Accept') || 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
        'User-Agent': 'bobol-update-proxy',
      },
    });

    const headers = new Headers();
    const passthrough = ['location', 'content-type', 'content-length'];
    for (const name of passthrough) {
      const value = upstream.headers.get(name);
      if (value) headers.set(name, value);
    }
    return new Response(upstream.body, {
      status: upstream.status,
      headers,
    });
  },
};
