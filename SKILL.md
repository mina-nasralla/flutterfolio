---
name: flutterfolio
version: 1.4.0
description: End-to-end autonomous Flutter portfolio generation skill (FlutterFolio). Ingests and analyzes any Flutter project codebase, discovers 100% of screens and user flows, runs live application automation across Mobile, Tablet, and Web/Desktop viewports, captures genuine screenshots across every discovered route, detects responsive overflow issues, detects/reuses existing GitHub Pages live demos cleanly without duplicate repos, validates image integrity, renders lossless high-DPI styled executive PDF reports (with colored headings, formatted tables, embedded crisp screenshots, and Mermaid v11 vector diagrams) alongside Markdown deliverables, synthesizes complete professional portfolio assets, and autonomously ingests/adapts personal portfolios (HTML, React/Next.js, Vue, Astro, Flutter Web) with theme-matched interactive multi-device live simulators and visual flows (Stage 9).
---

# FlutterFolio `v1.4.0` — Unified Automation Skill (Theme-Adaptive Personal Portfolio Ingestion & Live Test Injection Edition)

## Overview
`FlutterFolio` (`flutterfolio`) is an end-to-end, fully automated skill that unites:
1. **Deep Codebase Ingestion & Discovery**: Static inspection of architectural patterns, BLoC/Provider/Riverpod state managers, route tables, navigation hierarchies, user roles, backend models, and responsive layout structures without manual declarations.
2. **Real App Automation (`flutter-skill`)**: Direct orchestration of the real Flutter application using the Dart VM Service Protocol, Chrome DevTools Protocol (CDP) WebSocket bridge, and Playwright automation, operating the real UI (tapping buttons, entering text, navigating tabs).
3. **Multi-Device Responsive Screen Capture (3 Form Factors)**:
   - **Mobile** (`390 x 844 px`, portrait, DPR `2.0x`).
   - **Tablet Portrait** (`1024 x 1366 px`, DPR `2.0x`) & **Tablet Landscape** (`1366 x 1024 px`, DPR `2.0x`).
   - **Web / Desktop** (`1440 x 900 px`, DPR `1.0x` or `1.25x`).
4. **Responsive Integrity & Overflow Audit**: Detection of `RenderFlex` overflow errors, clipped text, unadapted drawer/sidebar layouts, and broken constraints across viewports. High-resolution side-by-side comparison compositions are produced automatically via the built-in comparison compositor.
5. **Interactive Live Application Demo Generation**: Launching, packaging, and delivering a real, working Flutter Web application demo preserving authentic routing, UI transitions, forms, dialogs, and state management, complete with safe demo accounts, seeded data, and launch guides.
6. **Portfolio Asset Synthesis**: Automatic compilation of case studies, multi-device screen galleries, Mermaid user flows, technical breakdowns, responsive comparison matrices, and interactive presentation showcases.
7. **Personal Portfolio Auto-Integration & Live Test Injection (Stage 9)**: Theme-adaptive ingestion of personal portfolio codebases (`PORTFOLIO_PATH`) across HTML, React/Next.js, Vue, Astro, or Flutter Web, extracting design system tokens (colors, fonts, borders, dark/light theme), non-destructively upserting target project entries (preserving custom text, problem solved, tools), and injecting theme-matched interactive multi-device test modals and inline tabbed simulators (`portfolio_integration_snippet.js` & `portfolio_embed_simulator.html`) allowing visitors to test live Flutter apps directly inside the portfolio without leaving.

---

## Input Parameters
The skill operates with **one primary** and **one optional secondary** parameter:
- `PROJECT_PATH` (**Mandatory**): The absolute file system path to the target Flutter project (e.g., `E:\FlutterProjects\my_application`).
- `PORTFOLIO_PATH` (**Optional**): The absolute file system path to the user's personal portfolio website/application codebase (e.g., `D:\Dev\my-portfolio`).
  - If `PORTFOLIO_PATH` is not provided upfront, the agent automatically triggers the Stage 9 interactive question gate (`ask_question`) asking whether to ingest and inject the live demo into their portfolio.

---

## Mandatory 9-Stage Pipeline (Strict Execution Order)
Every invocation of `FlutterFolio` MUST sequentially execute all 9 stages without skipping:
1. `Stage 1: Architectural & Static Discovery`
2. `Stage 2: Codebase Demo Pre-Inspection`
3. `Stage 3: Isolated Local Demo Branch Protocol (Mandatory ask_question Gate)`
4. `Stage 4: Playwright & flutter-skill Automation & 100% Canvas Route Sweep`
5. `Stage 5: Responsive Integrity & Overflow Audit`
6. `Stage 6: Isolated GitHub Deployment (Mandatory ask_question Gate)`
7. `Stage 7: Dynamic Initial Route Resolution & Template Hardening`
8. `Stage 8: Portfolio Synthesis & Lossless Executive PDF Rendering`
9. `Stage 9: Personal Portfolio Auto-Integration & Live Test Injection (Mandatory ask_question Gate)`

> [!CAUTION]
> **DO NOT STOP AT STAGE 8:** You are strictly forbidden from concluding the conversation or delivering the final report after Stage 8 without executing Stage 9. If `PORTFOLIO_PATH` was not provided in the user's initial prompt, you MUST call `ask_question` at Stage 9!

---

## Directory Output Contract
The skill generates and writes all deliverables directly inside the target project:
```text
<PROJECT_PATH>/portfolio_assets/
├── Portfolio_Complete_Dossier.pdf  # Unified executive A4 PDF combining all analyses, flows & reports
│
├── analysis/
│   ├── project_analysis.md/.pdf    # Comprehensive project vision, domain & architecture (MD + PDF)
│   ├── screens_inventory.md/.pdf   # Complete table of 100% discovered screens & routes (MD + PDF)
│   ├── features_inventory.md/.pdf  # Classified inventory of features and status (MD + PDF)
│   ├── architecture_analysis.md/.pdf # Detailed technical architecture & state management (MD + PDF)
│   └── user_flows.md/.pdf          # Documented user journeys with step-by-step actions (MD + PDF)
│
├── screenshots/
│   ├── raw/                        # Original captures across all routes from the live app
│   ├── organized/                  # Numbered, categorised captures ready for portfolio display
│   └── screenshot_index.md/.pdf    # Mapping table of images to flows, states, and resolutions
│
├── responsive/
│   ├── mobile/                     # 390x844 mobile viewport genuine captures (all screens)
│   ├── tablet/
│   │   ├── portrait/               # 1024x1366 tablet portrait genuine captures (all screens)
│   │   └── landscape/              # 1366x1024 tablet landscape genuine captures (all screens)
│   ├── web/                        # 1440x900 desktop / web genuine captures (all screens)
│   ├── comparisons/                # Side-by-side multi-device comparison compositions (2400x1350 PNG)
│   └── responsive_report.md/.pdf   # Layout adaptation audit, overflows, and shifts (MD + PDF)
│
├── interactive_demo/
│   ├── README.md/.pdf              # Complete guide to launching and running the live demo
│   ├── demo_config.json            # Dynamic initial route, showcase metadata, and deployment URLs
│   ├── test_accounts.md/.pdf       # Pre-seeded credentials and sandbox accounts
│   ├── run_demo.bat                # 1-click local launch script for Windows
│   └── run_demo.sh                 # 1-click local launch script for Unix/macOS
│
├── scripts/
│   ├── generate_pdfs.py            # Styled executive PDF renderer (Markdown/Tables/Mermaid -> A4 PDF)
│   ├── generate_comparisons.py     # Automated side-by-side comparison compositor (Pillow + Playwright)
│   ├── deploy_gh_pages.bat         # 1-click automated GitHub Pages deployer (Code Protection Mode)
│   ├── deploy_gh_pages.sh          # 1-click automated GitHub Pages deployer for Unix/macOS
│   ├── run_demo.bat                # Root convenience launcher (Windows)
│   └── run_demo.sh                 # Root convenience launcher (Unix/macOS)
│
├── deploy_gh_pages.bat             # Root symlink/copy for instant access
├── deploy_gh_pages.sh              # Root symlink/copy for instant access
├── DEPLOYMENT_GUIDE.md/.pdf        # Complete online hosting guide (GitHub Pages, Vercel, Netlify)
├── vercel.json                     # Instant 1-click Vercel deployment configuration
├── netlify.toml                    # Instant 1-click Netlify deployment configuration
├── index.html                      # Root redirect forwarding to live_demo.html
│
├── flows/
│   ├── flow_01.mmd/.pdf            # Mermaid diagram of primary user flow (Vector SVG in PDF)
│   ├── flow_02.mmd/.pdf            # Mermaid diagram of secondary/exploration flow (Vector SVG in PDF)
│   └── ...                         # Additional discovered user journeys
│
├── portfolio/
│   ├── project_overview.md/.pdf    # Executive product overview and value proposition (MD + PDF)
│   ├── case_study.md/.pdf          # In-depth technical case study (MD + PDF)
│   ├── screen_gallery/
│   │   ├── README.md               # Visual gallery linking screenshots with screen specifications
│   │   └── README.pdf              # Visual gallery PDF with embedded screenshots
│   ├── user_journeys/
│   │   ├── README.md               # Step-by-step visual progression through key app flows
│   │   └── README.pdf              # Step-by-step visual progression PDF
│   └── presentations/
│       ├── live_demo.html          # Multi-device responsive simulator with auto-fit & loading UX
│       └── showcase_presentation.html # 100% data-driven interactive dark-mode portfolio viewer
│
└── reports/
    ├── execution_report.md/.pdf    # Pass/fail audit of all executed journeys and steps (MD + PDF)
    ├── screenshot_validation.md/.pdf # Image integrity, coverage %, and rendering quality gate (MD + PDF)
    └── limitations.md/.pdf         # Documented runtime environment constraints (MD + PDF)
```

