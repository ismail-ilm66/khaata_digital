import type { NextConfig } from "next";

// A static site for Firebase Hosting: `next build` writes out/, and
// firebase.json serves it. No server, no route handlers (DECISIONS #222).
const nextConfig: NextConfig = {
  output: "export",
  // /feedback/ → out/feedback/index.html, which Hosting serves as is.
  trailingSlash: true,
  images: { unoptimized: true },
  // Always defined, so Next inlines it: in a normal build the demo branch
  // is dead code and the fixtures never reach out/ (README: demo mode).
  env: { NEXT_PUBLIC_ADMIN_DEMO: process.env.NEXT_PUBLIC_ADMIN_DEMO === "1" ? "1" : "0" },
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
