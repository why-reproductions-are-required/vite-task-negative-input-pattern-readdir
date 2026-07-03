import { defineConfig } from "vite-plus";

export default defineConfig({
  run: {
    tasks: {
      // BUG: the artifact is discovered via a directory listing (readdir),
      // and the negative pattern "!assets/generated.txt" does NOT exclude it.
      // Removing the artifact invalidates the cache with `Removed`.
      "readdir-case": {
        command:
          "node -e \"const fs=require('fs'); fs.readdirSync('assets'); fs.writeFileSync('assets/generated.txt', String(Date.now()))\"",
        input: [{ auto: true }, "!assets/generated.txt"],
      },

      // CONTROL: the artifact is read by direct path (no readdir), and the
      // negative pattern "!direct.txt" DOES exclude it. Removing the artifact
      // keeps the cache valid (hit), as expected.
      "direct-path-case": {
        command:
          "node -e \"const fs=require('fs'); try { fs.readFileSync('direct.txt'); } catch {} fs.writeFileSync('direct.txt', String(Date.now()))\"",
        input: [{ auto: true }, "!direct.txt"],
      },
    },
  },
});