Additionally, when **Stage 9** is activated, assets and embed components are staged cleanly inside the user's personal portfolio codebase:
```text
<PORTFOLIO_PATH>/
├── public/projects/<project_slug>/           # High-DPI screenshots, matrices, and user flows
│   ├── comparison_home.png                   # 2400x1350 multi-device comparison matrix
│   ├── mobile/                               # 390x844 responsive captures
│   ├── tablet/                               # 1024x1366 portrait & 1366x1024 landscape captures
│   └── web/                                  # 1440x900 desktop / web captures
├── public/assets/flutterfolio/
│   ├── portfolio_integration_snippet.js     # Drop-in Web Component, Modal & Inline Tabbed injector
│   └── portfolio_embed_simulator.html       # Standalone theme-adaptive responsive simulator frame
└── <project_data_file>                       # (e.g., src/data/projects.ts or index.html) non-destructively updated
```

---

## 9-Stage Execution Protocol

### Stage 1: Codebase Ingestion & Structure Discovery
1. **Project Verification:**
   - Verify `pubspec.yaml`, dependencies, Flutter SDK version constraints, and project plugins.
   - Inspect `analysis_options.yaml` and run `flutter analyze --no-pub` to identify pre-existing warnings, deprecated members, or class modifier constraints.
2. **Directory & Module Mapping:**
   - Scan `lib/` recursively to map the directory structure and identify the architecture pattern (Feature-First, Clean Architecture, Layered, MVC/MVVM).
   - Locate the root application entry point (`lib/main.dart`), examining providers, themes, localizations, and initial routing.
3. **Core Dependencies Discovery:**
   - Detect state management (`flutter_bloc`, `provider`, `riverpod`, `get`, `mobx`).
   - Detect routing solutions (`go_router`, `auto_route`, declarative `MaterialPageRoute`, `GetMaterialApp`).
   - Detect backend and local databases (`firebase_core`, `cloud_firestore`, `supabase`, `hive`, `sqflite`, `shared_preferences`).
   - Detect internationalization (`flutter_localizations`, `easy_localization`, `intl`).
   - Detect responsive utilities (`LayoutBuilder`, `MediaQuery`, `ResponsiveBreakpoints`, `flutter_screenutil`).
4. **Web Compatibility Shimming & Native Guard Protocol:**
   - **Static Import Scan:** Scan `lib/` for native-only libraries (`dart:io`, `package:sqflite`, `package:path_provider`).
   - **Platform Guard Wrapping:** Where `Platform.isAndroid` or `Platform.isIOS` are used without web guards, wrap them during build staging with `kIsWeb` guards (`if (!kIsWeb && Platform.isAndroid)`).
   - **Native-Only Fallback Pipeline:** If deep native dependencies prevent Web compilation, automatically fallback to capturing Mobile and Tablet viewports via Android Emulator / ADB, and generate an interactive clickable screenshot prototype inside `live_demo.html` preserving full interactivity.

---

### Stage 2: Screen & User Journey Discovery
1. **Screen Inventory:**
   - Identify every distinct `StatelessWidget` and `StatefulWidget` serving as a screen, dialog, or drawer view.
   - For each screen, record: Screen Name, Dart File Path, Route/Navigation trigger, Key UI elements, and Required Authentication state.
2. **Feature Inventory:**
   - Catalog features into Core Features, User Features, Business Logic, System/Settings, and Integrations.
   - Classify features as *Fully Implemented* vs. *Partially Implemented / Scaffolding*.
3. **User Flow Discovery:**
   - Identify user personas (e.g., Customer, Cleaner, Admin, Dispatcher, Guest).
   - Map end-to-end user journeys based on navigation calls (`Navigator.push`, `context.go`, tab bars, bottom navigation bars).
   - Formulate prioritized flows:
     - `FLOW-01`: Core Navigation & Primary Dashboard Exploration.
     - `FLOW-02`: Deep Content / Catalog Exploration & Item Details.
     - `FLOW-03`: Personalization (Dark/Light Theming, Multi-language / RTL).
     - `FLOW-04`: Onboarding & Authentication Lifecycle.
4. **Auth Bypass & Seeded State Injection Protocol:**
   - Inspect auth guards (`go_router` redirects, `BlocListener<AuthBloc, AuthState>`, `StreamBuilder<User?>`).
   - For the interactive demo build, ensure that demo visitors are NOT blocked by mandatory login walls:
     - Either inject a pre-authenticated mock repository / demo session state into the root provider.
     - Or populate pre-filled demo account chips directly on the login screen for instant 1-click entry.
   - Document all credentials in `test_accounts.md`.
5. **Pre-Edit Demo Data Audit & Lightweight Interactive Seeding Protocol (Check Before Edit):**
   - **Rule — ALWAYS Check Existing Codebase Before Editing:** Before altering any repository, provider, service, or model file, thoroughly inspect `lib/`, `assets/`, and any existing `mock_*`, `seed_*`, `dummy_*`, or `sample_*` files to check if working offline demo/seed data already exists for all discovered user flows (`FLOW-01`..`FLOW-04`).
   - **If Rich Demo Data Already Exists & Works Offline:** Do NOT overwrite or duplicate existing mock data; reuse it directly during flow testing and Web build.
   - **If Demo Data is Missing OR Flows Fail Against Empty Databases / Blocking Cloud Init:**
     1. Obtain User Consent via the **Isolated Local Demo Branch Gate (`ask_question`)** in Stage 3 before modifying any code.
     2. **Safe-Boot Initialization Guard (`main.dart`):** Wrap blocking/crashing cloud/native initialization (`Firebase.initializeApp()`, `Supabase.initialize()`, `Hive`/`Isar`/`sqflite`, `.env` loaders, or `localhost` APIs) in a safe `try / catch` or inject a lightweight demo bootstrap on the `local-demo-<id>` branch so the app boots to the interactive UI in `< 2 seconds`.
     3. **In-Memory Stateful Demo Data (Just-Enough Interactive CRUD):** Do not leave static lists that fail when mutated. Seed **5–8 realistic, domain-authentic items per primary model** inside a mutable in-memory list/notifier at the Repository/Cubit/Provider level. Wire basic interactive actions (Add item, Toggle status/favorite, Delete item, Search/Filter, Switch Theme/Language, Open Item Details) to mutate that in-memory list and emit updated states immediately.
     4. **CORS-Safe Media & Avatar Assets:** Strictly ban external HTTP image URLs that fail Flutter Web CanvasKit/Wasm CORS checks. Always use existing local project assets (`assets/images/...`), inline SVG data URIs, `Icons` / `CircleAvatar` initials, or CORS-verified canvas placeholders.
     5. **1-Click Demo Role / Scenario Switcher & Hardware Bypass (`image_picker`, `file_picker`, `camera`, AI/ML Inference):** Inject 1-click **"Quick Demo Preset"** / **"Demo Sample"** chips on login or hardware-input screens so BOTH automated Playwright tests (`FLOW-01`..`FLOW-04`) and human visitors can test every flow end-to-end in one click without picking local files or hitting dead backends.
     6. Record seeded datasets in `portfolio_assets/interactive_demo/demo_config.json` (`"demoDataSeeded": true`) and `portfolio_assets/reports/limitations.md`.

