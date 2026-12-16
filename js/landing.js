/* =====================================================
   T.R.E.E – Giao diện Góc Sách Khoa Toán–Tin
   File: landing.js
   Phong cách thiết kế Fly.io Aesthetic kết hợp nhận diện T.R.E.E
   Bao gồm: Landing Header + Mobile Drawer, Hero Artwork,
   Live Stats & Featured Books, Quy trình T.R.E.E,
   Public Guest Catalog (#/books), và Auth Modal
   ===================================================== */

function renderFlyHeader(activeRoute = 'home') {
  const user = state.user;

  return `
    <header class="fly-header">
      <div class="fly-nav-inner">
        <!-- Logo T.R.E.E Góc Sách -->
        <a href="#/home" class="fly-logo">
          <div class="fly-logo-icon">
            <span style="color:white;font-weight:900;font-size:1.15rem">T</span>
          </div>
          <span class="fly-logo-text">T.R.E.E <span>Góc Sách</span></span>
        </a>

        <!-- Centered Floating Pill Menu -->
        <ul class="fly-menu-pill">
          <li><a href="#/books" style="${activeRoute === 'books' ? 'color:var(--primary);font-weight:700' : ''}">📚 Kho sách</a></li>
          <li><a href="#/post">➕ Đăng sách</a></li>
          <li><a href="#/requests">📩 Yêu cầu nhận</a></li>
          <li><a href="#/volunteer">🤝 Tình nguyện viên</a></li>
          <li><a href="#/reshare">🔄 Luân chuyển</a></li>
          <li><a href="#/dashboard">📊 Tổng quan</a></li>
        </ul>

        <!-- Right Action / Auth Buttons -->
        <div class="fly-auth-group">
          ${user ? `
            <a href="#/dashboard" class="fly-btn-login" style="background:white;font-weight:700">
              <span>👤</span> ${user.name}
            </a>
            <a href="#/dashboard" class="fly-btn-signup">
              Vào hệ thống →
            </a>
          ` : `
            <button class="fly-btn-login" onclick="openFlyAuthModal('login')">
              Đăng nhập
            </button>
            <button class="fly-btn-signup" onclick="openFlyAuthModal('register')">
              Đăng ký
            </button>
          `}
          <button class="fly-mobile-toggle" onclick="toggleFlyMobileMenu()" aria-label="Mở menu">☰</button>
        </div>
      </div>

      <!-- Mobile Navigation Drawer -->
      <div class="fly-mobile-menu" id="flyMobileMenu">
        <a href="#/home" onclick="toggleFlyMobileMenu(false)">🚀 Trang chủ</a>
        <a href="#/books" onclick="toggleFlyMobileMenu(false)">📚 Kho sách</a>
        <a href="#/post" onclick="toggleFlyMobileMenu(false)">➕ Đăng sách</a>
        <a href="#/requests" onclick="toggleFlyMobileMenu(false)">📩 Yêu cầu nhận</a>
        <a href="#/volunteer" onclick="toggleFlyMobileMenu(false)">🤝 Tình nguyện viên</a>
        <a href="#/reshare" onclick="toggleFlyMobileMenu(false)">🔄 Luân chuyển</a>
        <a href="#/dashboard" onclick="toggleFlyMobileMenu(false)">📊 Tổng quan</a>
      </div>
    </header>
  `;
}

function toggleFlyMobileMenu(force) {
  const menu = $('#flyMobileMenu');
  if (!menu) return;
  if (typeof force === 'boolean') {
    menu.classList.toggle('open', force);
  } else {
    menu.classList.toggle('open');
  }
}

function renderFlyAuthModalShell() {
  return `
    <!-- Auth Modal Container for T.R.E.E Theme -->
    <div class="fly-auth-modal" id="flyAuthModal" onclick="if(event.target===this)closeFlyAuthModal()">
      <div class="fly-auth-dialog">
        <button class="fly-dialog-close" onclick="closeFlyAuthModal()">✕</button>
        
        <div style="text-align:center;margin-bottom:24px">
          <div class="fly-logo-icon" style="margin:0 auto 12px;width:44px;height:44px">
            <span style="color:white;font-weight:900;font-size:1.3rem">T</span>
          </div>
          <h3 id="flyAuthModalTitle" style="font-size:1.4rem;font-weight:800;color:var(--text);margin-bottom:4px">Đăng nhập</h3>
          <p style="color:#64748b;font-size:0.88rem">T.R.E.E – Góc Sách Khoa Toán–Tin</p>
        </div>

        <div id="flyAuthModalBody"></div>
      </div>
    </div>
  `;
}

