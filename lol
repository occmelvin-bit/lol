<!DOCTYPE html>
<html lang="zh-HK">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <title>OCC App Hub</title>
  <style>
    * {
      box-sizing: border-box;
      margin: 0;
      padding: 0;
      -webkit-tap-highlight-color: transparent;
    }

    html, body {
      width: 100%;
      height: 100%;
      background-color: #000000;
      color: #ffffff;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
      overflow: hidden;
      display: flex;
      flex-direction: column;
    }

    /* 頂部極簡導航列 */
    .top-bar {
      height: 48px;
      min-height: 48px;
      background-color: #000000;
      border-bottom: 1px solid #262626;
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 0 8px;
      gap: 6px;
      z-index: 10;
    }

    .app-tabs {
      display: flex;
      align-items: center;
      gap: 4px;
      overflow-x: auto;
      scrollbar-width: none;
      -ms-overflow-style: none;
      flex: 1;
    }

    .app-tabs::-webkit-scrollbar {
      display: none;
    }

    .tab-btn {
      background-color: #0a0a0a;
      color: #a3a3a3;
      border: 1px solid #262626;
      border-radius: 6px;
      padding: 6px 10px;
      font-size: 13px;
      font-weight: 600;
      cursor: pointer;
      white-space: nowrap;
      display: flex;
      align-items: center;
      gap: 5px;
      transition: all 0.15s ease;
    }

    .tab-btn:active {
      transform: scale(0.96);
    }

    .tab-btn.active {
      background-color: #ffffff;
      color: #000000;
      border-color: #ffffff;
    }

    .controls {
      display: flex;
      align-items: center;
      gap: 4px;
      flex-shrink: 0;
    }

    .icon-btn {
      background-color: #0a0a0a;
      color: #ffffff;
      border: 1px solid #262626;
      border-radius: 6px;
      width: 32px;
      height: 32px;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 13px;
      cursor: pointer;
    }

    .icon-btn.locked {
      border-color: #ffffff;
      background-color: #171717;
    }

    /* 可展開的自訂網址列 */
    .url-bar {
      display: none;
      height: 40px;
      min-height: 40px;
      background-color: #000000;
      border-bottom: 1px solid #262626;
      padding: 4px 8px;
      gap: 6px;
      align-items: center;
    }

    .url-bar.open {
      display: flex;
    }

    .url-input {
      flex: 1;
      height: 100%;
      background-color: #0a0a0a;
      border: 1px solid #333333;
      border-radius: 4px;
      color: #ffffff;
      padding: 0 8px;
      font-size: 13px;
      outline: none;
    }

    .url-input:focus {
      border-color: #ffffff;
    }

    .go-btn {
      height: 100%;
      padding: 0 12px;
      background-color: #ffffff;
      color: #000000;
      border: none;
      border-radius: 4px;
      font-size: 12px;
      font-weight: 700;
      cursor: pointer;
    }

    /* 主視窗容器 */
    .viewport {
      flex: 1;
      width: 100%;
      height: 100%;
      position: relative;
      background-color: #000000;
    }

    iframe {
      width: 100%;
      height: 100%;
      border: none;
      display: block;
      background-color: #000000;
    }
  </style>