---

### Stage 3: Live Application Launch & Automation Setup
1. **Prepare Output Directories:**
   - Create the standardized `portfolio_assets/` tree including `responsive/`, `interactive_demo/`, and `scripts/`.
2. **Isolated Local Demo Branch Protocol (Primary Source Protection — Replaces Risky In-Place Edits):**
   - **Mandatory User Consent Gate (`ask_question`):** Before modifying ANY source file inside `<PROJECT_PATH>` (to seed demo data, bypass auth, wrap `main.dart` safe-boot, disable `DevicePreview`, or clamp `flutter_screenutil`), the agent **MUST** call `ask_question`:
     ```json
     {
       "questions": [
         {
           "question": "This project needs interactive demo preparation (Demo Data / Safe-Boot / Auth Bypass / DevicePreview guard) for screenshot capture and Live Demo playback. Approve creating an isolated local Git demo branch so your primary branch remains 100% clean?",
           "options": [
             "(Recommended) Yes, create an isolated local branch (local-demo-<unique_id>) for safe demo preparation, then switch back to the original branch when done",
             "Use temporary in-place backups (.bak) on the current branch and restore original source files immediately afterward",
             "Do not modify any source code (capture screens strictly as-is)"
           ],
           "is_multi_select": false
         }
       ]
     }
     ```
   - **Option 1 — Conflict-Free Unique Branch Algorithm (Default/Recommended):**
     1. Record `ORIGINAL_BRANCH=$(git rev-parse --abbrev-ref HEAD)` and safely stash any uncommitted work (`git stash push -u -m "pre-portfolio-stash"` if `git status --porcelain` is non-empty).
     2. Generate a candidate branch name: `local-demo-<6_char_hex>` (e.g., `local-demo-a4f9c2`).
     3. **Collision Check Loop:** Check BOTH local refs (`git show-ref --verify --quiet "refs/heads/$CANDIDATE"`) AND remote heads (`git ls-remote --heads origin "$CANDIDATE"`). If already present, regenerate `<new_hex>` until 100% conflict-free.
     4. Checkout the isolated branch: `git checkout -b "$UNIQUE_DEMO_BRANCH"`.
     5. **Strict Local-Only Guarantee:** **NEVER** push `<UNIQUE_DEMO_BRANCH>` to `origin` unless the user explicitly asks to keep and push it. Once `flutter build web --release --no-tree-shake-icons` and all captures complete inside `portfolio_assets/`, commit the demo state locally on `<UNIQUE_DEMO_BRANCH>` (so the user can revisit/inspect it anytime) and immediately run `git checkout "$ORIGINAL_BRANCH"` (restoring any pre-existing stash), leaving the primary branch 100% untouched.
   - **Option 2 — Atomic `.bak` Fallback (When User Selects `.bak` or Project Has No `.git`):**
     - Create `.bak` copies prior to editing and enforce an atomic `try ... finally` restore block guaranteeing original source restoration immediately after build and capture finish.
3. **DevicePreview & ScreenUtil Desktop Guards:**
   - **DevicePreview Elimination:** Inspect `lib/main.dart` for `DevicePreview` wrappers or `builder: DevicePreview.appBuilder`. Ensure `enabled: false` on the `local-demo` branch so desktop/tablet viewports never render fake phone bezels.
   - **`flutter_screenutil` Desktop Guard:** If `flutter_screenutil` is detected with a mobile `designSize` (e.g., `375x812`), check whether Desktop (`1440x900`) and Tablet viewports scale text disproportionately. Document findings in `responsive_report.md` and enable `minTextAdapt: true` or responsive `designSize` clamping on the `local-demo` branch when needed.
4. **Environment & Subpath-Safe Web Compilation & Packaging:**
   - Inspect web support (`flutter devices`).
   - Build the production web bundle cleanly with icon preservation and subpath readiness:
     ```bash
     flutter build web --release --no-tree-shake-icons --base-href "./"
     ```
   - **Mandatory Packaging to `interactive_demo/web/`:**
     Copy the entire compiled web output directly into `portfolio_assets/interactive_demo/web/`:
     ```bash
     mkdir -p portfolio_assets/interactive_demo/web
     cp -R build/web/* portfolio_assets/interactive_demo/web/
     ```
   - **Packaging Verification Gate:** Assert `portfolio_assets/interactive_demo/web/index.html` exists and is non-empty before proceeding to Stage 4. Never leave `interactive_demo/web/` empty.
5. **Semantics Activation & Infinite Animation Stabilization Protocol:**
   - **Semantics Trigger:** Immediately after Flutter Web canvas mounts, dispatch a click to `flt-semantics-placeholder, [aria-label="Enable accessibility"]` (or inject `SemanticsBinding.instance.ensureSemantics()` on `local-demo`), then use the deterministic selector hierarchy:
     - **Level 1:** Accessibility tree (`aria-label`, `role="button"`, `role="textbox"`).
     - **Level 2:** Dart VM Service Protocol widget finder via `flutter-skill`.
     - **Level 3:** Proportional coordinate calculation.
   - **Infinite Animation Stabilization:** Never hang Playwright captures on `networkidle` or infinite `Lottie`, `Shimmer`, or `CircularProgressIndicator` loops. Wait for semantics tree attachment + a deterministic render settle delay (`800–1200ms`) after state emission before calling `page.screenshot()`.

---

### Stage 4: Multi-Device Responsive Screen Capture (100% Route Coverage Sweep)
Never resize mobile images to fabricate tablet/desktop views, and **never stop after capturing only a handful (`7–8`) of primary tabs**:

0. **Mandatory 100% Route & Screen Coverage Sweep (`Coverage Gate = 100%`):**
   - Cross-reference every route (`GoRouter`, `MaterialApp.routes`, `Navigator.push` targets) and every screen/tab/dialog cataloged in `analysis/screens_inventory.md`.
   - Programmatically drive navigation through **100% of discovered screens** (not just bottom-nav tabs: also item-detail views, create/edit modals, drawers, filter sheets, and settings screens).
   - For deep sub-routes that require query/path params (e.g., `/item/:id`), use IDs from the seeded in-memory CRUD list (`demo_config.json`) or navigate directly via `#/route`.
   - Before exiting Stage 4, verify `captured_screens == 100% of screens_inventory.md` (documenting any intentionally hardware-blocked screen in `reports/limitations.md`).
1. **Mobile Viewport Capture:**
   - Viewport: `390 x 844 px`, DPR `2.0`, `mobile: true`.
   - Capture every discovered screen/route and store in `portfolio_assets/responsive/mobile/` and `screenshots/raw/`.
2. **Tablet Portrait & Landscape Capture:**
   - Tablet Portrait: `1024 x 1366 px`, DPR `2.0`, `mobile: true`.
   - Tablet Landscape: `1366 x 1024 px`, DPR `2.0`, `mobile: true`.
   - Inspect navigation drawer vs. permanent rail/bar transitions.
   - Capture every discovered screen/route and store in `portfolio_assets/responsive/tablet/portrait/` and `tablet/landscape/`.
3. **Web / Desktop Viewport Capture:**
   - Viewport: `1440 x 900 px`, DPR `1.0` or `1.25`, `mobile: false`.
   - Ensure `DevicePreview` is disabled so desktop canvas renders naturally at full width with native sidebars and high-density data tables.
   - Capture full-width layout, multi-column grids, desktop sidebars, and data tables across all routes.
   - Store in `portfolio_assets/responsive/web/`.
