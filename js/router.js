/* =====================================================
   T.R.E.E – Client-side Router Module
   File: router.js
   Định tuyến view SPA (Hash-based Routing), Route Guards,
   Dynamic Route Params (:id), Query String, Breadcrumbs,
   Đồng bộ URL, History API và Document Title
   ===================================================== */

const Router = {
  routes: {},
  currentRoute: null,
  currentParams: {},
  currentQuery: {},
  _isRouting: false,

  /**
   * Đăng ký một route vào hệ thống
   * @param {string} pattern - Mẫu route (vd: 'dashboard', 'books', 'books/:id', 'login')
   * @param {object} config - Cấu hình: { title, section, auth, roles, guestOnly }
   */
  add(pattern, config) {
    this.routes[pattern] = {
      pattern,
      title: config.title || 'T.R.E.E',
      section: config.section || 'Chính',
      auth: config.auth ?? true,
      roles: config.roles || null,
      guestOnly: config.guestOnly || false,
      ...config
    };
  },

  /**
   * Khởi tạo Router và gắn các trình lắng nghe sự kiện
   */
  init() {
    // Tự động chuyển đường dẫn dạng /books sang #/books nếu truy cập trực tiếp
    const cleanPath = window.location.pathname.replace(/^\/index\.html/, '').replace(/^\//, '').replace(/\/$/, '');
    if (cleanPath && !window.location.hash) {
      window.location.replace(`#/${cleanPath}`);
      return;
    }

    // Lắng nghe sự kiện hashchange và popstate (nút Back/Forward của trình duyệt)
    window.addEventListener('hashchange', () => this.handleRoute());
    window.addEventListener('popstate', () => this.handleRoute());

    // Xử lý đóng mobile sidebar khi click vào thẻ điều hướng
    document.addEventListener('click', (e) => {
      const link = e.target.closest('a[href^="#/"]');
      if (link && !e.ctrlKey && !e.metaKey && !e.shiftKey) {
        document.getElementById('sidebar')?.classList.remove('open');
      }
    });

    // Định tuyến lần đầu khi tải ứng dụng
    this.handleRoute();
  },

  /**
   * Phân tích hash thành { path, segments, query }
   */
  parseHash() {
    let hash = window.location.hash || '';
    if (hash.startsWith('#')) hash = hash.slice(1);
    if (hash.startsWith('/')) hash = hash.slice(1);

    const [pathPart, queryPart] = hash.split('?');
    const query = {};
    if (queryPart) {
      new URLSearchParams(queryPart).forEach((val, key) => {
        query[key] = val;
      });
    }

    const segments = (pathPart || '').split('/').filter(Boolean);
    return {
      path: pathPart || '',
      segments,
      query
    };
  },

  /**
   * Khớp đường dẫn URL với danh sách routes
   */
  match(segments) {
    const pathStr = segments.join('/');

    // 1. Khớp chính xác
    if (this.routes[pathStr]) {
      return { route: this.routes[pathStr], pattern: pathStr, params: {} };
    }

    // 2. Khớp dynamic route có tham số (ví dụ: books/:id)
    for (const [pattern, route] of Object.entries(this.routes)) {
      const patternSegments = pattern.split('/');
      if (patternSegments.length !== segments.length) continue;

      const params = {};
      let matched = true;

      for (let i = 0; i < patternSegments.length; i++) {
        if (patternSegments[i].startsWith(':')) {
          const paramName = patternSegments[i].slice(1);
          params[paramName] = segments[i];
        } else if (patternSegments[i] !== segments[i]) {
          matched = false;
          break;
        }
      }

      if (matched) {
        return { route, pattern, params };
      }
    }

    return null;
  },

  /**
   * Điều hướng đến route mới
   * @param {string} path - Đường dẫn hoặc tên route
   * @param {object} [query] - Query parameters
   * @param {boolean} [replace=false] - Thay thế lịch sử thay vì đẩy thêm
   */
  navigate(path, query = null, replace = false) {
    let target = path || '';
    if (target.startsWith('#')) target = target.slice(1);
    if (target.startsWith('/')) target = target.slice(1);

    if (query && Object.keys(query).length > 0) {
      const qs = new URLSearchParams(query).toString();
      target += (target.includes('?') ? '&' : '?') + qs;
    }

    const newHash = `#/${target}`;
    if (window.location.hash === newHash) {
      this.handleRoute();
    } else if (replace) {
      window.location.replace(newHash);
    } else {
      window.location.hash = newHash;
    }
  },

  /**
   * Xử lý định tuyến chính
   */
  handleRoute() {
    if (this._isRouting) return;
    this._isRouting = true;

    try {
      // Khôi phục session nếu có
      const session = localStorage.getItem('tree_session');
      if (session && !state.user) {
        try {
          state.user = JSON.parse(session);
        } catch (e) {}
      }

      const { path, segments, query } = this.parseHash();

      // Mặc định nếu chưa nhập hash
      if (!path) {
        this.navigate('home', null, true);
        return;
      }

      const matchResult = this.match(segments);

      // Nếu không khớp route nào -> Render 404
      if (!matchResult) {
        this.render404(path);
        return;
      }

      const { route, pattern, params } = matchResult;

      // 1. Guard: Route cần đăng nhập (auth: true)
      if (route.auth && !state.user) {
        toast('Vui lòng đăng nhập để tiếp tục.', 'warning');
        this.navigate('login', { redirect: path }, true);
        return;
      }

      // 2. Guard: Route chỉ dành cho khách (guestOnly: true)
      if (route.guestOnly && state.user) {
        this.navigate('dashboard', null, true);
        return;
      }

      // 3. Guard: Kiểm tra quyền Role (RBAC)
      if (route.roles && route.roles.length > 0 && state.user) {
        const userRole = state.user.role;
        const hasPermission = route.roles.includes(userRole) || (route.roles.includes('volunteer') && isVolunteer());
        if (!hasPermission) {
          toast('Bạn không có quyền truy cập trang này!', 'error');
          this.navigate('dashboard', null, true);
          return;
        }
      }

      // Lưu state hiện tại
      this.currentRoute = pattern;
      this.currentParams = params;
      this.currentQuery = query;
      const basePage = pattern.split('/')[0];
      state.page = basePage;

      // Cập nhật Document Title
      document.title = `${route.title} | T.R.E.E Góc Sách Toán–Tin`;

      // Đóng modal nếu người dùng bấm Back/Forward ra khỏi route chi tiết (:id)
      if (!params.id && $('#modalOverlay')?.classList.contains('show')) {
        closeModal(true);
      }

      // Đóng mobile sidebar khi chuyển trang
      document.getElementById('sidebar')?.classList.remove('open');

      // Phân luồng render:
      if (basePage === 'home') {
        renderLandingPage();
      } else if (!state.user) {
        if (basePage === 'books') {
          renderGuestCatalog(params, query);
        } else if (basePage === 'forgot-password') {
          renderForgotPassword($('#app'));
        } else {
          renderAuth(basePage);
        }
      } else {
        // Trang ứng dụng (Đã đăng nhập)
        if (!$('#pageContent') || !$('#sidebar')) {
          renderApp();
        } else {
          // Ứng dụng đã render shell: cập nhật Topbar, Sidebar, và View
          this.updateTopbar(route);
          this.updateSidebar(basePage);
          renderPage(basePage, params, query);
        }
      }
    } finally {
      this._isRouting = false;
    }
  },

  /**
   * Cập nhật tiêu đề và breadcrumb trong Topbar
   */
  updateTopbar(route) {
    const titleEl = document.getElementById('pageTitle');
    if (titleEl) {
      titleEl.textContent = route.title;
    }

    const breadcrumbEl = document.getElementById('topbarBreadcrumb');
    if (breadcrumbEl) {
      this.renderBreadcrumb(route, breadcrumbEl);
    }
  },

  /**
   * Render Breadcrumb
   */
  renderBreadcrumb(route, el) {
    const items = [
      { label: 'Trang chủ', link: '#/dashboard' }
    ];

    if (route.section && route.section !== 'Chính') {
      items.push({ label: route.section, link: null });
    }

    items.push({ label: route.title, link: null, active: true });

    el.innerHTML = items.map((item, idx) => {
      const isLast = idx === items.length - 1;
      if (item.link && !isLast) {
        return `<a href="${item.link}">${item.label}</a><span class="sep">/</span>`;
      }
      return `<span class="${isLast ? 'current' : ''}">${item.label}</span>${!isLast ? '<span class="sep">/</span>' : ''}`;
    }).join('');
  },

  /**
   * Đồng bộ menu active trên Sidebar
   */
  updateSidebar(basePage) {
    document.querySelectorAll('.sidebar .nav-item').forEach(item => {
      const routeAttr = item.getAttribute('data-route');
      const hrefAttr = item.getAttribute('href') || '';
      if (routeAttr === basePage || hrefAttr === `#/${basePage}`) {
        item.classList.add('active');
      } else {
        item.classList.remove('active');
      }
    });
  },

  /**
   * Render view lỗi 404 – Không tìm thấy route
   */
  render404(path) {
    document.title = '404 – Không tìm thấy trang | T.R.E.E Góc Sách Toán–Tin';

    if (!state.user) {
      $('#app').innerHTML = `
        <div class="fly-page" style="justify-content:center;align-items:center;padding:30px">
          <div class="fly-clouds-layer"></div>
          <div class="auth-card" style="text-align:center;max-width:520px">
            <div style="font-size:3.5rem;margin-bottom:10px">🧭</div>
            <h2 style="font-size:1.5rem;font-weight:800;color:var(--text);margin-bottom:8px">404 – Không tìm thấy trang</h2>
            <p style="color:var(--muted);font-size:0.95rem;margin-bottom:24px;line-height:1.6">
              Đường dẫn <code>#/${path}</code> không tồn tại trong hệ thống.
            </p>
            <div style="display:flex;gap:12px;justify-content:center;flex-wrap:wrap">
              <button class="fly-btn-coral" onclick="Router.navigate('home')">Về Trang chủ</button>
              <button class="fly-btn-login" onclick="Router.navigate('books')">📚 Xem Kho sách</button>
            </div>
          </div>
        </div>
      `;
      return;
    }

    if (!$('#pageContent') || !$('#sidebar')) {
      renderApp();
    }

    const titleEl = document.getElementById('pageTitle');
    if (titleEl) titleEl.textContent = '404 – Không tìm thấy trang';

    const breadcrumbEl = document.getElementById('topbarBreadcrumb');
    if (breadcrumbEl) {
      breadcrumbEl.innerHTML = `<a href="#/dashboard">Trang chủ</a><span class="sep">/</span><span class="current">404</span>`;
    }

    document.querySelectorAll('.sidebar .nav-item').forEach(item => item.classList.remove('active'));

    const el = $('#pageContent');
    if (el) {
      el.innerHTML = `
        <div class="card" style="text-align:center;padding:50px 24px;max-width:620px;margin:30px auto;border-radius:16px;box-shadow:var(--shadow-lg)">
          <div style="font-size:4rem;margin-bottom:12px;filter:drop-shadow(0 4px 12px rgba(0,0,0,0.1))">🧭</div>
          <h2 style="font-size:1.6rem;font-weight:800;color:var(--text);margin-bottom:8px">404 – Không tìm thấy trang</h2>
          <p style="color:var(--muted);font-size:0.95rem;margin-bottom:24px;line-height:1.6">
            Đường dẫn <code>#/${path}</code> bạn yêu cầu không tồn tại hoặc đã được thay đổi trong hệ thống.
          </p>
          <div style="display:flex;gap:12px;justify-content:center;flex-wrap:wrap">
            <button class="btn btn-primary" onclick="Router.navigate('dashboard')">
              <span>📊</span> Quay về Tổng quan
            </button>
            <button class="btn btn-secondary" onclick="Router.navigate('books')">
              <span>📚</span> Đến Kho sách
            </button>
          </div>
        </div>
      `;
    }
  }
};

// ==================== ĐĂNG KÝ CÁC ROUTES ====================
[
  ['home',                 { title: 'T.R.E.E – Góc Sách Toán–Tin | Hệ thống chia sẻ sách', section: 'Trang chủ', auth: false }],
  ['dashboard',            { title: 'Tổng quan hệ thống', section: 'Chính' }],
  ['books',                { title: 'Kho sách chia sẻ', section: 'Chính', auth: false }],
  ['books/:id',            { title: 'Chi tiết sách', section: 'Chính', auth: false }],
  ['post',                 { title: 'Đăng sách mới', section: 'Chính' }],
  ['my-books',             { title: 'Sách của tôi', section: 'Chính' }],
  ['requests',             { title: 'Yêu cầu nhận sách', section: 'Chính' }],
  ['requests/:id',         { title: 'Tiến trình yêu cầu', section: 'Chính' }],
  ['reshare',              { title: 'Sách đã nhận & Chia sẻ lại', section: 'Chính' }],
  ['notifications',        { title: 'Hộp thư thông báo', section: 'Chính' }],
  ['volunteer',            { title: 'Hỗ trợ bàn giao', section: 'Tình nguyện', roles: ['volunteer', 'admin'] }],
  ['admin-books',          { title: 'Duyệt bài đăng sách', section: 'Quản trị', roles: ['admin'] }],
  ['admin-users',          { title: 'Quản lý tài khoản', section: 'Quản trị', roles: ['admin'] }],
  ['admin-categories',     { title: 'Quản lý danh mục', section: 'Quản trị', roles: ['admin'] }],
  ['admin-stats',          { title: 'Thống kê & Báo cáo', section: 'Quản trị', roles: ['admin'] }],
  ['admin-permissions',    { title: 'Ma trận vai trò & Phân quyền', section: 'Quản trị', roles: ['admin'] }],
  ['admin-volunteer-apps', { title: 'Đơn đăng ký Tình nguyện viên', section: 'Quản trị', roles: ['admin'] }],
  ['admin-reports',        { title: 'Báo cáo vi phạm', section: 'Quản trị', roles: ['admin'] }],
  ['admin-logs',           { title: 'Nhật ký hệ thống', section: 'Quản trị', roles: ['admin'] }],
  ['profile',              { title: 'Hồ sơ cá nhân', section: 'Cá nhân' }],
  ['login',                { title: 'Đăng nhập', section: 'Xác thực', auth: false, guestOnly: true }],
  ['register',             { title: 'Đăng ký tài khoản', section: 'Xác thực', auth: false, guestOnly: true }],
  ['forgot-password',      { title: 'Quên mật khẩu', section: 'Xác thực', auth: false, guestOnly: true }]
].forEach(([pattern, config]) => Router.add(pattern, config));
