# FlutterFolio — Web Build & Manual Publishing Guide

This guide explains how to host your compiled Flutter Web demo online for free (GitHub Pages, Vercel, or Netlify) while keeping your private source code and GitHub account **100% safe**.

> **Zero GitHub Automation Policy:** FlutterFolio builds and stages the compiled web bundle locally inside `portfolio_assets/dist_gh_pages/` (with `0` `.dart` source files). It **never** creates GitHub repositories, calls GitHub APIs, commits, or pushes on your behalf.

---

## 1. Why Does the Live Demo Work Immediately Over HTTPS?
When opening local files directly in a browser, the `file://` protocol blocks `fetch()` requests for Flutter fonts, `main.dart.js`, and Wasm bundles due to browser CORS/security policies.
Once uploaded to any static web host over `https://` (or previewed locally via `run_demo.bat` / `run_demo.sh` on `http://localhost:5055`):
- The browser loads all fonts, icons, assets, and Wasm/CanvasKit bundles cleanly.
- The simulator (`live_demo.html`) boots the full interactive Flutter Web application inside Desktop, Tablet, and Mobile device frames.

---

## 2. Option 1: Publish Manually on GitHub Pages (Recommended & 100% Safe)

Your ready-to-publish compiled web bundle is staged locally at:
`portfolio_assets/dist_gh_pages/`

*(100% Manual Hosting — no deployment scripts are generated or used.)*

### Step-by-Step Instructions:
1. **Create a Public Repository Manually in Your Browser:**
   - Go to [https://github.com/new](https://github.com/new).
   - Enter a repository name (for example: `my-app-demo` or a shared hub like `flutter-demos`).
   - Set visibility to **Public** (required for free GitHub Pages) and click **Create repository**.
2. **Update `<base href>` in `index.html` (for Subpath Hosting):**
   - Open `portfolio_assets/dist_gh_pages/index.html`.
   - If you are hosting at `https://<username>.github.io/<repo-name>/`, change `<base href="./">` to:
     ```html
     <base href="/<repo-name>/">
     ```
   - *(If you are hosting in a subfolder inside a shared hub repo, e.g., `flutter-demos/my-app/`, use `<base href="/flutter-demos/my-app/">`.)*
3. **Upload the Contents of `portfolio_assets/dist_gh_pages/`:**
   - **Method A (Web UI — No Git commands needed):**
     In your new repository on GitHub, click **Add file -> Upload files**, drag all files and folders from inside `portfolio_assets/dist_gh_pages/` (including `.nojekyll`), and click **Commit changes**.
   - **Method B (Manual Terminal Push with Your Own Git Identity):**
     ```bash
     cd portfolio_assets/dist_gh_pages
     git init -b main
     git add .
     git commit -m "Publish Flutter Web demo"
     git remote add origin https://github.com/<username>/<repo-name>.git
     git push -u origin main
     ```
4. **Enable GitHub Pages:**
   - In your repository on GitHub, open **Settings -> Pages**.
   - Under **Build and deployment -> Source**, select **Deploy from a branch**.
   - Choose branch `main` and folder `/ (root)`, then click **Save**.
5. **Open Your Live Demo:**
   - Standalone App: `https://<username>.github.io/<repo-name>/`
   - Multi-Device Simulator: `https://<username>.github.io/<repo-name>/live_demo.html`
   - Engineering Showcase: `https://<username>.github.io/<repo-name>/showcase.html`

---

## 3. Option 2: One-Click Hosting via Vercel
**Vercel** provides free HTTPS certificates and global CDN edge caching:

1. Sign in to [Vercel](https://vercel.com).
2. Drag and drop `portfolio_assets/dist_gh_pages` into the Vercel dashboard.
3. Vercel automatically reads the bundled `vercel.json` for SPA rewrites and immutable asset caching (`Cache-Control: immutable` for `.wasm`, `.js`, and fonts).
4. Click **Deploy** to receive your live URL (e.g., `https://your-app-demo.vercel.app`).

---

## 4. Option 3: Instant Hosting via Netlify
1. Open [Netlify](https://www.netlify.com).
2. Drag and drop `portfolio_assets/dist_gh_pages` into Netlify Drop.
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