4. **Automated Side-by-Side Comparison Compositor (3 or 4 Viewports + Arabic RTL):**
   - Execute `scripts/generate_comparisons.py` to composite matching Desktop, Tablet Landscape (optional `--tablet-landscape`), Tablet Portrait, and Mobile screenshots into high-resolution 2400x1350 matrices:
     ```bash
     python scripts/generate_comparisons.py \
       --desktop portfolio_assets/responsive/web/home.png \
       --tablet-landscape portfolio_assets/responsive/tablet/landscape/home.png \
       --tablet portfolio_assets/responsive/tablet/portrait/home.png \
       --mobile portfolio_assets/responsive/mobile/home.png \
       --output portfolio_assets/responsive/comparisons/comparison_home.png \
       --title "Home Dashboard — Multi-Device Responsive Matrix"
     ```
   - Features rounded device cards, resolution pills, subtle shadows, verified zero-overflow badges, and automatic Arabic RTL shaping (`arabic_reshaper` + `python-bidi` in Pillow, or automatic Playwright HarfBuzz fallback when Arabic glyphs `[\u0600-\u06FF]` are detected).

---

### Stage 5: Responsive Integrity & Overflow Audit
1. **Overflow & Constraint Inspection:**
   - Inspect the browser console and Flutter logs during viewport shifts for `A RenderFlex overflowed by ... pixels`.
   - Check for clipped text, wrapped action buttons, or unreachable UI controls.
2. **Layout Adaptation Verification:**
   - Confirm whether the layout gracefully adapts (e.g., BottomNavBar on Mobile -> Permanent Navigation Rail/Drawer on Desktop).
   - Document all responsive behaviors, successes, and flaws in `portfolio_assets/responsive/responsive_report.md`.

---

### Stage 6: Interactive Live Application Demo Delivery & Deployment Checkpoint

#### Pre-Flight Existing Demo Repo & GitHub Pages Verification (Time-Saver Gate — Run First):
Before creating repositories or pushing a new Web release — especially if `portfolio_assets/` was previously deleted and the skill is re-run on the same project — **check EVERY available signal** to verify whether a live GitHub Pages demo already exists:
1. **Canonical Slug Priority:** Derive the demo repo slug deterministically from `pubspec.yaml` (`name:`), parent `.git` `origin` repo name (`<parent_repo>-demo`), and `demo_config.json` (`appName`), so the target name stays identical across runs even after deleting `portfolio_assets/`.
2. **Multi-Method GitHub Lookup (`gh CLI` / REST API / `git`):** Query `gh api "user/repos?per_page=100&type=owner"` (or `GET https://api.github.com/user/repos?per_page=100&type=owner`) matching any public `*-demo` repository across normalized candidate tokens (`<pubspec_name>`, `<parent_repo>`, `<app_name>`, hyphenless variants like `cleaningapp-demo` vs `cleaning-app-demo`), and check `GET /repos/<owner>/<demo_repo>/pages` (or `https://<owner>.github.io/<demo_repo>/`) to confirm if GitHub Pages is **already LIVE**.
3. **Never Create Duplicate `-demo` Repos / Reuse Already-Live GitHub Pages:**
   - If an existing live GitHub Pages site (`https://<owner>.github.io/<demo_repo>/`) is found, surface its live URL directly inside `ask_question` and prioritize reusing it (`DEPLOY_REUSE_IF_LIVE=1`, skipping build/push entirely to save time and immediately injecting the verified URLs into reports/presentations), OR updating that exact same `<demo_repo>` in place (`git push --force`) if the user explicitly wants to publish new code changes.

#### Mandatory Interactive Deployment Gate (`ask_question`):
Prior to executing remote deployment or cloud staging, the agent **MUST** call the `ask_question` tool to determine the user's desired deployment scope:
```json
{
  "questions": [
    {
      "question": "Which deployment and live preview scope would you like for this project?",
      "options": [
        "(Recommended — Fast if already live) Check for an existing GitHub Pages demo and reuse its live URL immediately to save time, or auto-create/deploy <project>-demo",
        "Rebuild and update the existing public GitHub Pages demo repository in place (or create it if not yet deployed)",
        "Stage deployment bundle and scripts only without pushing now (generate dist_gh_pages and deploy_gh_pages scripts for later upload)",
        "Generate local screenshots, reports, PDFs, and portfolio showcase only without GitHub deployment"
      ],
      "is_multi_select": false
    }
  ]
}
```

#### Execution Branches based on User Selection:
- **Branch A1: Fast Reuse of Already-Live GitHub Pages (`DEPLOY_REUSE_IF_LIVE=1`):**
  - Execute `DEPLOY_AUTO_YES=1 DEPLOY_REUSE_IF_LIVE=1 DEPLOY_DRY_RUN=0 deploy_gh_pages.bat` (or `.sh`) when the pre-flight check confirms `https://<owner>.github.io/<demo_repo>/` is already live and the user wants zero redundant rebuild/re-push.
  - Skips staging (`[2/5]`), `git commit` (`[4/5]`), `git push` (`[5/5]`), and `POST /pages`, immediately injects the existing verified live URLs into `live_demo.html`, `showcase_presentation.html`, `demo_config.json`, and `README.md`, and verifies HTTP `200` on the existing live site.
