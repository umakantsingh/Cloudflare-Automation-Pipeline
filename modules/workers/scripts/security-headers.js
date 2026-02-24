/**
 * Cloudflare Worker: Security Headers
 * Domain: umakant.us
 *
 * Adds comprehensive security headers to all responses.
 * Deployed via Terraform as part of the IaC pipeline.
 */

export default {
  async fetch(request, env) {
    // Fetch the original response from the origin
    const response = await fetch(request);

    // Clone the response so we can modify headers
    const newResponse = new Response(response.body, response);

    // ── Security Headers ──────────────────────────────────────────────
    const securityHeaders = {
      // Prevent clickjacking
      "X-Frame-Options": "SAMEORIGIN",
      // Prevent MIME-type sniffing
      "X-Content-Type-Options": "nosniff",
      // Enable XSS filtering
      "X-XSS-Protection": "1; mode=block",
      // Control referrer information
      "Referrer-Policy": "strict-origin-when-cross-origin",
      // DNS prefetch control
      "X-DNS-Prefetch-Control": "on",
      // Permissions policy (replaces Feature-Policy)
      "Permissions-Policy":
        "camera=(), microphone=(), geolocation=(self), interest-cohort=()",
      // Content Security Policy
      "Content-Security-Policy":
        "default-src 'self'; script-src 'self' 'unsafe-inline' https://cdnjs.cloudflare.com; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:; font-src 'self' https://fonts.gstatic.com; connect-src 'self'; frame-ancestors 'self';",
      // HSTS (also set at zone level, but belt & suspenders)
      "Strict-Transport-Security":
        "max-age=31536000; includeSubDomains; preload",
    };

    // Apply all security headers
    Object.entries(securityHeaders).forEach(([key, value]) => {
      newResponse.headers.set(key, value);
    });

    // Remove server information header
    newResponse.headers.delete("Server");
    newResponse.headers.delete("X-Powered-By");

    // Add environment tag (for debugging)
    newResponse.headers.set("X-Environment", env.ENVIRONMENT || "unknown");
    newResponse.headers.set("X-Protected-By", "Cloudflare-Worker");

    return newResponse;
  },
};
