import tailwindcss from "@tailwindcss/vite";
import { tanstackStart } from "@tanstack/react-start/plugin/vite";
import viteReact from "@vitejs/plugin-react";
import { defineConfig } from "vite";

import { getRepoSnapshot } from "./scripts/repo-snapshot.ts";

export default defineConfig(async () => {
  const repo = await getRepoSnapshot();
  return {
    resolve: { alias: { "@": new URL("./src", import.meta.url).pathname } },
    define: { __REPO_SNAPSHOT__: JSON.stringify(repo) },
    plugins: [
      tailwindcss(),
      tanstackStart({
        prerender: { enabled: true, crawlLinks: true, failOnError: true },
      }),
      viteReact(),
    ],
  };
});