- **Branch A2: Full Zero-Touch GitHub Deployment / In-Place Update (Dual Engine):**
  1. **Complete Web Bundle Staging & Anti-404 Integrity Protocol (Mandatory Git Isolation):**
     - **CRITICAL ANTI-404 RULE:** A deployment repository must NEVER contain only presentation HTML files (`live_demo.html`, `showcase.html`). The live simulator iframe points to `./index.html`. If the compiled Flutter Web release is not copied, visitors will see **"404 File not found"** inside the simulator frame!
     - Stage the complete bundle into `portfolio_assets/dist_gh_pages/`:
       ```bash
       mkdir -p portfolio_assets/dist_gh_pages
       # 1. Sync entire compiled web application (index.html, main.dart.js, flutter_bootstrap.js, assets/, canvaskit/):
       cp -R build/web/* portfolio_assets/dist_gh_pages/ || cp -R portfolio_assets/interactive_demo/web/* portfolio_assets/dist_gh_pages/
       # 2. Add simulator and showcase presentation pages:
       cp portfolio_assets/portfolio/presentations/live_demo.html portfolio_assets/dist_gh_pages/live_demo.html
       cp portfolio_assets/portfolio/presentations/showcase_presentation.html portfolio_assets/dist_gh_pages/showcase.html
       cp portfolio_assets/interactive_demo/demo_config.json portfolio_assets/dist_gh_pages/demo_config.json
       touch portfolio_assets/dist_gh_pages/.nojekyll
       ```
     - **Mandatory Pre-Push Build Integrity Assertion (Unskippable Gate):**
       Before running `git commit` or `git push`, the agent MUST verify:
       - `test -f portfolio_assets/dist_gh_pages/index.html` (Must exist and be > 500 bytes).
       - `test -f portfolio_assets/dist_gh_pages/main.dart.js` OR `test -f portfolio_assets/dist_gh_pages/flutter_bootstrap.js` (Must exist and be > 100 KB).
       - `test -d portfolio_assets/dist_gh_pages/assets` (Must exist).
       - `test -f portfolio_assets/dist_gh_pages/live_demo.html` (Must exist).
       - `test -f portfolio_assets/dist_gh_pages/.nojekyll` (Must exist).
       - Zero `.dart` files exist inside `dist_gh_pages/`.
       **FATAL ABORT:** If `dist_gh_pages/index.html` is missing, **DO NOT COMMIT AND DO NOT PUSH!** Immediately re-run `flutter build web --release --no-tree-shake-icons --base-href "/<project_name>-demo/"` and copy `build/web/*` into `dist_gh_pages/` before committing.
     - Initialize an isolated `.git` boundary inside `dist_gh_pages/` (`git init -b gh-pages`).
     - Export `GIT_DIR="$DIST_DIR/.git"` and `GIT_WORK_TREE="$DIST_DIR"` and assert `git rev-parse --show-toplevel` equals `dist_gh_pages/` so Git **never** walks up to `<PROJECT_PATH>/.git`.
     - Verify `<PROJECT_PATH>/.git` remains 100% untouched (zero commits, zero new branches, zero remote changes).
  2. **Dual-Engine Authentication & In-Flight Interactive Sign-In Fallback (CRITICAL):**
     - **NEVER fail or stop solely because `gh CLI` is missing!** Always use a Dual-Engine approach:
       - **Engine 1 (`gh CLI`):** Check `gh auth status`. If authenticated, use `gh repo view`, `gh repo create --public`, and `gh api`.
       - **Engine 2 (`GitHub REST API via git credential fill` — Mandatory Fallback):** If `gh CLI` is missing or unauthenticated, retrieve the user's already-authenticated GitHub OAuth token strictly **in-memory** (never writing tokens to disk or logs!) via Git's official helper (`git credential fill` with `protocol=https`, `host=github.com`, `GCM_INTERACTIVE=never`). Note for Windows PowerShell: set `[Console]::InputEncoding = [System.Text.Encoding]::ASCII` to avoid UTF-8 BOM rejection, and `[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12`. Verify via `GET https://api.github.com/user`.
     - **In-Flight Interactive Sign-In Prompt + Source Code Reassurance (When Unauthenticated):**
       - If **neither** Engine 1 nor Engine 2 has an active GitHub token yet, **do NOT abort and tell the user to set things up later in a separate manual step!**
       - Instead, immediately display a clear reassurance message BEFORE triggering the browser sign-in window:
         > **"Security Notice Before GitHub Sign-In:** ONLY the **compiled Web Release build (`0` `.dart` source files)** will be uploaded to a standalone public demo repository (`<project_name>-demo`). **Your original Dart source code (`lib/`) remains 100% private and untouched** on your machine and private repository—it will never be pushed to GitHub."
       - Immediately launch the 1-click browser OAuth sign-in flow (`gh auth login --web -p https` if `gh` is present, OR `GCM_INTERACTIVE=always` `git credential fill` for `protocol=https`, `host=github.com` which pops up GitHub's native "Sign in with Browser" modal).
       - Once the user completes sign-in in the browser window, immediately proceed with Engine 2 / Engine 1 to create `<project_name>-demo`, push `dist_gh_pages/`, enable Pages, and inject live URLs seamlessly in the same execution run.
     - You may execute `DEPLOY_AUTO_YES=1 DEPLOY_DRY_RUN=0 deploy_gh_pages.bat` (Windows) or `deploy_gh_pages.sh` (Unix/macOS), which natively implements Engine 1, Engine 2, and the In-Flight Sign-In Reassurance Gate automatically.
  3. **Private Repository Detection & Standalone Public `-demo` Repo Creation:**
     - **Never** blindly push to the parent project's `remote.origin.url`.
     - Inspect target or parent repository visibility via Engine 1 (`gh repo view <owner>/<repo> --json isPrivate`) or Engine 2 (`GET https://api.github.com/repos/<owner>/<repo>` checking `.private`).
     - If `isPrivate: true` (or if target matches `<PROJECT_PATH>` origin): Display a clear warning and **NEVER** change source repo visibility or push `gh-pages` to it.
     - Instead, verify or automatically create a standalone **PUBLIC** repository `<project_name>-demo`:
       - Engine 1: `gh repo create <project_name>-demo --public --description "Interactive Live Demo & Portfolio Showcase for <project_name>"`
       - Engine 2: `POST https://api.github.com/user/repos` with JSON `{"name": "<project_name>-demo", "private": false, "auto_init": false, "description": "..."}`.
     - Confirm `<owner>/<project_name>-demo` is `--public` (required by GitHub Pages on free accounts).
  4. **Subpath Base-Href Rewrite, Compiled-Only Push & GitHub Pages Activation:**
     - Automatically rewrite `<base href="...">` inside `dist_gh_pages/index.html` to `<base href="/<project_name>-demo/">` before committing so `flutter_bootstrap.js`, `main.dart.js`, `FontManifest.json`, and `assets/` never 404 on GitHub Pages subpaths.
     - Push ONLY the contents of `dist_gh_pages/` (compiled web build + `live_demo.html` + `showcase.html` + `demo_config.json` + `.nojekyll`, asserting zero `.dart` source files) to branch `gh-pages`.
     - Keep root-level `deploy_gh_pages.bat`, `deploy_gh_pages.sh`, `run_demo.bat`, and `run_demo.sh` 100% synchronized with `scripts/`.
     - Enable GitHub Pages automatically via Engine 1 (`gh api repos/{owner}/{project_name}-demo/pages -X POST -f source[branch]=gh-pages -f source[path]=/`) OR Engine 2 (`POST https://api.github.com/repos/{owner}/{project_name}-demo/pages` with `{"source": {"branch": "gh-pages", "path": "/"}}`), verifying HTTP 200/201 (or 409 if already enabled).
  5. **Permanent URL Injection & Dual-Route Smoke Test Verification:**
     - Compute and inject permanent `https://<owner>.github.io/<project_name>-demo/...` URLs into `live_demo.html`, `showcase_presentation.html`, `demo_config.json`, and `README.md`.
     - **Mandatory Dual-Route HTTP & Iframe Smoke Test:** Probe BOTH endpoints to confirm HTTP 200 OK:
       1. `https://<owner>.github.io/<project_name>-demo/live_demo.html` (HTTP 200 OK)
       2. `https://<owner>.github.io/<project_name>-demo/index.html` (HTTP 200 OK — Assert NOT 404!)
       3. Use Playwright to navigate to `live_demo.html`, locate the `#appFrame` iframe, and assert `frame.url()` does NOT return a 404 and the Flutter canvas / semantics tree (`flt-semantics-placeholder`) mounts with zero unhandled console errors.
  6. **Cleanup Helper Rule (Stray Branch Removal on Private Parent Repo):**
     - If an earlier deployment accidentally pushed a stray `gh-pages` branch to the parent private source repository, remove it cleanly from `<PROJECT_PATH>` while keeping the parent repository Private:
       ```bash
       # Execute inside <PROJECT_PATH> (parent source repository):
       git push origin --delete gh-pages
       git branch -D gh-pages
       ```

- **Branch B: Manual / Staged Only (Bundle & Deployment Scripts Without Pushing):**
  1. Compile the production web release and package `portfolio_assets/interactive_demo/web/`.
  2. Stage the distribution bundle into `portfolio_assets/dist_gh_pages/`.
  3. Generate turnkey 1-click deployers: `deploy_gh_pages.bat`, `deploy_gh_pages.sh`, `DEPLOYMENT_GUIDE.md`, `vercel.json`, and `netlify.toml`.
  4. Provide local preview scripts (`run_demo.bat` on port 5055).
  5. Do NOT initiate any remote Git push or GitHub repository creation. The user runs `deploy_gh_pages.bat` whenever they are ready.

- **Branch C: Local Assets Only (Screenshots, PDFs & Reports Only):**
  1. Skip web distribution staging and remote GitHub deployment entirely.
  2. Focus deliverables strictly on verified multi-device screenshots (Mobile, Tablet, Desktop), comparison compositions, Mermaid user flows, technical case study, and executive reports.

---

### Stage 7: Dynamic Initial Route Resolution & Template Hardening

1. **Dynamic Route Resolution Protocol:**
   - **No Hardcoded Routes:** Eliminates hardcoded `#/dashboard` across all templates, scripts, and documentation.
   - Initial routes are resolved dynamically:
     1. URL Query Parameter: `?route=/my-route` or `?route=my-route`.
     2. `demo_config.json` configuration property `initialRoute`.
     3. Clean default fallback: root `./index.html` or `/`.
2. **Anti-White Screen Local Server Protocol (`file://` vs `http://`):**
   - Modern browsers enforce strict security policies blocking `fetch()` requests on the `file://` protocol. Because Flutter Web relies on `fetch()` to load `FontManifest.json`, `main.dart.js`, and Wasm bundles, opening `index.html` directly via `file:///` triggers a blank white screen.
   - `run_demo.bat` (Windows) and `run_demo.sh` (Unix/macOS) serve from `portfolio_assets/` on port `5055`, ensuring CORS compliance and instant Wasm execution.
   - Include a 1-second initialization delay in launch scripts to ensure server socket readiness before triggering the browser.
3. **Interactive Multi-Device Simulator (`live_demo.html`):**
   - Features 4 exact device presets:
     - `Desktop (1440×900)`
     - `iPad Pro (1366×1024)`
     - `iPad Portrait (1024×1366)`
     - `iPhone 14 (390×844)`
   - **Dynamic Auto-Fit Scaler:** Client-side CSS transform auto-scaling (`scaleX/scaleY`) ensuring tall devices fit the monitor without clipping or hidden controls.
   - **Loading Skeleton Overlay:** Smooth loading spinner overlay on the iframe dismissing automatically when the Flutter canvas mounts.
   - **Intelligent Protocol Detection:** If opened via `file://`, probes `http://127.0.0.1:5055` every 1.5s and displays a clean English guidance card with 1-click launch instructions.

---

### Stage 8: Portfolio Synthesis & Showcase Presentation
Synthesize the verified analysis, responsive captures, and interactive demo into professional engineering assets:
1. **`project_overview.md`**: Executive summary, target audience, problem solved, and technical stack.
2. **`case_study.md`**: Deep-dive software case study detailing architecture decisions, state management trade-offs, RTL/LTR adaptation, responsive multi-device design, and performance optimizations.
3. **`screen_gallery/README.md`**: Visual gallery linking high-DPI screenshots with screen specifications across Mobile, Tablet, and Desktop (use max 2–3 images per Markdown table row or standalone full-width embeds so PDF zoom remains razor-sharp).
4. **`user_journeys/README.md`**: Step-by-step visual walkthrough combining modern Mermaid diagrams with live multi-device screenshots.
5. **`flows/*.mmd`**: Standalone Mermaid diagrams for each major flow.
6. **`presentations/showcase_presentation.html` (100% Data-Driven from `demo_config.json`):** Premium dark-mode HTML presentation with **zero hardcoded project strings**, dynamically hydrated from `interactive_demo/demo_config.json` (and optional inline `window.__PORTFOLIO_CONFIG__` fallback):
   - Expand `interactive_demo/demo_config.json` to follow this exact schema:
     ```json
     {
       "appName": "<Discovered App Name>",
       "tagline": "<Project Subtitle / Domain Badge>",
       "description": "<Concise Executive Architecture Description>",
       "initialRoute": "/",
       "techStack": ["Flutter", "Dart", "GoRouter", "BLoC"],
       "metrics": [
         { "value": "12", "label": "Discovered Screens" },
         { "value": "0", "label": "RenderFlex Overflows" },
         { "value": "4", "label": "Device Viewports" },
         { "value": "< 2s", "label": "Interactive Boot" }
       ],
       "screens": [
         { "id": "home", "title": "Home Dashboard", "description": "Primary multi-column workspace" }
       ],
       "comparisons": [
         {
           "title": "Home Responsive Adaptation",
           "description": "Mobile stacked cards expanding cleanly to desktop rail.",
           "image": "../../responsive/comparisons/comparison_home.png"
         }
       ],
       "themes": [
         { "title": "Light Mode", "subtitle": "Default Theme", "image": "../../screenshots/organized/01_light.png" },
         { "title": "Dark Mode", "subtitle": "High Contrast", "image": "../../screenshots/organized/02_dark.png" },
         { "title": "Arabic (RTL)", "subtitle": "Mirrored Layout", "image": "../../screenshots/organized/03_rtl.png" }
       ]
     }
     ```
   - Dynamically populates brand initials/title, hero copy, tech stack pills, metrics grid, `#screenSelect` viewer options, `#comparisons` cards, `#themes-rtl` gallery (auto-hidden if `<= 1` theme), and live simulator/app links.
7. **`reports/execution_report.md` & `reports/limitations.md`**: Comprehensive test audit, responsive report summary, and environment notes.
8. **Executive Styled PDF Synthesis (`scripts/generate_pdfs.py` — Mandatory Dual-Format Deliverables):**
   - Execute `python scripts/generate_pdfs.py --root portfolio_assets` after all `.md` and `.mmd` files are finalized.
   - Automatically generates a cleanly styled, print-ready A4 `.pdf` alongside **every** `.md` report, analysis, feature inventory, case study, gallery, and standalone `.mmd` flow file, plus a unified `Portfolio_Complete_Dossier.pdf` binder at `portfolio_assets/`.
   - **Visual Formatting Standards Enforced:** Compact gradient cover header without orphan page breaks, accent-colored `H1/H2/H3` headings, styled GFM tables (dark slate headers, alternating zebra rows, zero CSS shadow/overflow rasterization so screenshots remain lossless and sharp at 400%+ zoom), vector SVG rendering of Mermaid diagrams (`mermaid@11` rounded modern palette + auto-scaled card framing that never splits across pages), and full Arabic RTL + English LTR typography.

> [!IMPORTANT]
> **MANDATORY TRANSITION TO STAGE 9:**
> Immediately after executing `scripts/generate_pdfs.py` and verifying the PDF deliverables, the agent **MUST PROCEED DIRECTLY TO STAGE 9**.
> **DO NOT** output the final user summary report or end the execution at Stage 8. You must either execute Stage 9 (if `PORTFOLIO_PATH` was supplied) OR halt and call `ask_question` via the Stage 9 Interactive Gate below.

---

### Stage 9: Personal Portfolio Auto-Integration & Theme-Adaptive Live Test Injection

#### Step 9.0: Smart Portfolio Candidate Auto-Discovery & Interactive Gate (`ask_question`)

1. **Autonomous Portfolio Discovery:**
   - Prior to asking, the agent MUST proactively inspect adjacent and parent directories of `<PROJECT_PATH>` for potential portfolio codebases:
     - Check parent directory: `dirname("<PROJECT_PATH>")` (e.g. `E:\New folder\`).
     - Scan for sibling directories containing `portfolio` in their folder name (e.g. `E:\New folder\portfolio\`, `..\my-portfolio\`, `..\portfolio_website\`).
     - Verify candidate health: Confirm candidate contains `pubspec.yaml` (Flutter Web), `package.json` (React/Next/Vue), or `index.html` (Static Web) with existing project listings (`projects_section.dart`, `projects.ts`, `index.html`).
   - If a candidate is identified (e.g. `E:\New folder\portfolio`), store it as `DISCOVERED_PORTFOLIO_PATH`.

2. **Mandatory Interactive Question Gate (`ask_question`):**
   - The agent is **STRICTLY FORBIDDEN** from concluding the workflow without calling `ask_question` when `PORTFOLIO_PATH` was not passed upfront.
   - **Case A: When `DISCOVERED_PORTFOLIO_PATH` is found:**
     - **Question:** "FlutterFolio auto-discovered your personal portfolio codebase at `[DISCOVERED_PORTFOLIO_PATH]`. Would you like to automatically integrate this project, its responsive comparison matrices, and the theme-matched live multi-device simulator directly into it?"
     - **Options:**
       1. `(Recommended) Yes, auto-integrate directly into discovered portfolio ([DISCOVERED_PORTFOLIO_PATH])`
       2. `Yes, but I want to use a different PORTFOLIO_PATH (I will provide it)`
       3. `No, keep all generated deliverables standalone inside portfolio_assets only`
   - **Case B: When no candidate is found:**
     - **Question:** "Would you like to auto-integrate this project, its responsive comparison matrices, and an interactive theme-matched multi-device live preview directly into your personal portfolio website/codebase?"
     - **Options:**
       1. `(Recommended) Yes, integrate this project into my personal portfolio (I will provide PORTFOLIO_PATH)`
       2. `No, keep all generated deliverables standalone inside portfolio_assets only`

3. **Execution Branching:**
   - If User selects Option 1 in Case A: Set `PORTFOLIO_PATH = DISCOVERED_PORTFOLIO_PATH` and immediately execute Steps 9.1 through 9.5 below.
   - If User selects Option 2 (or Option 1 in Case B): Prompt user for `<PORTFOLIO_PATH>`, verify it, and proceed to Step 9.1.
   - If User selects Option 3 (or Option 2 in Case B): Proceed directly to output the final deliverables summary report.

When the user provides their personal portfolio path (`PORTFOLIO_PATH`) or approves the Stage 9 prompt, `FlutterFolio` integrates the discovered application, its visual assets, and a live interactive testing lab directly into their existing personal portfolio.

#### Step 9.1: Safe Portfolio Branching & Backup Guard
1. **Repository & Workspace Check:**
   - Check if `<PORTFOLIO_PATH>` is a Git repository (`git -C "<PORTFOLIO_PATH>" rev-parse --is-inside-work-tree`).
   - If Git is present:
     - Record `PORTFOLIO_ORIGINAL_BRANCH=$(git -C "<PORTFOLIO_PATH>" rev-parse --abbrev-ref HEAD)`.
     - Stash uncommitted changes safely if non-empty (`git -C "<PORTFOLIO_PATH>" stash push -u -m "pre-flutterfolio-integration"`).
     - Create a conflict-free local branch: `portfolio-update-<project_slug>-<short_hex>` (e.g., `portfolio-update-foodapp-b7e12c`).
     - Checkout the branch: `git -C "<PORTFOLIO_PATH>" checkout -b "$UPDATE_BRANCH"`.
   - If Git is not present:
     - Create an atomic timestamped backup directory: `<PORTFOLIO_PATH>/.flutterfolio_backup_<timestamp>/`.
2. **Strict Code Preservation:**
   - Under no circumstances shall original portfolio code be discarded. If integration encounters unforeseen conflicts, the user can instantly restore their original branch or backup.

#### Step 9.2: Portfolio Tech Stack & Design System Extraction
1. **Framework & Architecture Scan:**
   - Scan `<PORTFOLIO_PATH>` to identify the framework:
     - **HTML / CSS / JS (Vanilla, Tailwind, Bootstrap)**: Scans `index.html`, `style.css`, `tailwind.config.js`.
     - **React / Next.js / Vite**: Scans `package.json`, `src/data/projects.ts` (or `.json`), `components/ProjectCard.tsx`.
     - **Vue / Nuxt / Astro**: Scans `src/pages/`, `src/content/projects/`, `astro.config.mjs`.
     - **Flutter Web Portfolio**: Scans `lib/data/projects.dart`, `ThemeData`.
2. **Visual Identity & Design Tokens Extraction:**
   - Inspect CSS variables and computed styles in the portfolio:
     - Backgrounds: `--bg-primary`, `--background`, `--bg`, `--card-bg`, surface fills.
     - Brand / Accents: `--primary`, `--accent`, gradient highlights.
     - Typography: `font-family`, font weights, line heights, RTL/LTR body direction.
     - Geometry: Card border-radius (`--radius`), card shadows, glassmorphism borders.

#### Step 9.3: Smart Project Matching & Non-Destructive Content Enrichment (Upsert)
1. **Locate Existing Project Entry:**
   - Search the portfolio's project data store (`projects.ts`, `projects.json`, `index.html`, etc.) for matches by project slug, title, or repository URL.
2. **If Target Project Already Exists:**
   - **PRESERVE 100% of the User's Hand-Authored Text:**
     - Retain Project Title, Problem Solved, How It Works, Architectural Challenges, Tools/Tech Stack tags, and existing GitHub/App Store links.
   - **ENRICH with Multi-Device Visual Assets:**
     - Create directory: `<PORTFOLIO_PATH>/public/projects/<project_slug>/` (or `assets/projects/<project_slug>/`).
     - Copy verified high-DPI comparison matrix: `<PROJECT_PATH>/portfolio_assets/responsive/comparisons/comparison_*.png` -> `comparison_matrix.png`.
     - Copy organized screenshots (Mobile, Tablet, Desktop) and Mermaid user flows.
   - **ENRICH with Interactive Live Preview Component (Direct App URL Only):**
     - Link the direct compiled Web Release bundle (`<PORTFOLIO_PATH>/public/demos/<project_slug>/index.html`) OR the direct live GitHub Pages root URL (`https://<owner>.github.io/<project_slug>-demo/`).
     - **STRICTLY FORBIDDEN:** NEVER inject `.../live_demo.html` or `.../portfolio_embed_simulator.html` into the portfolio! The host portfolio's own `InteractiveAppSimulator` already provides device frames (Mobile phone, iPad, Desktop macOS window) and switcher tabs. Passing `live_demo.html` causes recursive "preview inside preview" nesting (showing a phone inside a desktop window with duplicate toolbars). Always inject the raw live Flutter application URL directly!
3. **If Project Does Not Exist in Portfolio:**
   - Synthesize a new project entry matching the host portfolio's exact data schema and layout, populated with:
     - Discovered Title & Domain Tagline.
     - Problem Solved & Executive Solution (from `portfolio_assets/portfolio/project_overview.md`).
     - Tech Stack pills (Flutter, Dart, BLoC/Provider, GoRouter, Wasm).
     - Verified multi-device screenshots & comparison matrix.
     - Discovered User Flows (`flow_01.mmd`).
     - 1-Click Interactive Live Test button and inline preview component.

#### Step 9.4: Injecting the Theme-Matched In-Place Multi-Device Live Preview Component
1. **Mandatory In-Place Embed Policy (Never Rely on New-Tab External Redirects):**
   - Strictly ban adding a solitary external link button that merely launches the simulator in another browser tab.
   - The interactive experience MUST be embedded directly **IN-PLACE** inside the portfolio's project card or details view, allowing visitors to test the real application without navigating away.
2. **Framework-Specific In-Place Integration:**
   - **For Flutter Web Portfolios:**
     - Inject `InteractiveAppSimulator` (`lib/widgets/interactive_app_simulator.dart`) and the conditional Web iframe bridge (`lib/widgets/web_iframe/web_iframe.dart` using `dart:ui_web`).
     - Mount the widget directly inside `ProjectDetailsPage` or the project card.
     - Inherits `AppTheme.gold`, `GoogleFonts.cinzel`, `GoogleFonts.inter`, and the exact host dark/light theme tokens.
   - **For HTML / React / Vue / Astro Portfolios:**
     - Copy `templates/portfolio_integration_snippet.js` to `<PORTFOLIO_PATH>/public/assets/flutterfolio/portfolio_integration_snippet.js`.
     - Mount `FlutterFolioEmbed.renderInPlaceShowcase(containerEl, config)` directly inside the project card.
3. **Core In-Place Showcase Capabilities & Visual Ergonomics:**
   - **Tightly Coupled Side-by-Side Architecture:** On wide laptop and desktop displays (`width >= 920px`), render a side-by-side showcase card with a constrained maximum width (`maxWidth: 1040px`). Position project intelligence, domain tags, device pills, and action controls on the left, directly hugging the device mockup on the right. Strictly avoid full-width unconstrained containers (`width: double.infinity`) that cause empty voids or push phone frames away from the content.
   - **Proportional Dual-Axis Scaling (`scale = min(scaleH, scaleW)`):** Calculate device scale constrained by BOTH available width and screen viewport height (`maxHeight: 620–640px` for mobile/tablet). This guarantees the phone mockup appears comfortably large and commanding while remaining 100% visible from top to bottom (clean bezel to bottom chin without artificial notch overlays obstructing the app's native AppBar/headers) without vertical cutoffs on laptop screens.
    - **Unobstructed Viewport (No Notch Overlay):** Never place artificial notch or Dynamic Island overlays on top of the live web iframe. Flutter Web apps already render their own AppBars and header titles; an artificial overlay obscures text, action icons, and navigation buttons. Keep the screen viewport 100% unobstructed.
   - **Device Viewport Switcher:** Instant switching between `📱 Mobile (390×844)` (Default), `📟 iPad / Tablet (768×1024)`, and `💻 Desktop (1080×680)` with native macOS window header.
   - **Scrollable Real UI Preview:** Displays genuine high-DPI screenshots inside the device frame with vertical scrolling enabled (`overflow-y: auto`), allowing visitors to scroll and inspect the screen content naturally.
   - **1-Click In-Place Live Launch:** Includes a prominent floating CTA button `[ ▶ Start Live Demo ]` (styled with host accent/gold) that mounts the real Flutter Web application directly **inside the phone frame on the portfolio page**.
   - **External Session Controls:** Position session indicators and controls (`[ 🟢 Live Session Active | ↺ Reset | ✕ Exit Demo ]`) in an external pill bar above or beside the device frame to prevent obstructing the running Flutter application.
4. **Mobile-First Responsiveness & Touch Optimization:**
   - On smartphone screens (`viewport <= 768px`), both the in-place simulator and standalone `live_demo.html` / `portfolio_embed_simulator.html` must:
     - Automatically detect mobile screen size and default to **Mobile Portrait (iPhone 14)** preset.
     - Provide touch-friendly, horizontally scrollable device tabs (`overflow-x: auto; -webkit-overflow-scrolling: touch;`) with zero horizontal clipping.
     - Auto-scale device bezels proportionally (`scale = Math.min((availWidth - 24) / targetWidth, 1.0)`) so the frame fits 100% within the mobile screen without overflowing.
     - Preserve native vertical page scrolling so mobile visitors can easily scroll past the project without getting trapped.

#### Step 9.5: Live Portfolio Verification Gate
1. **Local Portfolio Startup & Audit:**
   - Launch the updated portfolio locally (or serve via local HTTP server).
   - Use Playwright to navigate to the portfolio home page and project details.
2. **Quality Assertions:**
   - **Content Preservation:** Verify that pre-existing project copy (Problem Solved, Tools Used) is 100% intact.
   - **Asset Health:** Confirm all injected screenshots and comparison images load with `naturalWidth > 0` (zero broken images).
   - **Live Simulation Test:** Click the "🚀 Test Live App" button or inline tab, verify that the interactive simulator mounts, and test switching between Mobile, Tablet, and Desktop viewports.
   - **Theme Consistency:** Confirm simulator controls adopt host portfolio accent and background colors.

---

## Critical Operating Rules
- **Mandatory Stage 9 Pipeline Gate:** It is strictly prohibited to stop after Stage 8. Every run must trigger the Stage 9 `ask_question` prompt if `PORTFOLIO_PATH` was omitted from the initial user prompt. Never conclude the workflow without either receiving `PORTFOLIO_PATH` or having the user explicitly select to skip portfolio integration via `ask_question`.
- **English-Only Questions & Deliverable Output:** Write **all** `ask_question` prompts, options, security/OAuth notices, generated Markdown reports, Mermaid diagram labels, HTML presentations (`live_demo.html`, `showcase_presentation.html`), `DEPLOYMENT_GUIDE.md`, and executive PDFs strictly in clear, professional English (except when capturing an app's native RTL UI screens in screenshots).
- **Personal Portfolio Safety & Non-Destructive Upsert (Stage 9):** Before altering any portfolio codebase, check git repo status and create an isolated branch `portfolio-update-<slug>-<hex>` (or `.bak` fallback). Always preserve the user's custom copy (Project Title, Problem Solved, How It Works, Tools/Tech Stack badges, GitHub/Store links), enriching existing projects with responsive galleries and theme-matched interactive multi-device preview components rather than overwriting.
- **Dynamic Theme Token Extraction & Universal Embed:** `portfolio_integration_snippet.js` and `portfolio_embed_simulator.html` inherit host portfolio CSS custom properties (`--bg-primary`, `--accent`, `--surface`, `--radius`, `--font`) ensuring 100% visual parity across any web framework (Vanilla, React/Next.js, Vue, Astro).
- **Genuine Renders Only:** Never synthesize, draw, or mock screenshots. Every image must be an authentic capture of the running Flutter application at its specific viewport.
- **No Resized Mobile Trickery:** Tablet and Web screenshots must be captured from the application rendered at tablet and web viewports, never scaled up from mobile captures.
- **100% Route Coverage Gate (Zero Skipped Pages):** Iterate systematically across every screen and sub-route in `analysis/screens_inventory.md` across Mobile, Tablet, and Desktop; never stop at an arbitrary 7–8 screen cap. Document coverage % in `reports/screenshot_validation.md`.
- **Dual-Format Executive Deliverables (`.md/.mmd` + Styled `.pdf`):** Never leave only raw code/Markdown files for human review. Run `scripts/generate_pdfs.py` to generate richly styled PDFs (colored titles, formatted tables, visual Mermaid diagrams, embedded screenshots) matching every deliverable plus `Portfolio_Complete_Dossier.pdf`.
- **Isolated Local Demo Branch Primary Guard:** With user consent (`ask_question`), isolate all temporary demo edits (`Demo Data`, `Safe-Boot`, `Auth Bypass`, `DevicePreview: false`, `ScreenUtil`) onto a conflict-free `local-demo-<unique_id>` branch, **never** push that branch to `origin`, commit demo changes locally there, and switch back to the original branch immediately after capture/build. Use atomic `.bak` backup/restore only when chosen or when `.git` is absent.
- **Pre-Edit Demo Data Check, Safe-Boot & Stateful CRUD Seeding:** Always inspect the codebase first before editing repositories or UI state. If realistic demo data and 1-click test presets already exist, preserve and reuse them untouched; otherwise inject blocking-safe `try/catch` startup guards, in-memory stateful CRUD lists (5–8 items per primary model), strictly CORS-safe local/SVG media assets, and 1-click **"Quick Demo Preset"** buttons so every flow runs end-to-end.
- **Flutter Web Semantics & Animation Settle:** Activate semantics accessibility (`flt-semantics-placeholder`) immediately after canvas load and never hang on `networkidle` or infinite Lottie/Shimmer loops; wait for semantics stabilization + `800–1200ms` settle delay before capturing.
- **Zero DevicePreview Artifacts:** Proactively inspect and disable `DevicePreview` on `local-demo` prior to capture so fake phone bezels never appear in tablet or desktop assets.
- **Subpath-Safe Flutter Web & Anti-404 Complete Bundle Guarantee:** Build with `--no-tree-shake-icons --base-href "./"`, stage the complete compiled web bundle (`index.html`, `main.dart.js`, `flutter_bootstrap.js`, `assets/`, `canvaskit/`, `.nojekyll`) alongside `live_demo.html` into `dist_gh_pages/`, enforce hard pre-push file existence assertions (never push empty simulators without `index.html`)`, rewrite `dist_gh_pages/index.html` `<base href>` to `/<GH_REPO>/` on GitHub Pages deploy, synchronize root and `scripts/` launch/deploy scripts, and pass the automated live browser health check (>100 distinct colors, 0 console errors).
- **Zero Duplicate Demo Repos & Fast GitHub Pages Reuse:** Always resolve canonical demo slugs deterministically (`pubspec.yaml` `name` / parent repo) and query GitHub (`gh CLI` / REST API `GET /user/repos` + `/pages`) before deploying so an existing public `*-demo` repo or live GitHub Pages deployment is detected across re-runs (even after deleting `portfolio_assets/`), reused cleanly via `DEPLOY_REUSE_IF_LIVE=1` to save time, or updated in place without ever creating duplicate repositories.
- **Private Repo Isolation & Public Demo Guarantee:** Strictly isolate `portfolio_assets/dist_gh_pages/.git` from the parent project's `<PROJECT_PATH>/.git`. Never push compiled demo branches (`gh-pages`) into a Private source code repository, and never change a private source repository to Public. Always stage and deploy to an isolated, standalone **PUBLIC** `<project_name>-demo` repository containing zero `.dart` source files.
- **Credential Safety:** Never expose production API keys, database passwords, or private backend data. Use seeded test data and sandboxed demo repositories.
- **Dynamic Adaptability:** Zero hardcoding of project names or paths across templates or generators (`showcase_presentation.html` must render 100% from `demo_config.json`).
- **Full Workspace Hygiene:** Clean up all temporary scripts, test runners, or background processes immediately upon task completion.
