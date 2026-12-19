import type { NextConfig } from "next";

const githubPages = process.env.GITHUB_PAGES === "true";
const githubPagesBasePath =
  process.env.GITHUB_PAGES_BASE_PATH || "/egylancer";
const nextConfig: NextConfig = {
  poweredByHeader: false,
  output: "export",
  basePath: githubPages ? githubPagesBasePath : undefined,
};
export default nextConfig;