function renderLandingPage() {
  const user = state.user;
  const data = DB.get();
  const activeBooksList = data.books.filter(b => b.status === 'active');
  const featuredBooks = activeBooksList.slice().sort((a, b) => b.createdAt.localeCompare(a.createdAt)).slice(0, 4);
  const completedCount = data.requests.filter(r => r.status === 'completed').length;
  const activeUsersCount = data.users.filter(u => u.status === 'active').length;

  $('#app').innerHTML = `
    <div class="fly-page">
      <!-- Background Pastel Clouds Effect -->
      <div class="fly-clouds-layer"></div>

      ${renderFlyHeader('home')}

      <!-- Main Hero Section -->
      <main class="fly-hero-wrapper">
        <div class="fly-hero-container">
          <!-- Left Column: Typography & CTAs -->
          <div class="fly-hero-left">
            <h1 class="fly-hero-title">
              <span class="fly-title-sans">T.R.E.E – Góc Sách Toán–Tin,</span>
              <span class="fly-title-serif">trao tri thức – nối yêu thương</span>
            </h1>

            <p class="fly-hero-desc">
              Hệ thống quản lý và chia sẻ giáo trình, tài liệu chuyên khảo Khoa Toán–Tin.<br>
              Chuyển giao sách học tập, kế thừa tri thức và kết nối các thế hệ sinh viên.
            </p>

            <div class="fly-hero-actions">
              <button class="fly-btn-coral" onclick="Router.navigate('books')">
                <span>Khám phá kho sách</span>
                <span class="arrow">&gt;</span>
              </button>

              <button class="fly-btn-text-action" onclick="${user ? "Router.navigate('post')" : "openFlyAuthModal('login')"}">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                  <path d="M12 5v14M5 12h14"></path>
                </svg>
                <span>Đăng sách chia sẻ</span>
              </button>
            </div>

            <!-- Quick Demo Login Switcher -->
            <div class="fly-demo-badge">
              <span>⚡ <strong>Tài khoản thử nghiệm:</strong></span>
              <button class="fly-demo-btn" onclick="quickLoginDemo('admin@toantin.edu.vn', 'admin123')">Admin</button>
              <button class="fly-demo-btn" onclick="quickLoginDemo('minh@toantin.edu.vn', '123456')">Sinh viên</button>
              <button class="fly-demo-btn" onclick="quickLoginDemo('hieu@toantin.edu.vn', '123456')">TNV</button>
            </div>
          </div>

          <!-- Right Column: Whimsical Retro-Futuristic Artwork Illustration -->
          <div class="fly-artwork-canvas">
            <svg class="fly-artwork-svg" viewBox="0 0 620 540" fill="none" xmlns="http://www.w3.org/2000/svg">
              <defs>
                <!-- Thruster Flame Gradient -->
                <linearGradient id="flameGrad" x1="0%" y1="0%" x2="0%" y2="100%">
                  <stop offset="0%" stop-color="#fef08a" />
                  <stop offset="35%" stop-color="#fb923c" />
                  <stop offset="85%" stop-color="#ef4444" stop-opacity="0.8" />
                  <stop offset="100%" stop-color="#dc2626" stop-opacity="0" />
                </linearGradient>

                <!-- Purple Elephant Rocket Gradient -->
                <linearGradient id="elephantGrad" x1="0%" y1="0%" x2="100%" y2="100%">
                  <stop offset="0%" stop-color="#5eead4" />
                  <stop offset="50%" stop-color="#14b8a6" />
                  <stop offset="100%" stop-color="#0f766e" />
                </linearGradient>

                <!-- Glass Dome Shading -->
                <linearGradient id="domeGrad" x1="20%" y1="0%" x2="80%" y2="100%">
                  <stop offset="0%" stop-color="#ffffff" stop-opacity="0.75" />
                  <stop offset="40%" stop-color="#e0f2fe" stop-opacity="0.4" />
                  <stop offset="100%" stop-color="#bae6fd" stop-opacity="0.6" />
                </linearGradient>

                <!-- Moon Gradient -->
                <linearGradient id="moonGrad" x1="0%" y1="0%" x2="100%" y2="100%">
                  <stop offset="0%" stop-color="#e2e8f0" />
                  <stop offset="50%" stop-color="#cbd5e1" />
                  <stop offset="100%" stop-color="#94a3b8" />
                </linearGradient>

                <!-- Sunset Cloud Gradient -->
                <linearGradient id="cloudPeach" x1="0%" y1="0%" x2="100%" y2="0%">
                  <stop offset="0%" stop-color="#fed7aa" stop-opacity="0.85" />
                  <stop offset="100%" stop-color="#fbcfe8" stop-opacity="0.8" />
                </linearGradient>

                <linearGradient id="cloudPink" x1="0%" y1="0%" x2="100%" y2="0%">
                  <stop offset="0%" stop-color="#fbcfe8" stop-opacity="0.9" />
                  <stop offset="100%" stop-color="#ddd6fe" stop-opacity="0.85" />
                </linearGradient>

                <filter id="softGlow" x="-20%" y="-20%" width="140%" height="140%">
                  <feGaussianBlur stdDeviation="8" result="blur" />
                  <feComposite in="SourceGraphic" in2="blur" operator="over" />
                </filter>
              </defs>

              <!-- Floating Math Symbols in Sky -->
              <text x="180" y="240" fill="#0f766e" opacity="0.32" font-family="'JetBrains Mono', monospace" font-size="20" font-weight="bold">∑</text>
              <text x="320" y="160" fill="#0f766e" opacity="0.32" font-family="'JetBrains Mono', monospace" font-size="20" font-weight="bold">π</text>
              <text x="230" y="330" fill="#0f766e" opacity="0.32" font-family="'JetBrains Mono', monospace" font-size="22" font-weight="bold">∫</text>
              <text x="490" y="110" fill="#0f766e" opacity="0.32" font-family="'JetBrains Mono', monospace" font-size="18" font-weight="bold">∞</text>

              <!-- 1. Background Clouds (Pastel Layers) -->
              <g opacity="0.85">
                <path d="M 120 480 C 180 430 260 440 320 460 C 380 420 480 430 540 480 L 620 540 L 0 540 Z" fill="url(#cloudPeach)" />
                <path d="M 220 510 C 290 460 380 470 440 490 C 500 460 580 470 620 520 L 620 540 L 160 540 Z" fill="url(#cloudPink)" />
              </g>

              <!-- 2. Distant Hot Air Balloon -->
              <g class="anim-float-3" transform="translate(140, 390)">
                <ellipse cx="12" cy="14" rx="10" ry="13" fill="#f43f5e" stroke="#881337" stroke-width="1.2"/>
                <path d="M 5 14 Q 12 18 19 14" stroke="#ffffff" stroke-width="1.5" fill="none"/>
                <path d="M 8 7 Q 12 19 12 26" stroke="#ffffff" stroke-width="1" fill="none"/>
                <line x1="8" y1="26" x2="10" y2="30" stroke="#881337" stroke-width="1"/>
                <line x1="16" y1="26" x2="14" y2="30" stroke="#881337" stroke-width="1"/>
                <rect x="9" y="30" width="6" height="4" rx="1" fill="#ea580c"/>
              </g>

              <!-- 3. Giant Lunar Planet Curve on the right bottom -->
              <g>
                <path d="M 260 540 C 330 460 440 400 620 380 L 620 540 Z" fill="url(#moonGrad)" stroke="#64748b" stroke-width="2.5" />
                <ellipse cx="440" cy="460" rx="28" ry="14" fill="#94a3b8" stroke="#64748b" stroke-width="2"/>
                <ellipse cx="436" cy="458" rx="20" ry="9" fill="#cbd5e1" opacity="0.6"/>
                <ellipse cx="370" cy="510" rx="18" ry="8" fill="#94a3b8" stroke="#64748b" stroke-width="1.5"/>
                <ellipse cx="560" cy="430" rx="36" ry="16" fill="#94a3b8" stroke="#64748b" stroke-width="2"/>

                <!-- Futuristic T.R.E.E server towers and archive buildings sitting on the moon surface -->
                <g transform="translate(515, 385) rotate(-10)">
                  <rect x="0" y="-36" width="16" height="36" fill="#334155" stroke="#1e293b" stroke-width="1.5" rx="2"/>
                  <rect x="3" y="-32" width="3" height="4" fill="#38bdf8"/>
                  <rect x="9" y="-32" width="3" height="4" fill="#facc15"/>
                  <rect x="3" y="-24" width="3" height="4" fill="#38bdf8"/>
                  <rect x="9" y="-24" width="3" height="4" fill="#38bdf8"/>
                  <rect x="3" y="-16" width="3" height="4" fill="#4ade80"/>
                  <rect x="9" y="-16" width="3" height="4" fill="#38bdf8"/>
                  <rect x="3" y="-8" width="10" height="3" fill="#94a3b8"/>
                </g>
                <g transform="translate(540, 395) rotate(-8)">
                  <rect x="0" y="-48" width="22" height="48" fill="#475569" stroke="#1e293b" stroke-width="1.5" rx="2"/>
                  <line x1="4" y1="-40" x2="18" y2="-40" stroke="#f43f5e" stroke-width="2"/>
                  <line x1="4" y1="-32" x2="18" y2="-32" stroke="#38bdf8" stroke-width="2"/>
                  <line x1="4" y1="-24" x2="18" y2="-24" stroke="#4ade80" stroke-width="2"/>
                  <line x1="4" y1="-16" x2="18" y2="-16" stroke="#facc15" stroke-width="2"/>
                  <line x1="11" y1="-48" x2="11" y2="-60" stroke="#1e293b" stroke-width="1.5"/>
                  <circle cx="11" cy="-60" r="2.5" fill="#14b8a6"/>
                </g>
                <g transform="translate(485, 420) rotate(-15)">
                  <rect x="0" y="-28" width="18" height="28" fill="#334155" stroke="#1e293b" stroke-width="1.5" rx="2"/>
                  <circle cx="6" cy="-20" r="2" fill="#38bdf8"/>
                  <circle cx="12" cy="-20" r="2" fill="#38bdf8"/>
                  <circle cx="6" cy="-12" r="2" fill="#4ade80"/>
                  <circle cx="12" cy="-12" r="2" fill="#facc15"/>
                </g>
              </g>

              <!-- 4. Floating Biosphere Terrarium Dome (Góc Sách & Thiên Nhiên) -->
              <g class="anim-float-1" transform="translate(340, 360)">
                <polygon points="10,60 30,95 65,105 105,85 125,58 65,65" fill="#64748b" stroke="#334155" stroke-width="2"/>
                <polygon points="20,60 45,90 75,70 115,60" fill="#475569"/>
                <ellipse cx="68" cy="60" rx="58" ry="12" fill="#059669" stroke="#047857" stroke-width="2"/>
                
                <!-- Books and Trees inside -->
                <rect x="52" y="32" width="4" height="22" fill="#78350f"/>
                <circle cx="54" cy="24" r="14" fill="#10b981"/>
                <circle cx="48" cy="20" r="9" fill="#34d399"/>
                <circle cx="62" cy="22" r="8" fill="#059669"/>
                <!-- Mini book pile on the island -->
                <rect x="68" y="52" width="10" height="3" rx="0.5" fill="#38bdf8"/>
                <rect x="69" y="49" width="9" height="3" rx="0.5" fill="#f43f5e"/>
                <rect x="70" y="46" width="8" height="3" rx="0.5" fill="#fbbf24"/>

                <path d="M 85 54 Q 89 35 95 28" stroke="#8b5cf6" stroke-width="3" fill="none" stroke-linecap="round"/>
                <circle cx="95" cy="28" r="6" fill="#c084fc"/>
                
                <path d="M 12 58 C 12 10 124 10 124 58 Z" fill="url(#domeGrad)" stroke="#38bdf8" stroke-width="2" opacity="0.9"/>
                <path d="M 28 48 C 28 20 55 18 68 18" stroke="#ffffff" stroke-width="3" stroke-linecap="round" fill="none" opacity="0.85"/>
              </g>

              <!-- 5. Floating Workstation Dome with Laptop Sinh Viên -->
              <g class="anim-float-2" transform="translate(460, 200)">
                <polygon points="15,48 35,70 70,78 95,62 105,46 55,52" fill="#64748b" stroke="#334155" stroke-width="2"/>
                <ellipse cx="60" cy="47" rx="45" ry="10" fill="#334155" stroke="#1e293b" stroke-width="1.5"/>

                <ellipse cx="58" cy="36" rx="8" ry="10" fill="#a855f7"/>
                <circle cx="58" cy="22" r="7" fill="#e2e8f0" stroke="#6b21a8" stroke-width="1.5"/>
                <ellipse cx="59" cy="22" rx="4.5" ry="3.5" fill="#38bdf8"/>
                <polygon points="44,38 52,38 50,33 42,33" fill="#0284c7"/>
                <polygon points="42,33 42,27 49,27 49,33" fill="#38bdf8"/>

                <path d="M 16 46 C 16 8 104 8 104 46 Z" fill="url(#domeGrad)" stroke="#38bdf8" stroke-width="2" opacity="0.85"/>
                <path d="M 28 38 C 28 18 50 14 62 14" stroke="#ffffff" stroke-width="2.5" stroke-linecap="round" fill="none" opacity="0.8"/>
              </g>

              <!-- 6. The Alphabet Block Rocket "T" for T.R.E.E -->
              <g class="anim-float-2" transform="translate(440, 290) rotate(-12)">
                <g class="anim-flame" transform="translate(20, 52)">
                  <path d="M 0 0 C -12 25 8 50 10 70 C 14 50 32 25 20 0 Z" fill="url(#flameGrad)" />
                  <path d="M 4 0 C 0 16 10 32 10 42 C 12 32 20 16 16 0 Z" fill="#fef08a" />
                </g>

                <polygon points="0,20 28,34 28,68 0,54" fill="#0d9488" stroke="#134e4a" stroke-width="2"/>
                <polygon points="28,34 56,20 56,54 28,68" fill="#115e59" stroke="#134e4a" stroke-width="2"/>
                <polygon points="0,20 28,6 56,20 28,34" fill="#2dd4bf" stroke="#134e4a" stroke-width="2"/>

                <g transform="translate(6, 28) skewY(26) scale(0.85, 1)">
                  <path d="M 3 5 L 19 5 M 11 5 L 11 20" stroke="#ffffff" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round" fill="none"/>
                </g>
              </g>

              <!-- 7. The Main Flying Purple Elephant Character Rocket -->
              <g class="anim-float-1" transform="translate(400, 210) rotate(-6)">
                <g class="anim-flame" transform="translate(18, 140)">
                  <path d="M -6 0 C -16 40 10 95 14 130 C 18 95 44 40 34 0 Z" fill="url(#flameGrad)" filter="url(#softGlow)" />
                  <path d="M -2 0 C -10 30 10 70 14 90 C 18 70 38 30 30 0 Z" fill="#fb923c" />
                  <path d="M 4 0 C 2 20 14 45 14 55 C 14 45 26 20 24 0 Z" fill="#ffffff" />
                </g>

                <rect x="0" y="0" width="46" height="110" rx="23" fill="url(#elephantGrad)" stroke="#4c1d95" stroke-width="2.5" />
                
                <ellipse cx="-4" cy="35" rx="8" ry="15" fill="#a78bfa" stroke="#4c1d95" stroke-width="2" transform="rotate(-15, -4, 35)"/>
                <ellipse cx="50" cy="35" rx="8" ry="15" fill="#a78bfa" stroke="#4c1d95" stroke-width="2" transform="rotate(15, 50, 35)"/>

                <path d="M 23 28 Q 23 55 15 62 Q 9 60 14 52" stroke="#4c1d95" stroke-width="5" stroke-linecap="round" fill="none"/>
                <path d="M 23 28 Q 23 55 15 62 Q 9 60 14 52" stroke="#c4b5fd" stroke-width="2.5" stroke-linecap="round" fill="none"/>

                <circle cx="15" cy="22" r="2.5" fill="#1e1b4b"/>
                <circle cx="31" cy="22" r="2.5" fill="#1e1b4b"/>

                <circle cx="23" cy="80" r="16" fill="#e0f2fe" stroke="#4c1d95" stroke-width="2"/>
                <circle cx="23" cy="80" r="14" fill="#ffffff" opacity="0.6"/>
                
                <circle cx="23" cy="81" r="9" fill="#0f766e"/>
                <circle cx="20" cy="79" r="1.5" fill="#ffffff"/>
                <circle cx="26" cy="79" r="1.5" fill="#ffffff"/>
                <path d="M 21 84 Q 23 87 25 84" stroke="#ffffff" stroke-width="1.2" stroke-linecap="round" fill="none"/>
                <ellipse cx="32" cy="76" rx="2" ry="3" fill="#0f766e" transform="rotate(30, 32, 76)"/>

                <rect x="8" y="105" width="8" height="38" rx="4" fill="#7c3aed" stroke="#4c1d95" stroke-width="2"/>
                <rect x="30" y="105" width="8" height="38" rx="4" fill="#7c3aed" stroke="#4c1d95" stroke-width="2"/>
              </g>

              <!-- 8. Sleek Rocket Capsule with Animal Pilot -->
              <g class="anim-float-3" transform="translate(560, 220) rotate(15)">
                <polygon points="5,70 -6,85 8,82" fill="#ec4899" stroke="#9d174d" stroke-width="1.5"/>
                <polygon points="25,70 36,85 22,82" fill="#ec4899" stroke="#9d174d" stroke-width="1.5"/>
                <path d="M 15 0 C 3 20 5 70 8 80 L 22 80 C 25 70 27 20 15 0 Z" fill="#f43f5e" stroke="#9d174d" stroke-width="2"/>
                <circle cx="15" cy="38" r="8" fill="#e0f2fe" stroke="#9d174d" stroke-width="1.5"/>
                <circle cx="15" cy="38" r="5" fill="#f59e0b"/>
                <polygon points="10,80 15,100 20,80" fill="#facc15"/>
              </g>

              <!-- 9. Upper Right Moon with Orbiting Satellite & Floating Astronaut -->
              <g transform="translate(530, -20)">
                <circle cx="80" cy="50" r="45" fill="#f8fafc" stroke="#cbd5e1" stroke-width="2.5"/>
                <ellipse cx="65" cy="40" rx="9" ry="6" fill="#e2e8f0"/>
                <ellipse cx="85" cy="65" rx="12" ry="7" fill="#e2e8f0"/>
                <ellipse cx="98" cy="35" rx="7" ry="5" fill="#e2e8f0"/>
                <g transform="translate(62, 75) rotate(-35)">
                  <polygon points="5,0 0,14 10,14" fill="#0284c7"/>
                  <polygon points="3,14 5,20 7,14" fill="#fbbf24"/>
                </g>
              </g>

              <!-- Floating Little Astronaut -->
              <g class="anim-float-2" transform="translate(580, 140)">
                <circle cx="10" cy="10" r="8" fill="#f1f5f9" stroke="#475569" stroke-width="1.5"/>
                <ellipse cx="11" cy="9" rx="4.5" ry="3.5" fill="#38bdf8"/>
                <rect x="5" y="17" width="10" height="14" rx="4" fill="#e2e8f0" stroke="#475569" stroke-width="1.5"/>
                <line x1="7" y1="31" x2="5" y2="40" stroke="#475569" stroke-width="2.5" stroke-linecap="round"/>
                <line x1="13" y1="31" x2="16" y2="39" stroke="#475569" stroke-width="2.5" stroke-linecap="round"/>
              </g>
            </svg>
          </div>
        </div>
      </main>

      <!-- Live Stats Strip -->
      <section class="fly-section" style="padding-top:10px">
        <div class="fly-section-inner">
          <div class="fly-stats-strip">
            <div class="fly-stat-box">
              <div class="fly-stat-emoji">📚</div>
              <div>
                <div class="fly-stat-num">${activeBooksList.length}</div>
                <div class="fly-stat-label">Sách đang sẵn sàng</div>
              </div>
            </div>
            <div class="fly-stat-box">
              <div class="fly-stat-emoji">🗂️</div>
              <div>
                <div class="fly-stat-num">${data.categories.length}</div>
                <div class="fly-stat-label">Danh mục học liệu</div>
              </div>
            </div>
            <div class="fly-stat-box">
              <div class="fly-stat-emoji">🔄</div>
              <div>
                <div class="fly-stat-num">${completedCount + (data.receipts?.length || 0)}</div>
                <div class="fly-stat-label">Lượt trao thành công</div>
              </div>
            </div>
            <div class="fly-stat-box">
              <div class="fly-stat-emoji">👥</div>
              <div>
                <div class="fly-stat-num">${activeUsersCount}</div>
                <div class="fly-stat-label">Thành viên Toán–Tin</div>
              </div>
            </div>
          </div>
        </div>
      </section>

      <!-- Featured Books Section -->
      <section class="fly-section">
        <div class="fly-section-inner">
          <div class="fly-section-head">
            <div>
              <div class="fly-section-eyebrow">Kho sách cộng đồng</div>
              <h2 class="fly-section-title">Sách mới chia sẻ <em>nổi bật</em></h2>
            </div>
            <a href="#/books" class="fly-btn-login" style="padding:10px 20px">Xem tất cả kho sách →</a>
          </div>

          <div class="fly-featured-grid">
            ${featuredBooks.length ? featuredBooks.map(b => {
              const cat = getCategory(b.categoryId);
              const owner = getUser(b.ownerId);
              return `
                <div class="fly-featured-card" onclick="Router.navigate('books/${b.id}')">
                  <div class="fly-featured-cover">
                    ${bookCoverMarkup(b)}
                  </div>
                  <div class="fly-featured-body">
                    <div class="fly-featured-title">${b.title}</div>
                    <div class="fly-featured-author">${b.author}</div>
                    <div style="display:flex;gap:6px;flex-wrap:wrap;margin-bottom:12px">
                      <span class="badge badge-primary">${cat?.name || 'Khác'}</span>
                      <span class="badge badge-muted">${b.condition}</span>
                    </div>
                    <div style="margin-top:auto;padding-top:10px;border-top:1px solid #f1f5f9;display:flex;justify-content:space-between;font-size:0.8rem;color:#64748b">
                      <span>${owner?.name || 'Sinh viên'}</span>
                      <span>SL: ${b.quantity}</span>
                    </div>
                  </div>
                </div>
              `;
            }).join('') : '<p style="color:#475569">Chưa có sách đang chia sẻ.</p>'}
          </div>
        </div>
      </section>

      <!-- 4-Step T.R.E.E Workflow Section -->
      <section class="fly-section">
        <div class="fly-section-inner">
          <div class="fly-section-head">
            <div>
              <div class="fly-section-eyebrow">Transfer – Retain – Evolve – Education</div>
              <h2 class="fly-section-title">Quy trình luân chuyển <em>4 bước</em></h2>
            </div>
          </div>

          <div class="fly-steps-grid">
            <div class="fly-step-card">
              <div class="fly-step-num">01</div>
              <h3>Đăng hoặc Tìm sách</h3>
              <p>Sinh viên đăng sách không còn dùng lên hệ thống hoặc tìm kiếm giáo trình cần thiết theo danh mục.</p>
            </div>
            <div class="fly-step-card">
              <div class="fly-step-num">02</div>
              <h3>Kiểm duyệt & Xác nhận</h3>
              <p>Quản trị viên duyệt thông tin bài đăng minh bạch; chủ sách xác nhận yêu cầu từ bạn nhận.</p>
            </div>
            <div class="fly-step-card">
              <div class="fly-step-num">03</div>
              <h3>TNV Hỗ trợ bàn giao</h3>
              <p>Đội ngũ Tình nguyện viên kết nối lịch hẹn tại sảnh Khoa Toán–Tin và cấp biên nhận điện tử.</p>
            </div>
            <div class="fly-step-card">
              <div class="fly-step-num">04</div>
              <h3>Chia sẻ lại tri thức</h3>
              <p>Sau khi học xong học phần, sinh viên đăng chia sẻ lại kế thừa phả hệ luân chuyển T.R.E.E.</p>
            </div>
          </div>
        </div>
      </section>

      <!-- Footer -->
      <footer class="fly-footer">
        <div class="fly-footer-inner">
          <div>
            <strong>T.R.E.E – Góc Sách Khoa Toán–Tin</strong> · Transfer – Retain – Evolve – Education
          </div>
          <div style="display:flex;gap:18px;flex-wrap:wrap">
            <a href="#/books" style="color:#475569;text-decoration:none;font-weight:600">Kho sách</a>
            <a href="#/login" style="color:#475569;text-decoration:none;font-weight:600">Đăng nhập</a>
            <a href="#/register" style="color:#475569;text-decoration:none;font-weight:600">Đăng ký</a>
          </div>
        </div>
      </footer>

      ${renderFlyAuthModalShell()}
    </div>
  `;
}

