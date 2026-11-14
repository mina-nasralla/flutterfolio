# FlutterFolio — Web Deployment & Instant Live Preview Guide

This guide explains how to deploy your interactive Flutter Web demo online for free so it opens cleanly in one click inside your portfolio without needing any local server, while keeping private source code repositories 100% protected.

---

## 1. Why Does the Live Demo Work Immediately Over HTTPS?
When opening local files directly in a browser, the `file://` protocol blocks `fetch()` requests for Flutter fonts, `main.dart.js`, and Wasm bundles due to strict browser CORS / security policies.
Once uploaded to any static web host over `https://`:
- The browser loads all fonts, icons, assets, and Wasm/CanvasKit bundles cleanly without any security block.
- The simulator (`live_demo.html`) automatically detects `https://` and boots the full interactive Flutter Web application inside Desktop, Tablet, and Mobile device frames.

---

## 2. Automated Deployment via `deploy_gh_pages` (Private Repo Isolation & Code Protection)
The generated `portfolio_assets/` directory includes zero-touch deployment scripts:
- **Windows:** run `deploy_gh_pages.bat`
- **macOS / Linux:** run `deploy_gh_pages.sh`

### How Does It Protect Your Private Source Code?
1. **Strict Git Isolation Inside `dist_gh_pages/`:**
   The script initializes a standalone Git repository inside `dist_gh_pages/.git` and locks `GIT_DIR` and `GIT_WORK_TREE`, ensuring Git never accesses or commits to your parent project's source repository.
2. **Private Repo Check & Standalone Public `<project>-demo` Creation:**
   * Free **GitHub Pages** sites require a **Public** repository.
   * If your main project repository is **Private**, the script refuses to push `gh-pages` into it and never changes its visibility.
   * Instead, it finds or creates an isolated public `<project_name>-demo` repository containing **only compiled release artifacts** (`0` `.dart` source files).
3. **Automatic Live URL Injection:**
   Computes `https://<user>.github.io/<project_name>-demo/` and injects the live URLs directly into `live_demo.html`, `showcase.html`, and `demo_config.json`.
4. **Zero-Touch GitHub Pages Activation & Fast Reuse:**
   Deploys the `gh-pages` branch, enables GitHub Pages automatically via `gh CLI` or the GitHub REST API, and skips redundant rebuilds/pushes when `DEPLOY_REUSE_IF_LIVE=1` detects the demo is already live.

---

### Cleanup Tip: Remove a Stray `gh-pages` Branch from a Private Source Repo
If an earlier manual deployment accidentally created a `gh-pages` branch on your private source repository, delete it from your project root while keeping your source repository Private:
```bash
# Delete the stray branch from GitHub while keeping the repo Private
git push origin --delete gh-pages

# Delete the local branch if present
git branch -D gh-pages
```

---

## 3. Option 2: One-Click Hosting via Vercel
**Vercel** provides free HTTPS certificates and global CDN edge caching:

1. Sign in to [Vercel](https://vercel.com) with GitHub.
2. Drag and drop `portfolio_assets` (or `dist_gh_pages`) into the Vercel dashboard.
3. Vercel automatically reads the bundled `vercel.json` for SPA rewrites and immutable asset caching (`Cache-Control: immutable` for `.wasm`, `.js`, and fonts).
4. Click **Deploy** to receive your permanent live URL (e.g., `https://your-app-demo.vercel.app`).

---

## 4. Option 3: Instant Hosting via Netlify
1. Open [Netlify](https://www.netlify.com).
2. Drag and drop `portfolio_assets` (or `dist_gh_pages`) into Netlify Drop.
3. Netlify reads the included `netlify.toml` for clean routing and CORS headers.
4. Your interactive demo goes live immediately over HTTPS.

---

## 5. Dynamic Initial Route Resolution
The multi-device simulator (`live_demo.html`) lets you open any route directly using `?route=`:
- Default entry route:
  `https://username.github.io/app-demo/live_demo.html`
- Direct deep route (such as a dashboard or detail page):
  `https://username.github.io/app-demo/live_demo.html?route=/dashboard`
  or:
  `https://username.github.io/app-demo/live_demo.html?route=/orders/123`

---

## 6. Embed the Live Demo in Your Personal Portfolio
Link full-screen or embed the multi-device simulator directly inside your portfolio site:
```html
<!-- Full-screen Live Demo link -->
<a href="https://username.github.io/app-demo/live_demo.html" target="_blank" class="btn-demo">
  Live Demo
</a>

<!-- Or embed the interactive device simulator inline -->
<iframe src="https://username.github.io/app-demo/live_demo.html" width="100%" height="850px" frameborder="0"></iframe>
```
