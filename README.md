<p align="center">
  <img src="./assets/hero_banner.png" alt="FlutterFolio v1.7.0 Hero Banner" width="100%" />
</p>

<p align="center">
  <a href="https://github.com/mina-nasralla/flutterfolio"><img src="https://img.shields.io/github/stars/mina-nasralla/flutterfolio?style=for-the-badge&color=f59e0b" alt="GitHub Stars" /></a>
  <a href="https://github.com/mina-nasralla/flutterfolio/network/members"><img src="https://img.shields.io/github/forks/mina-nasralla/flutterfolio?style=for-the-badge&color=0284c7" alt="GitHub Forks" /></a>
  <a href="https://github.com/mina-nasralla/flutterfolio/blob/main/LICENSE"><img src="https://img.shields.io/badge/License-MIT-10b981?style=for-the-badge" alt="MIT License" /></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.x%20Ready-38bdf8?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" /></a>
  <a href="https://github.com/mina-nasralla/flutterfolio/releases"><img src="https://img.shields.io/badge/Version-v1.7.0-6366f1?style=for-the-badge" alt="Version v1.7.0" /></a>
  <a href="https://mina-nasralla.github.io/portfolio/"><img src="https://img.shields.io/badge/Live%20Showcase-Explore%20Portfolio-eab308?style=for-the-badge&logo=googlechrome&logoColor=black" alt="Live Portfolio Showcase" /></a>
</p>

# FlutterFolio (`flutterfolio`)

> 🚀 **Autonomous AI Agent Skill for Flutter Engineers & Teams:** Point it at any Flutter codebase and it sweeps 100% of screens across 4 responsive device viewports, builds high-DPI comparison matrices (`2400×1350`), generates lossless executive PDF dossiers with Mermaid v11 flowcharts, builds and stages a ready-to-publish Flutter Web bundle locally (with clear manual GitHub Pages steps — zero automated GitHub API/push), and **injects live, theme-adaptive multi-device testing labs directly into your personal developer portfolio!**

---