</head>
<body>

  <!-- 頂部應用切換列 -->
  <div class="top-bar">
    <div class="app-tabs" id="appTabs">
      <button class="tab-btn active" data-url="https://www.instagram.com/" onclick="switchApp(this)">Instagram</button>
      <button class="tab-btn" data-url="https://m.facebook.com/" onclick="switchApp(this)">Facebook</button>
      <button class="tab-btn" data-url="https://m.youtube.com/" onclick="switchApp(this)">YouTube</button>
      <button class="tab-btn" data-url="https://x.com/" onclick="switchApp(this)">X</button>
      <button class="tab-btn" data-url="https://open.spotify.com/" onclick="switchApp(this)">Spotify</button>
      <button class="tab-btn" data-url="https://www.tiktok.com/" onclick="switchApp(this)">TikTok</button>
      <button class="tab-btn" data-url="https://discord.com/app" onclick="switchApp(this)">Discord</button>
    </div>

    <div class="controls">
      <button class="icon-btn" onclick="reloadFrame()" title="重新載入">↻</button>
      <button class="icon-btn" onclick="toggleUrlBar()" title="自訂網址">🔗</button>
      <button class="icon-btn locked" id="lockBtn" onclick="toggleSandbox()" title="防跳出外部App鎖">🔒</button>
    </div>
  </div>

  <!-- 隱藏式網址輸入列 -->
  <div class="url-bar" id="urlBar">
    <input type="url" class="url-input" id="customUrlInput" placeholder="輸入網址 (例如 https://...)" value="https://www.instagram.com/" onkeydown="if(event.key==='Enter') loadCustomUrl()" />
    <button class="go-btn" onclick="loadCustomUrl()">前往</button>
  </div>

  <!-- 內嵌 WebView Iframe -->
  <div class="viewport" id="viewport">
    <iframe
      id="appFrame"
      src="https://www.instagram.com/"
      sandbox="allow-scripts allow-same-origin allow-forms allow-presentation"
      allow="autoplay; encrypted-media; fullscreen; clipboard-read; clipboard-write"
      referrerpolicy="no-referrer"
    ></iframe>
  </div>

  <script>
    let currentUrl = "https://www.instagram.com/";
    let isLocked = true;

    const frame = document.getElementById("appFrame");
    const urlInput = document.getElementById("customUrlInput");
    const lockBtn = document.getElementById("lockBtn");
    const urlBar = document.getElementById("urlBar");

    // 切換內嵌 App
    function switchApp(btn) {
      document.querySelectorAll(".tab-btn").forEach(b => b.classList.remove("active"));
      btn.classList.add("active");

      const url = btn.getAttribute("data-url");
      currentUrl = url;
      urlInput.value = url;
      frame.src = url;
    }

    // 重新整理當前頁面
    function reloadFrame() {
      frame.src = currentUrl;
    }

    // 開關自訂網址列
    function toggleUrlBar() {
      urlBar.classList.toggle("open");
      if (urlBar.classList.contains("open")) {
        urlInput.focus();
      }
    }

    // 載入自訂輸入的網址
    function loadCustomUrl() {
      let val = urlInput.value.trim();
      if (!val) return;
      if (!val.startsWith("http://") && !val.startsWith("https://")) {
        val = "https://" + val;
      }
      document.querySelectorAll(".tab-btn").forEach(b => b.classList.remove("active"));
      currentUrl = val;
      urlInput.value = val;
      frame.src = val;
    }

    // 切換防跳出鎖 (重新建立 iframe 以套用最新 sandbox 權限)
    function toggleSandbox() {
      isLocked = !isLocked;
      const viewport = document.getElementById("viewport");
      const newFrame = document.createElement("iframe");
      newFrame.id = "appFrame";
      newFrame.src = currentUrl;
      newFrame.allow = "autoplay; encrypted-media; fullscreen; clipboard-read; clipboard-write";
      newFrame.referrerPolicy = "no-referrer";

      if (isLocked) {
        // 嚴格鎖定：禁止跳轉頂層視窗與呼叫外部 App Intent
        newFrame.setAttribute("sandbox", "allow-scripts allow-same-origin allow-forms allow-presentation");
        lockBtn.textContent = "🔒";
        lockBtn.classList.add("locked");
      } else {
        // 寬鬆模式：允許網頁內彈出登入視窗
        newFrame.setAttribute("sandbox", "allow-scripts allow-same-origin allow-forms allow-presentation allow-popups allow-popups-to-escape-sandbox");
        lockBtn.textContent = "🔓";
        lockBtn.classList.remove("locked");
      }

      viewport.innerHTML = "";
      viewport.appendChild(newFrame);
    }
  </script>
</body>
</html>