/**
 * Render Kho sách công khai cho khách chưa đăng nhập (#/books & #/books/:id)
 */
function renderGuestCatalog(params = {}, query = {}) {
  $('#app').innerHTML = `
    <div class="fly-page">
      <div class="fly-clouds-layer"></div>
      ${renderFlyHeader('books')}

      <div class="guest-catalog-wrap">
        <div style="display:flex;justify-content:space-between;align-items:flex-end;gap:16px;margin-bottom:24px;flex-wrap:wrap">
          <div>
            <div class="fly-section-eyebrow">Kho sách công khai</div>
            <h1 class="fly-section-title" style="margin:0">Kho sách chia sẻ <em>Khoa Toán–Tin</em></h1>
            <p style="color:#475569;font-size:0.95rem;margin-top:6px">
              Xem trước các giáo trình hiện có. Đăng nhập tài khoản sinh viên để gửi yêu cầu nhận sách hoặc đăng sách mới.
            </p>
          </div>
          <button class="fly-btn-coral" onclick="openFlyAuthModal('login')">
            <span>🔑 Đăng nhập để nhận sách</span>
          </button>
        </div>

        <div id="pageContent"></div>
      </div>

      ${renderFlyAuthModalShell()}

      <div class="modal-overlay" id="modalOverlay" onclick="if(event.target===this)closeModal()">
        <div class="modal" id="modal"></div>
      </div>
    </div>
  `;

  renderPage('books', params, query);
}

