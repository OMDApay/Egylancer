import type { NextConfig } from "next";

const githubPages = process.env.GITHUB_PAGES === "true";
const nextConfig: NextConfig = {
  poweredByHeader: false,
  output: "export",
  basePath: githubPages ? "/egylancer" : undefined,
};
export default nextConfig;
