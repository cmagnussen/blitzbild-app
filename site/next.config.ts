import type { NextConfig } from "next";
import { site } from "./lib/site";

/**
 * STATIC_EXPORT=1 builds a plain HTML preview into out/, without headers or
 * redirects. The real site runs as a normal Next.js app on Vercel, where
 * /download is a temporary redirect: browsers must not cache it, because
 * "latest" moves with every release.
 */
const staticExport = process.env.STATIC_EXPORT === "1";

const nextConfig: NextConfig = staticExport
  ? { output: "export", images: { unoptimized: true } }
  : {
      images: { formats: ["image/avif", "image/webp"] },
      async headers() {
        return [
          {
            source: "/:path*",
            headers: [
              { key: "X-Content-Type-Options", value: "nosniff" },
              { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
              { key: "Content-Security-Policy", value: "frame-ancestors 'self'" },
              { key: "Permissions-Policy", value: "camera=(), microphone=(), geolocation=()" },
            ],
          },
        ];
      },
      async redirects() {
        return [{ source: "/download", destination: site.released ? site.dmg : "/#laden", permanent: false }];
      },
    };

export default nextConfig;