/**
 * Mở modal đăng nhập / đăng ký kiểu Fly.io
 */
function openFlyAuthModal(mode = 'login') {
  const modal = $('#flyAuthModal');
  const title = $('#flyAuthModalTitle');
  const body = $('#flyAuthModalBody');
  if (!modal || !body) return;

  if (mode === 'login') {
    title.textContent = 'Đăng nhập hệ thống';
    body.innerHTML = `
      <form id="flyLoginForm">
        <div class="form-group" style="margin-bottom:14px">
          <label class="form-label" style="font-weight:600;font-size:0.85rem;color:#334155;display:block;margin-bottom:6px">Email hoặc Mã SV</label>
          <input class="form-control" name="email" required placeholder="vd: minh@toantin.edu.vn" value="admin@toantin.edu.vn" style="border-radius:10px;padding:10px 14px" />
        </div>
        <div class="form-group" style="margin-bottom:18px">
          <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px">
            <label class="form-label" style="font-weight:600;font-size:0.85rem;color:#334155;margin:0">Mật khẩu</label>
            <a href="#/forgot-password" onclick="closeFlyAuthModal()" style="font-size:0.8rem;color:var(--primary);text-decoration:none">Quên mật khẩu?</a>
          </div>
          <input class="form-control" type="password" name="password" required placeholder="••••••" value="admin123" style="border-radius:10px;padding:10px 14px" />
        </div>
        <button type="submit" class="fly-btn-signup" style="width:100%;justify-content:center;padding:12px;font-size:0.95rem;border-radius:12px">
          Đăng nhập ngay
        </button>
      </form>

      <div style="text-align:center;margin-top:16px;font-size:0.88rem;color:#64748b">
        Chưa có tài khoản? <a href="javascript:void(0)" onclick="openFlyAuthModal('register')" style="color:var(--primary);font-weight:600;text-decoration:none">Đăng ký ngay</a>
      </div>
    `;

    $('#flyLoginForm').onsubmit = (e) => {
      e.preventDefault();
      const fd = new FormData(e.target);
      const res = login(fd.get('email'), fd.get('password'));
      if (res.ok) {
        toast('Đăng nhập thành công!', 'success');
        closeFlyAuthModal();
        const target = (Router.currentRoute === 'books/:id' && Router.currentParams?.id)
          ? `books/${Router.currentParams.id}`
          : (Router.currentRoute === 'books' ? 'books' : 'dashboard');
        Router.navigate(target);
      } else {
        toast(res.msg, 'error');
      }
    };
  } else {
    title.textContent = 'Tạo tài khoản mới';
    body.innerHTML = `
      <form id="flyRegisterForm">
        <div class="form-group" style="margin-bottom:12px">
          <label class="form-label" style="font-weight:600;font-size:0.85rem;color:#334155;display:block;margin-bottom:4px">Họ và tên</label>
          <input class="form-control" name="name" required placeholder="Nguyễn Văn A" style="border-radius:10px;padding:9px 12px" />
        </div>
        <div class="form-group" style="margin-bottom:12px">
          <label class="form-label" style="font-weight:600;font-size:0.85rem;color:#334155;display:block;margin-bottom:4px">Mã sinh viên</label>
          <input class="form-control" name="studentId" required placeholder="SV2026..." style="border-radius:10px;padding:9px 12px" />
        </div>
        <div class="form-group" style="margin-bottom:12px">
          <label class="form-label" style="font-weight:600;font-size:0.85rem;color:#334155;display:block;margin-bottom:4px">Email trường</label>
          <input class="form-control" type="email" name="email" required placeholder="a@toantin.edu.vn" style="border-radius:10px;padding:9px 12px" />
        </div>
        <div class="form-group" style="margin-bottom:16px">
          <label class="form-label" style="font-weight:600;font-size:0.85rem;color:#334155;display:block;margin-bottom:4px">Mật khẩu (ít nhất 6 ký tự)</label>
          <input class="form-control" type="password" name="password" required minlength="6" placeholder="••••••" style="border-radius:10px;padding:9px 12px" />
        </div>
        <button type="submit" class="fly-btn-signup" style="width:100%;justify-content:center;padding:12px;font-size:0.95rem;border-radius:12px">
          Tạo tài khoản miễn phí
        </button>
      </form>

      <div style="text-align:center;margin-top:16px;font-size:0.88rem;color:#64748b">
        Đã có tài khoản? <a href="javascript:void(0)" onclick="openFlyAuthModal('login')" style="color:var(--primary);font-weight:600;text-decoration:none">Đăng nhập</a>
      </div>
    `;

    $('#flyRegisterForm').onsubmit = (e) => {
      e.preventDefault();
      const fd = new FormData(e.target);
      const res = register(Object.fromEntries(fd));
      if (res.ok) {
        toast(res.msg, 'success');
        openFlyAuthModal('login');
      } else {
        toast(res.msg, 'error');
      }
    };
  }

  modal.classList.add('show');
}

function closeFlyAuthModal() {
  $('#flyAuthModal')?.classList.remove('show');
}

/**
 * Đăng nhập nhanh tài khoản demo từ nút bấm
 */
function quickLoginDemo(email, pass) {
  const res = login(email, pass);
  if (res.ok) {
    toast(`Đăng nhập thành công với vai trò: ${roleLabel(state.user.role)}`, 'success');
    Router.navigate('dashboard');
  } else {
    toast(res.msg, 'error');
  }
}
