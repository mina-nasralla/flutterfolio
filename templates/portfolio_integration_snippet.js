/**
 * FlutterFolio v1.4.0 — Theme-Adaptive In-Place Portfolio Integration Snippet
 * Zero-dependency In-Place Interactive Device Showcase & Live Simulator Lab
 * Embeds authentic Mobile, iPad/Tablet, and Desktop frames directly inside host
 * portfolio cards with scrollable UI previews, 1-click in-place live testing,
 * and 100% mobile-responsive touch-friendly layouts matching host themes.
 */
(function(window, document) {
  'use strict';

  if (window.FlutterFolioEmbed) return;

  /**
   * 1. Dynamic Host Theme Extraction
   * Detects host portfolio colors (e.g. Gold #D4AF37, Emerald, Deep Slate, etc.)
   */
  function extractHostThemeTokens() {
    const rootStyle = window.getComputedStyle(document.documentElement);
    const bodyStyle = window.getComputedStyle(document.body);

    function pickVar(keys, fallback) {
      for (const k of keys) {
        const val = rootStyle.getPropertyValue(k).trim() || bodyStyle.getPropertyValue(k).trim();
        if (val) return val;
      }
      return fallback;
    }

    // Detect primary/accent colors (checking common portfolio tokens including gold)
    const accent = pickVar([
      '--gold', '--color-gold', '--primary', '--accent', '--color-primary',
      '--brand', '--color-accent', '--accent-color', '--primary-color'
    ], '#D4AF37');

    const bg = pickVar([
      '--bg-primary', '--background', '--bg', '--color-bg',
      '--body-bg', '--color-background', '--bg-dark'
    ], '#0a0d14');

    const surface = pickVar([
      '--bg-card', '--surface', '--card-bg', '--color-surface',
      '--panel-bg', '--bg-secondary', '--surface-dark'
    ], '#111420');

    const border = pickVar([
      '--border-color', '--border', '--surface-border',
      '--card-border', '--color-border'
    ], 'rgba(212, 175, 55, 0.25)');

    const text = pickVar([
      '--text-primary', '--text', '--color-text',
      '--foreground', '--body-color'
    ], '#f8fafc');

    const textMuted = pickVar([
      '--text-muted', '--text-secondary', '--color-text-muted',
      '--muted', '--text-slate'
    ], '#94a3b8');

    const radius = pickVar([
      '--card-radius', '--radius', '--border-radius', '--radius-lg'
    ], '16px');

    const font = pickVar([
      '--font-family', '--font-sans', '--font-base'
    ], 'inherit');

    return { bg, surface, border, accent, text, textMuted, radius, font };
  }

  /**
   * 2. Injected CSS Styles with Responsive Mobile Rules
   */
  let stylesInjected = false;
  function injectStyles() {
    if (stylesInjected) return;
    stylesInjected = true;

    const theme = extractHostThemeTokens();
    const styleEl = document.createElement('style');
    styleEl.id = 'flutterfolio-injected-styles';
    styleEl.textContent = `
      :root {
        --ff-theme-bg: ${theme.bg};
        --ff-theme-surface: ${theme.surface};
        --ff-theme-border: ${theme.border};
        --ff-theme-accent: ${theme.accent};
        --ff-theme-text: ${theme.text};
        --ff-theme-muted: ${theme.textMuted};
        --ff-theme-radius: ${theme.radius};
        --ff-theme-font: ${theme.font};
      }

      /* In-Place Showcase Master Container */
      .ff-showcase-box {
        margin: 24px 0;
        background: var(--ff-theme-surface);
        border: 1px solid var(--ff-theme-border);
        border-radius: var(--ff-theme-radius);
        overflow: hidden;
        box-shadow: 0 10px 30px -10px rgba(0, 0, 0, 0.7);
        font-family: var(--ff-theme-font);
        color: var(--ff-theme-text);
        max-width: 100%;
        box-sizing: border-box;
      }

      /* Top Header: Device Switcher + Controls */
      .ff-showcase-header {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: 12px 18px;
        background: rgba(0, 0, 0, 0.35);
        border-bottom: 1px solid var(--ff-theme-border);
        gap: 12px;
        flex-wrap: wrap;
      }

      .ff-title-area {
        display: flex;
        align-items: center;
        gap: 10px;
        min-width: 0;
      }
      .ff-brand-pill {
        display: inline-flex;
        align-items: center;
        gap: 6px;
        padding: 3px 10px;
        border-radius: 9999px;
        background: rgba(212, 175, 55, 0.12);
        border: 1px solid var(--ff-theme-accent);
        color: var(--ff-theme-accent);
        font-size: 11px;
        font-weight: 700;
        text-transform: uppercase;
        letter-spacing: 0.5px;
      }
      .ff-title-text {
        font-size: 13px;
        font-weight: 600;
        color: var(--ff-theme-text);
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
      }

      /* Device Switcher Pills */
      .ff-device-tabs {
        display: inline-flex;
        align-items: center;
        background: rgba(0, 0, 0, 0.45);
        border: 1px solid var(--ff-theme-border);
        border-radius: 10px;
        padding: 3px;
        gap: 3px;
        max-width: 100%;
        overflow-x: auto;
        scrollbar-width: none;
        -webkit-overflow-scrolling: touch;
      }
      .ff-device-tabs::-webkit-scrollbar { display: none; }

      .ff-dev-tab {
        background: transparent;
        border: none;
        color: var(--ff-theme-muted);
        padding: 6px 12px;
        border-radius: 7px;
        cursor: pointer;
        font-size: 12px;
        font-weight: 600;
        display: inline-flex;
        align-items: center;
        gap: 6px;
        white-space: nowrap;
        transition: all 0.2s ease;
        font-family: inherit;
      }
      .ff-dev-tab:hover {
        color: var(--ff-theme-text);
        background: rgba(255, 255, 255, 0.05);
      }
      .ff-dev-tab.active {
        background: var(--ff-theme-accent);
        color: #000000;
        font-weight: 700;
        box-shadow: 0 2px 8px rgba(0,0,0,0.3);
      }

      /* Stage Area (Scrollable & Responsive) */
      .ff-stage-wrapper {
        position: relative;
        padding: 24px 16px;
        background: radial-gradient(circle at center, rgba(255, 255, 255, 0.02) 0%, rgba(0, 0, 0, 0.4) 100%);
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        min-height: 580px;
        overflow: hidden;
      }

      /* Phone Mockup Frame (iPhone Form Factor) */
      .ff-phone-shell {
        position: relative;
        width: 340px;
        max-width: 100%;
        height: 640px;
        background: #000000;
        border-radius: 46px;
        border: 10px solid #20242f;
        box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.9), 0 0 0 1px rgba(255, 255, 255, 0.1);
        overflow: hidden;
        display: flex;
        flex-direction: column;
        transition: all 0.25s ease;
      }

      /* Dynamic Island */
      .ff-dynamic-island {
        position: absolute;
        top: 8px;
        left: 50%;
        transform: translateX(-50%);
        width: 105px;
        height: 25px;
        background: #000000;
        border-radius: 14px;
        z-index: 40;
        pointer-events: none;
        display: flex;
        align-items: center;
        justify-content: flex-end;
        padding-right: 10px;
        border: 1px solid rgba(255, 255, 255, 0.1);
      }
      .ff-dynamic-island::after {
        content: '';
        width: 8px;
        height: 8px;
        border-radius: 50%;
        background: #111a2e;
        border: 1px solid #1e293b;
      }

      /* Tablet Mockup Frame */
      .ff-tablet-shell {
        position: relative;
        width: 600px;
        max-width: 100%;
        height: 600px;
        background: #000000;
        border-radius: 28px;
        border: 12px solid #20242f;
        box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.9);
        overflow: hidden;
        display: flex;
        flex-direction: column;
        transition: all 0.25s ease;
      }

      /* Desktop Mockup Frame */
      .ff-desktop-shell {
        position: relative;
        width: 760px;
        max-width: 100%;
        height: 520px;
        background: #000000;
        border-radius: 14px;
        border: 1px solid var(--ff-theme-border);
        box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.9);
        overflow: hidden;
        display: flex;
        flex-direction: column;
        transition: all 0.25s ease;
      }

      .ff-desktop-bar {
        background: #151822;
        padding: 8px 14px;
        display: flex;
        align-items: center;
        gap: 12px;
        border-bottom: 1px solid var(--ff-theme-border);
        flex-shrink: 0;
      }
      .ff-mac-dots {
        display: flex;
        gap: 6px;
      }
      .ff-mac-dot {
        width: 10px;
        height: 10px;
        border-radius: 50%;
      }
      .ff-mac-dot.red { background: #ef4444; }
      .ff-mac-dot.yellow { background: #f59e0b; }
      .ff-mac-dot.green { background: #10b981; }

      .ff-url-bar {
        flex: 1;
        background: rgba(0, 0, 0, 0.35);
        border-radius: 6px;
        padding: 4px 10px;
        font-size: 11px;
        color: var(--ff-theme-muted);
        font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
      }

      /* Screen Container & Scrollable Preview */
      .ff-screen-container {
        position: relative;
        width: 100%;
        height: 100%;
        flex: 1;
        background: #07090e;
        overflow: hidden;
      }

      /* Preview Scroll View (Scrollable Screenshot & Flow) */
      .ff-preview-scroll {
        position: absolute;
        inset: 0;
        overflow-y: auto;
        overflow-x: hidden;
        -webkit-overflow-scrolling: touch;
        background: #07090e;
        transition: opacity 0.25s ease;
      }
      .ff-preview-scroll.hidden {
        opacity: 0;
        pointer-events: none;
      }
      .ff-preview-img {
        width: 100%;
        height: auto;
        display: block;
      }

      /* Floating "Start Live Demo" CTA Button */
      .ff-start-demo-overlay {
        position: absolute;
        bottom: 24px;
        left: 50%;
        transform: translateX(-50%);
        z-index: 35;
        width: calc(100% - 32px);
        max-width: 280px;
        display: flex;
        flex-direction: column;
        align-items: center;
        gap: 6px;
      }

      .ff-start-demo-btn {
        width: 100%;
        padding: 12px 20px;
        background: var(--ff-theme-accent);
        color: #000000;
        border: none;
        border-radius: 14px;
        font-size: 13px;
        font-weight: 800;
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 8px;
        box-shadow: 0 10px 25px -5px rgba(212, 175, 55, 0.5);
        transition: transform 0.18s ease, filter 0.18s ease;
        font-family: inherit;
        text-transform: uppercase;
        letter-spacing: 0.5px;
      }
      .ff-start-demo-btn:hover {
        transform: scale(1.03);
        filter: brightness(1.1);
      }
      .ff-start-demo-btn svg {
        width: 16px;
        height: 16px;
        fill: currentColor;
      }

      .ff-start-hint {
        font-size: 11px;
        color: #ffffff;
        text-shadow: 0 1px 4px rgba(0, 0, 0, 0.9);
        font-weight: 600;
      }

      /* Live Iframe Container */
      .ff-live-frame-box {
        position: absolute;
        inset: 0;
        background: #000000;
        display: flex;
        flex-direction: column;
        opacity: 0;
        pointer-events: none;
        transition: opacity 0.25s ease;
      }
      .ff-live-frame-box.active {
        opacity: 1;
        pointer-events: auto;
      }

      .ff-live-iframe {
        width: 100%;
        height: 100%;
        border: none;
        display: block;
        background: #ffffff;
      }

      /* In-Frame Live Controls Header */
      .ff-inframe-ctrl {
        position: absolute;
        top: 10px;
        right: 10px;
        z-index: 50;
        display: flex;
        align-items: center;
        gap: 6px;
      }
      .ff-ctrl-btn {
        background: rgba(0, 0, 0, 0.65);
        backdrop-filter: blur(4px);
        border: 1px solid var(--ff-theme-border);
        color: #ffffff;
        padding: 4px 8px;
        border-radius: 6px;
        font-size: 11px;
        font-weight: 600;
        cursor: pointer;
        display: flex;
        align-items: center;
        gap: 4px;
        transition: background 0.15s ease;
      }
      .ff-ctrl-btn:hover {
        background: rgba(0, 0, 0, 0.85);
        border-color: var(--ff-theme-accent);
      }

      /* Loading Shimmer */
      .ff-loader-overlay {
        position: absolute;
        inset: 0;
        background: var(--ff-theme-bg);
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        gap: 12px;
        z-index: 45;
        transition: opacity 0.3s ease;
      }
      .ff-loader-overlay.hidden {
        opacity: 0;
        pointer-events: none;
      }
      .ff-spinner {
        width: 32px;
        height: 32px;
        border: 3px solid rgba(255, 255, 255, 0.1);
        border-top-color: var(--ff-theme-accent);
        border-radius: 50%;
        animation: ff-spin 0.8s linear infinite;
      }
      @keyframes ff-spin {
        to { transform: rotate(360deg); }
      }

      /* Footer Showcase Info */
      .ff-showcase-footer {
        padding: 10px 18px;
        background: rgba(0, 0, 0, 0.25);
        border-top: 1px solid var(--ff-theme-border);
        display: flex;
        align-items: center;
        justify-content: space-between;
        font-size: 12px;
        color: var(--ff-theme-muted);
        flex-wrap: wrap;
        gap: 8px;
      }
      .ff-footer-specs {
        display: flex;
        align-items: center;
        gap: 12px;
      }
      .ff-spec-item {
        display: flex;
        align-items: center;
        gap: 4px;
      }
      .ff-spec-dot {
        width: 6px;
        height: 6px;
        border-radius: 50%;
        background: #10b981;
      }

      /* RESPONSIVE MOBILE TWEAKS */
      @media (max-width: 640px) {
        .ff-showcase-header {
          padding: 8px 12px;
          flex-direction: column;
          align-items: stretch;
          gap: 8px;
        }
        .ff-title-area {
          justify-content: space-between;
        }
        .ff-device-tabs {
          width: 100%;
          justify-content: space-between;
        }
        .ff-dev-tab {
          padding: 5px 8px;
          font-size: 11px;
          flex: 1;
          justify-content: center;
        }
        .ff-stage-wrapper {
          padding: 14px 8px;
          min-height: 520px;
        }
        .ff-phone-shell {
          width: 100%;
          height: 540px;
          border-width: 6px;
          border-radius: 36px;
        }
        .ff-tablet-shell, .ff-desktop-shell {
          width: 100%;
          height: 480px;
          border-width: 6px;
          border-radius: 18px;
        }
        .ff-dynamic-island {
          width: 85px;
          height: 20px;
          top: 6px;
        }
      }
    `;
    document.head.appendChild(styleEl);
  }

  /**
   * 3. In-Place Showcase Builder
   * Renders the interactive multi-device showcase directly into containerEl
   */
  function renderInPlaceShowcase(containerEl, config) {
    if (!containerEl) return;
    injectStyles();

    const title = config.title || config.appName || 'Sales Caller ID System';
    const initialRoute = config.initialRoute || '/';
    const techStack = config.techStack || ['Flutter', 'Supabase', 'Dart'];

    // Resolve app and preview URLs (clean any accidental preview/simulator wrappers)
    let rawLiveUrl = config.liveUrl || config.appUrl || config.standaloneAppUrl || './portfolio_assets/interactive_demo/web/index.html';
    rawLiveUrl = rawLiveUrl
      .replace(/\/live_demo\.html.*$/, '/')
      .replace(/\/portfolio_embed_simulator\.html.*$/, '/')
      .replace(/\/showcase_presentation\.html.*$/, '/');
    const liveAppUrl = rawLiveUrl;
    const mobileScreen = config.mobileScreenshot || config.screenshot || (config.screenshots && config.screenshots[0] ? (config.screenshots[0].url || config.screenshots[0]) : '');
    const tabletScreen = config.tabletScreenshot || (config.screenshots && config.screenshots[1] ? (config.screenshots[1].url || config.screenshots[1]) : mobileScreen);
    const desktopScreen = config.desktopScreenshot || config.comparisonMatrix || (config.screenshots && config.screenshots[2] ? (config.screenshots[2].url || config.screenshots[2]) : mobileScreen);

    // Build target live URL with route
    let fullLiveUrl = liveAppUrl;
    if (initialRoute && initialRoute !== '/' && !fullLiveUrl.includes('#')) {
      fullLiveUrl += '#' + (initialRoute.startsWith('/') ? initialRoute : '/' + initialRoute);
    }

    const uniqueId = 'ff_' + Math.random().toString(36).substring(2, 9);

    const box = document.createElement('div');
    box.className = 'ff-showcase-box';
    box.id = uniqueId;
    box.innerHTML = `
      <!-- Top Control Bar -->
      <div class="ff-showcase-header">
        <div class="ff-title-area">
          <span class="ff-brand-pill">● Live Interactive Lab</span>
          <span class="ff-title-text">${title}</span>
        </div>

        <!-- 3 Device Switcher Tabs -->
        <div class="ff-device-tabs" role="tablist" aria-label="Device Viewport Switcher">
          <button class="ff-dev-tab active" data-dev="phone" title="Mobile Portrait (390×844)">
            <span>📱 Mobile</span>
          </button>
          <button class="ff-dev-tab" data-dev="tablet" title="iPad / Tablet (1024×1366)">
            <span>📟 iPad / Tablet</span>
          </button>
          <button class="ff-dev-tab" data-dev="desktop" title="Desktop / Web (1440×900)">
            <span>💻 Desktop</span>
          </button>
        </div>
      </div>

      <!-- Stage Area -->
      <div class="ff-stage-wrapper">
        
        <!-- Device Shell -->
        <div class="ff-phone-shell" id="${uniqueId}_shell">
          
          <!-- Dynamic Island (visible on phone) -->
          <div class="ff-dynamic-island" id="${uniqueId}_island"></div>

          <!-- Desktop Titlebar (visible on desktop) -->
          <div class="ff-desktop-bar" id="${uniqueId}_deskbar" style="display:none;">
            <div class="ff-mac-dots">
              <span class="ff-mac-dot red"></span>
              <span class="ff-mac-dot yellow"></span>
              <span class="ff-mac-dot green"></span>
            </div>
            <div class="ff-url-bar">${fullLiveUrl}</div>
          </div>

          <!-- Screen Container -->
          <div class="ff-screen-container">
            
            <!-- State 1: Scrollable Real Screen Preview -->
            <div class="ff-preview-scroll" id="${uniqueId}_preview">
              <img src="${mobileScreen || ''}" alt="${title} Screen Preview" class="ff-preview-img" id="${uniqueId}_preview_img" />
              
              <!-- Floating "Start Live Demo" CTA -->
              <div class="ff-start-demo-overlay">
                <button class="ff-start-demo-btn" id="${uniqueId}_start_btn">
                  <svg viewBox="0 0 24 24"><polygon points="5 3 19 12 5 21 5 3"/></svg>
                  <span>Start Live Demo</span>
                </button>
                <span class="ff-start-hint">Scroll preview or click to test live</span>
              </div>
            </div>

            <!-- State 2: Live Flutter Engine Frame -->
            <div class="ff-live-frame-box" id="${uniqueId}_live_box">
              <div class="ff-inframe-ctrl">
                <button class="ff-ctrl-btn" id="${uniqueId}_reset_btn" title="Restart Application">↺ Reset</button>
                <button class="ff-ctrl-btn" id="${uniqueId}_exit_btn" title="Back to Screen Preview">✕ Exit Demo</button>
              </div>

              <!-- Loader Shimmer -->
              <div class="ff-loader-overlay" id="${uniqueId}_loader">
                <div class="ff-spinner"></div>
                <div style="font-size:12px; font-weight:600; color:var(--ff-theme-muted);">Mounting Flutter Canvas...</div>
              </div>

              <iframe class="ff-live-iframe" id="${uniqueId}_iframe" src="about:blank" title="${title} Live Flutter Application" allow="clipboard-read; clipboard-write; geolocation;"></iframe>
            </div>

          </div>
        </div>

      </div>

      <!-- Footer Info -->
      <div class="ff-showcase-footer">
        <div class="ff-footer-specs">
          <div class="ff-spec-item">
            <span class="ff-spec-dot"></span>
            <span id="${uniqueId}_res_text">Mobile 390×844</span>
          </div>
          <span>•</span>
          <span>100% Real Flutter Web Canvas</span>
          <span>•</span>
          <span>Impeller 60 FPS</span>
        </div>

        <a href="${fullLiveUrl}" target="_blank" rel="noopener noreferrer" style="color:var(--ff-theme-accent); text-decoration:none; font-weight:700; display:flex; align-items:center; gap:4px;">
          <span>Open Fullscreen</span>
          <svg style="width:12px; height:12px;" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/></svg>
        </a>
      </div>
    `;

    containerEl.appendChild(box);

    // Elements
    const shellEl = document.getElementById(`${uniqueId}_shell`);
    const islandEl = document.getElementById(`${uniqueId}_island`);
    const deskbarEl = document.getElementById(`${uniqueId}_deskbar`);
    const previewEl = document.getElementById(`${uniqueId}_preview`);
    const previewImg = document.getElementById(`${uniqueId}_preview_img`);
    const startBtn = document.getElementById(`${uniqueId}_start_btn`);
    const liveBox = document.getElementById(`${uniqueId}_live_box`);
    const iframeEl = document.getElementById(`${uniqueId}_iframe`);
    const loaderEl = document.getElementById(`${uniqueId}_loader`);
    const resetBtn = document.getElementById(`${uniqueId}_reset_btn`);
    const exitBtn = document.getElementById(`${uniqueId}_exit_btn`);
    const resText = document.getElementById(`${uniqueId}_res_text`);
    const devTabs = box.querySelectorAll('.ff-dev-tab');

    let currentDev = 'phone';
    let isLiveActive = false;

    // Viewport presets
    const PRESETS = {
      phone: {
        className: 'ff-phone-shell',
        island: true,
        deskbar: false,
        resText: 'Mobile 390×844',
        screenImg: mobileScreen
      },
      tablet: {
        className: 'ff-tablet-shell',
        island: false,
        deskbar: false,
        resText: 'iPad / Tablet 1024×1366',
        screenImg: tabletScreen || mobileScreen
      },
      desktop: {
        className: 'ff-desktop-shell',
        island: false,
        deskbar: true,
        resText: 'Desktop 1440×900',
        screenImg: desktopScreen || mobileScreen
      }
    };

    function setDevice(devKey) {
      if (!PRESETS[devKey]) return;
      currentDev = devKey;
      const preset = PRESETS[devKey];

      // Update shell class
      shellEl.className = preset.className;
      islandEl.style.display = preset.island ? 'flex' : 'none';
      deskbarEl.style.display = preset.deskbar ? 'flex' : 'none';
      resText.textContent = preset.resText;

      // Update preview image
      if (preset.screenImg && previewImg) {
        previewImg.src = preset.screenImg;
      }

      // Update tab active state
      devTabs.forEach(tab => {
        if (tab.getAttribute('data-dev') === devKey) {
          tab.classList.add('active');
        } else {
          tab.classList.remove('active');
        }
      });
    }

    devTabs.forEach(tab => {
      tab.addEventListener('click', () => {
        setDevice(tab.getAttribute('data-dev'));
      });
    });

    // Start Live Demo Handler
    function startLiveDemo() {
      isLiveActive = true;
      previewEl.classList.add('hidden');
      liveBox.classList.add('active');
      loaderEl.classList.remove('hidden');

      if (iframeEl.src === 'about:blank' || !iframeEl.src) {
        iframeEl.src = fullLiveUrl;
      }

      iframeEl.onload = () => {
        setTimeout(() => {
          loaderEl.classList.add('hidden');
        }, 500);
      };
    }

    // Exit Demo Handler
    function exitLiveDemo() {
      isLiveActive = false;
      liveBox.classList.remove('active');
      previewEl.classList.remove('hidden');
    }

    // Reset Handler
    function resetLiveDemo() {
      loaderEl.classList.remove('hidden');
      iframeEl.src = fullLiveUrl;
    }

    if (startBtn) startBtn.addEventListener('click', startLiveDemo);
    if (exitBtn) exitBtn.addEventListener('click', exitLiveDemo);
    if (resetBtn) resetBtn.addEventListener('click', resetLiveDemo);

    // Initial Device
    setDevice('phone');
  }

  /**
   * 4. Auto-Initializer (Finds data-flutterfolio-showcase containers)
   */
  function init() {
    injectStyles();

    // Auto-mount on elements with [data-flutterfolio-showcase]
    document.querySelectorAll('[data-flutterfolio-showcase]').forEach(el => {
      if (el.__ffMounted) return;
      el.__ffMounted = true;

      let config = {};
      const cfgAttr = el.getAttribute('data-flutterfolio-config');
      if (cfgAttr) {
        try { config = JSON.parse(cfgAttr); } catch (_) {}
      }
      config.liveUrl = el.getAttribute('data-flutterfolio-url') || config.liveUrl;
      config.title = el.getAttribute('data-flutterfolio-title') || config.title;
      config.mobileScreenshot = el.getAttribute('data-flutterfolio-mobile') || config.mobileScreenshot;

      renderInPlaceShowcase(el, config);
    });
  }

  // Export Global API
  window.FlutterFolioEmbed = {
    extractHostThemeTokens,
    renderInPlaceShowcase,
    init
  };

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', () => init());
  } else {
    init();
  }

})(window, document);