### 🌟 Experience FlutterFolio Live in Action
Witness how FlutterFolio generates multi-device captures and embeds a zero-latency, interactive Flutter simulator directly inside a real developer portfolio:
* 🌐 **Live Portfolio Showcase:** [mina-nasralla.github.io/portfolio/#/project/sales-caller-id-system](https://mina-nasralla.github.io/portfolio/#/project/sales-caller-id-system)
* 📱 **Standalone Live Simulator:** [mina-nasralla.github.io/calls-app-demo/live_demo.html](https://mina-nasralla.github.io/calls-app-demo/live_demo.html)

---

## 📸 Real-World Portfolio Integration (Stage 9 Showcase)

### 1. In-Place Interactive Device Simulator with Interactive Zoom & Sizing
FlutterFolio extracts your portfolio's theme tokens (`AppTheme.gold`, dark surfaces, typography) and injects a real-time running Flutter Web app with responsive viewports (`Mobile`, `iPad / Tablet`, `Desktop`) and interactive frame zoom controls (`85%`, `100%`, `115%`, `130%`):

![FlutterFolio In-Place Interactive Simulator](./assets/portfolio_live_simulator.png)

### 2. Dedicated High-DPI Screenshots & Comparison Matrices Gallery
Below the live simulator, FlutterFolio mounts an interactive carousel showcasing genuine high-resolution screenshots and 4-viewport comparison matrices with built-in Lightbox zoom:

![FlutterFolio Dedicated Screenshots Gallery](./assets/portfolio_screenshots_gallery.png)

### 3. Multi-Device Responsive Comparison Matrix (`2400×1350`)
Every screen discovered during the 100% route sweep is captured from Mobile (`390×844`), Tablet Portrait (`1024×1366`), Tablet Landscape (`1366×1024`), and Desktop/Web (`1440×900`) viewports and composited via `scripts/generate_comparisons.py`:

![FlutterFolio Multi-Device Comparison Matrix](./assets/sample_comparison_matrix.png)

---

## ⚡ The 9-Stage Autonomous Pipeline

```mermaid
flowchart LR
    A["1. AST & Route Sweep"] --> B["2. Pre-Edit Demo Check"]
    B --> C["3. Isolated local-demo Branch"]
    C --> D["4. 4-Viewport Canvas Capture"]
    D --> E["5. Overflow & Media QA"]
    E --> F["6. Local Web Bundle & Manual Publish Guide"]
    F --> G["7. App-Themed Showcase Landing Page"]
    G --> H["8. Executive PDF Dossier & Flow SVGs"]
    H --> I["9. Theme-Adaptive Portfolio Injection"]
```

1. **AST & Route Inventory (Stage 1):** Scans GoRouter, MaterialApp routes, Navigator calls, and state models to catalog 100% of reachable routes.
2. **Pre-Edit Demo Check (Stage 2):** Inspects existing mock data and presets without touching production business logic.
3. **Isolated Demo Branching (Stage 3):** Creates an ephemeral `local-demo-<hex>` Git branch with `Safe-Boot` try/catch guards, leaving your main branch 100% untouched.
4. **4-Viewport Canvas Sweep (Stage 4):** Playwright + `flutter-skill` drives the real compiled Flutter Web canvas across Mobile, Tablet Portrait, Tablet Landscape, and Desktop viewports.
5. **Responsive Integrity & Overflow Audit (Stage 5):** Evaluates `RenderFlex` overflows, text truncation, and touch targets across all device sizes.
6. **Local Web Build & Manual GitHub Pages Guide (Stage 6):** Builds the Flutter Web release and stages the static bundle locally inside `dist_gh_pages/` (with `0` `.dart` files) and provides step-by-step manual GitHub Pages publishing instructions — zero automated repo creation, commits, pushes, or GitHub API calls.
7. **Anti-404 Web Bundle Staging & Dual-Route Smoke Test:** Strictly enforces complete compiled web bundle (`index.html`, `flutter_bootstrap.js`, `main.dart.js`, `assets/`, `.nojekyll`) locally before handing off to the user, eliminating 404s inside simulator iframes.
8. **Lossless Executive PDF Dossiers (Stage 8):** Generates styled A4 executive PDF reports and vector Mermaid v11 architecture diagrams via `scripts/generate_pdfs.py`.
9. **Personal Portfolio Auto-Integration (Stage 9):** Ingests `<PORTFOLIO_PATH>`, matches its design system, and embeds an in-place multi-device interactive testing simulator right inside your portfolio project cards!

---

## 📁 Repository Structure

```text
FlutterFolio/
├── SKILL.md                          # Complete 9-stage autonomous skill specification (v1.7.0)
├── README.md                         # Flagship repository documentation & showcase
├── CHANGELOG.md                      # Version history (v1.0.0 -> v1.7.0)
├── LICENSE                           # MIT License
├── GITHUB_PUBLISH_CHECKLIST.md       # Copy-paste metadata, topics & release checklist
├── assets/
│   ├── hero_banner.png               # 1600x500 Hero Banner
│   ├── social_preview.png            # 1280x640 GitHub Social Preview card
│   ├── portfolio_live_simulator.png  # In-place live simulator running inside portfolio
│   ├── portfolio_screenshots_gallery.png # Dedicated screenshot carousel & lightbox
│   └── sample_comparison_matrix.png  # 2400x1350 4-viewport matrix sample
├── scripts/                          # Turnkey rendering & local preview tools
│   ├── generate_comparisons.py       # 2400x1350 4-viewport compositor (Pillow + HarfBuzz)
│   ├── generate_pdfs.py              # Lossless high-DPI A4 PDF & Mermaid v11 renderer
│   ├── open_web_build_terminal.bat   # Windows manual web-build terminal shortcut (zero auto-push)
│   ├── open_web_build_terminal.sh    # macOS/Linux manual web-build terminal shortcut (zero auto-push)
│   ├── run_demo.bat                  # Windows local HTTP showcase launcher (port 5055)
│   └── run_demo.sh                   # macOS/Linux local HTTP showcase launcher (port 5055)
├── templates/                        # Dynamic simulators & integration snippets
│   ├── live_demo.html                # Multi-device interactive simulator + CORS detection
│   ├── showcase_presentation.html    # Dynamic data-driven engineering portfolio portal
│   ├── portfolio_embed_simulator.html # Theme-customizable embeddable simulator frame
│   ├── portfolio_integration_snippet.js # Zero-dependency host portfolio integration snippet
│   ├── index_redirect.html           # Root redirect page
│   ├── vercel.json                   # Vercel SPA + immutable Wasm/font cache config
│   └── netlify.toml                  # Netlify SPA redirects + CORS headers
├── references/
│   └── DEPLOYMENT_GUIDE.md           # Full deployment handbook (GitHub Pages, Vercel, Netlify)
└── releases/
    └── FlutterFolio-v1.7.0.zip       # Ready-to-install Antigravity skill archive
```

---

## 🚀 Installation & Quick Start

### Option 1: Install from Ready-to-Use ZIP (Fastest)
Download `FlutterFolio-v1.7.0.zip` from [Releases](https://github.com/mina-nasralla/flutterfolio/releases) and extract into your Antigravity skills directory:
* **Global (All Workspaces):**
  ```bash
  ~/.gemini/config/skills/flutterfolio/SKILL.md
  ```
* **Project-Specific:**
  ```bash
  <your-project>/.agents/skills/flutterfolio/SKILL.md
  ```

### Option 2: Clone Directly
```bash
git clone https://github.com/mina-nasralla/flutterfolio.git ~/.gemini/config/skills/flutterfolio
```

### Option 3: Run via Antigravity Prompt
Simply ask your autonomous agent:
> *"Run FlutterFolio on my Flutter project at `<PROJECT_PATH>` and integrate the results into my portfolio at `<PORTFOLIO_PATH>`"*

---

## 👨‍💻 Creator & Maintainer

Crafted with high engineering standards by **Mina Magdy (Mina Nasralla)** — Senior Flutter Engineer & AI Systems Developer.

<p align="left">
  <a href="https://mina-nasralla.github.io/portfolio/"><img src="https://img.shields.io/badge/Portfolio-mina--nasralla.github.io-gold?style=for-the-badge&logo=googlechrome&logoColor=black" alt="Portfolio" /></a>
  <a href="https://github.com/mina-nasralla"><img src="https://img.shields.io/badge/GitHub-@mina--nasralla-181717?style=for-the-badge&logo=github&logoColor=white" alt="GitHub" /></a>
  <a href="https://www.linkedin.com/in/mina-magdy-a71946221/"><img src="https://img.shields.io/badge/LinkedIn-Mina_Magdy-0077b5?style=for-the-badge&logo=linkedin&logoColor=white" alt="LinkedIn" /></a>
</p>

---

## 🌟 Show Your Support
If **FlutterFolio** saved you time or elevated your Flutter portfolio presentation, please give it a **Star ⭐** on GitHub!

---

## 📄 License
This project is open-source and licensed under the [MIT License](LICENSE).
