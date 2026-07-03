# vite-task: negative input pattern ignored for files found via `readdir`

Minimal reproduction for a Vite Task caching bug: a negative `input` pattern
(`"!path"`) excludes a file the task reads **by direct path**, but does **not**
exclude a file the task discovers via a **directory listing** (`readdir`). When
such a file is a build artifact that is absent on a fresh checkout, the cache
never hits.

## Run

```bash
pnpm install
./repro.sh          # or: bash repro.sh
```

`repro.sh` runs two tasks three times each and prints the cache status.

## Expected vs actual

Both tasks generate an artifact that is excluded from the fingerprint
(`"!assets/generated.txt"` and `"!direct.txt"`). Removing the excluded artifact
should keep the cache valid.

| task               | how the artifact is discovered | run 3 after removing the excluded artifact |
| ------------------ | ------------------------------ | ------------------------------------------ |
| `direct-path-case` | `readFileSync("direct.txt")`   | **HIT** (correct)                          |
| `readdir-case`     | `readdirSync("assets")`        | **MISS** `Removed assets/generated.txt` (bug) |

Only the discovery method differs. The negative pattern is honored for the
direct read and ignored for the directory listing.

## Why it matters

Real builds routinely list a directory that also holds generated files (void's
`.void/`, void-blog's `public/feed.xml` / `public/sitemap.xml` / `public/posts/`,
etc.). On a fresh CI checkout those files do not exist yet, so the cache misses
on every run even though every negative pattern for them is present. The only
workaround found is to drop `{ auto: true }` and declare every input explicitly.

## Environment

- `vite-plus` 0.2.2 (bundles Vite Task)
- reproduced on macOS (darwin) and GitHub Actions `ubuntu-latest`
