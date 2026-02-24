/**
 * Cloudflare Worker: Redirect Handler
 * Domain: umakant.us
 *
 * Handles URL redirects and rewrites at the edge.
 * Redirect map can be stored in KV for dynamic updates.
 */

// Static redirect map — add your redirects here
const REDIRECTS = {
  "/blog":     { url: "https://blog.umakant.us", status: 301 },
  "/github":   { url: "https://github.com/umakant-singh", status: 302 },
  "/linkedin": { url: "https://linkedin.com/in/umakant-singh", status: 302 },
  "/resume":   { url: "https://umakant.us/docs/resume.pdf", status: 302 },
};

export default {
  async fetch(request) {
    const url = new URL(request.url);
    const path = url.pathname.toLowerCase();

    // Check static redirect map
    const redirect = REDIRECTS[path];
    if (redirect) {
      return Response.redirect(redirect.url, redirect.status);
    }

    // Pass through to origin if no redirect matched
    return fetch(request);
  },
};
