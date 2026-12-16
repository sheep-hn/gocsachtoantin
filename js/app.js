/* =====================================================
   T.R.E.E – Main Application
   File: app.js
   Điều hướng, render trang, xử lý sự kiện
   ===================================================== */

// ==================== STATE ====================
let state = {
  user: null,
  page: 'dashboard',
  filters: { q: '', category: '' },
  reportFilter: 'all',
  logFilter: '' ,
};

// ==================== RENDER ROOT ====================
function render() {
  // Khôi phục session nếu có
  const session = localStorage.getItem('tree_session');
  if (session && !state.user) {
    try {
      state.user = JSON.parse(session);
    } catch (e) {}
  }

  if (!state.user) {
    renderAuth();
    return;
  }
  renderApp();
}

// ==================== AUTH PAGE ====================
function renderAuth() {
  $('#app').innerHTML = `
    <div class="auth-page">
      <div class="auth-card">
        <div class="auth-logo">
          <div class="logo-icon">T</div>
          <div class="logo-text" style="font-size:1.3rem;font-weight:700">
            T.R.E.E <span style="color:#14b8a6">Góc Sách</span>
          </div>
          <p style="color:var(--muted);font-size:0.9rem;margin-top:6px">
            Hệ thống chia sẻ sách Khoa Toán–Tin
          </p>
        </div>
        <div class="auth-tabs">
          <button class="auth-tab active" data-tab="login">Đăng nhập</button>
          <button class="auth-tab" data-tab="register">Đăng ký</button>
        </div>
        <div id="authForm"></div>
        <div style="margin-top:20px;padding:12px;background:#f8fafc;border-radius:8px;font-size:0.8rem;color:var(--muted)">
          <strong>Tài khoản demo:</strong><br>
          Admin: admin@toantin.edu.vn / admin123<br>
          Sinh viên: minh@toantin.edu.vn / 123456<br>
          TNV: hieu@toantin.edu.vn / 123456
        </div>
      </div>
    </div>
  `;

  renderAuthForm('login');

  $$('.auth-tab').forEach(t => {
    t.addEventListener('click', () => {
      $$('.auth-tab').forEach(x => x.classList.remove('active'));
      t.classList.add('active');
      renderAuthForm(t.dataset.tab);
    });
  });
}

function renderAuthForm(tab) {
  if (tab === 'login') {
    $('#authForm').innerHTML = `
      <form id="loginForm">
        <div class="form-group">
          <label class="form-label">Email hoặc Mã sinh viên</label>
          <input class="form-control" name="email" required placeholder="vd: minh@toantin.edu.vn" />
        </div>
        <div class="form-group">
          <label class="form-label">Mật khẩu</label>
          <input class="form-control" type="password" name="password" required placeholder="••••••" />
        </div>
        <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center;padding:12px">
          Đăng nhập
        </button>
      </form>
    `;

    $('#loginForm').onsubmit = (e) => {
      e.preventDefault();
      const fd = new FormData(e.target);
      const res = login(fd.get('email'), fd.get('password'));
      if (res.ok) {
        toast('Đăng nhập thành công!', 'success');
        state.page = 'dashboard';
        render();
      } else {
        toast(res.msg, 'error');
      }
    };
  } else {
    $('#authForm').innerHTML = `
      <form id="registerForm">
        <div class="form-group">
          <label class="form-label">Họ và tên</label>
          <input class="form-control" name="name" required />
        </div>
        <div class="form-group">
          <label class="form-label">Mã sinh viên</label>
          <input class="form-control" name="studentId" required placeholder="SVxxx" />
        </div>
        <div class="form-group">
          <label class="form-label">Email trường</label>
          <input class="form-control" type="email" name="email" required />
        </div>
        <div class="form-group">
          <label class="form-label">Số điện thoại</label>
          <input class="form-control" name="phone" />
        </div>
        <div class="form-group">
          <label class="form-label">Mật khẩu</label>
          <input class="form-control" type="password" name="password" required minlength="6" />
        </div>
        <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center;padding:12px">
          Đăng ký
        </button>
      </form>
    `;

    $('#registerForm').onsubmit = (e) => {
      e.preventDefault();
      const fd = new FormData(e.target);
      const res = register(Object.fromEntries(fd));
      if (res.ok) {
        toast(res.msg, 'success');
        $$('.auth-tab')[0].click();
      } else {
        toast(res.msg, 'error');
      }
    };
  }
}

// ==================== APP SHELL ====================
function renderApp() {
  const page = state.page;
  const unreadNotificationCount = (DB.get().notifications || [])
    .filter(notification => notification.userId === state.user.id && !notification.isRead).length;

  $('#app').innerHTML = `
    <div class="app">
      <aside class="sidebar" id="sidebar">
        <div class="sidebar-header">
          <a class="logo" href="#" onclick="nav('dashboard');return false">
            <div class="logo-icon">T</div>
            <div class="logo-text">T.R.E.E <span>Góc Sách</span></div>
          </a>
        </div>
        <nav class="nav-menu">
          <div class="nav-section">
            <div class="nav-section-title">Chính</div>
            <button class="nav-item ${page === 'dashboard' ? 'active' : ''}" data-route="dashboard" onclick="nav('dashboard')">
              <span class="icon">📊</span> Tổng quan
            </button>
            <button class="nav-item ${page === 'books' ? 'active' : ''}" data-route="books" onclick="nav('books')">
              <span class="icon">📚</span> Kho sách
            </button>
            <button class="nav-item ${page === 'post' ? 'active' : ''}" data-route="post" onclick="nav('post')">
              <span class="icon">➕</span> Đăng sách
            </button>
            <button class="nav-item ${page === 'my-books' ? 'active' : ''}" data-route="my-books" onclick="nav('my-books')">
              <span class="icon">📖</span> Sách của tôi
            </button>
            <button class="nav-item ${page === 'requests' ? 'active' : ''}" data-route="requests" onclick="nav('requests')">
              <span class="icon">📩</span> Yêu cầu nhận
            </button>
            <button class="nav-item ${page === 'notifications' ? 'active' : ''}" data-route="notifications" onclick="nav('notifications')">
              <span class="icon">🔔</span> Thông báo
              ${unreadNotificationCount ? `<span class="badge badge-warning">${unreadNotificationCount}</span>` : ''}
            </button>
            <button class="nav-item ${page === 'reshare' ? 'active' : ''}" data-route="reshare" onclick="nav('reshare')">
              <span class="icon">🔄</span> Chia sẻ lại
            </button>
          </div>

          ${isVolunteer() ? `
          <div class="nav-section">
            <div class="nav-section-title">Tình nguyện</div>
            <button class="nav-item ${page === 'volunteer' ? 'active' : ''}" data-route="volunteer" onclick="nav('volunteer')">
              <span class="icon">🤝</span> Hỗ trợ bàn giao
            </button>
          </div>` : ''}

          ${isAdmin() ? `
          <div class="nav-section">
            <div class="nav-section-title">Quản trị</div>
            <button class="nav-item ${page === 'admin-books' ? 'active' : ''}" data-route="admin-books" onclick="nav('admin-books')">
              <span class="icon">✅</span> Duyệt sách
            </button>
            <button class="nav-item ${page === 'admin-users' ? 'active' : ''}" data-route="admin-users" onclick="nav('admin-users')">
              <span class="icon">👥</span> Tài khoản
            </button>
            <button class="nav-item ${page === 'admin-categories' ? 'active' : ''}" data-route="admin-categories" onclick="nav('admin-categories')">
              <span class="icon">🗂️</span> Danh mục
            </button>
            <button class="nav-item ${page === 'admin-stats' ? 'active' : ''}" data-route="admin-stats" onclick="nav('admin-stats')">
              <span class="icon">📈</span> Thống kê
            </button>
            <button class="nav-item ${page === 'admin-permissions' ? 'active' : ''}" data-route="admin-permissions" onclick="nav('admin-permissions')">
              <span class="icon">🔐</span> Phân quyền
            </button>
            <button class="nav-item ${page === 'admin-volunteer-apps' ? 'active' : ''}" data-route="admin-volunteer-apps" onclick="nav('admin-volunteer-apps')">
              <span class="icon">🙋</span> Đơn TNV
            </button>
            <button class="nav-item ${page === 'admin-reports' ? 'active' : ''}" data-route="admin-reports" onclick="nav('admin-reports')">
              <span class="icon">🚩</span> Báo cáo vi phạm
            </button>
            <button class="nav-item ${page === 'admin-logs' ? 'active' : ''}" data-route="admin-logs" onclick="nav('admin-logs')">
              <span class="icon">📋</span> Nhật ký
            </button>
          </div>` : ''}

          <div class="nav-section">
            <div class="nav-section-title">Cá nhân</div>
            <button class="nav-item ${page === 'profile' ? 'active' : ''}" data-route="profile" onclick="nav('profile')">
              <span class="icon">👤</span> Hồ sơ
            </button>
          </div>
        </nav>

        <div class="sidebar-footer">
          <div class="user-info">
            <div class="user-avatar">${state.user.name.charAt(0)}</div>
            <div class="user-meta">
              <div class="user-name">${state.user.name}</div>
              <div class="user-role">${roleLabel(state.user.role)}</div>
            </div>
            <button class="btn btn-sm btn-secondary" onclick="logout()" title="Đăng xuất">⏻</button>
          </div>
        </div>
      </aside>

      <div class="main">
        <div class="topbar">
          <div class="topbar-left">
            <button class="mobile-menu-btn" onclick="document.getElementById('sidebar').classList.toggle('open')">☰</button>
            <h1 class="page-title" id="pageTitle">${pageTitle(page)}</h1>
          </div>
          <div class="topbar-right">
            <span class="badge badge-primary">${roleLabel(state.user.role)}</span>
          </div>
        </div>
        <div class="content" id="pageContent"></div>
      </div>
    </div>

    <div class="modal-overlay" id="modalOverlay" onclick="if(event.target===this)closeModal()">
      <div class="modal" id="modal"></div>
    </div>
  `;

  renderPage(page);
}

function pageTitle(p) {
  const map = {
    dashboard:          'Tổng quan hệ thống',
    books:              'Kho sách chia sẻ',
    post:               'Đăng sách mới',
    'my-books':         'Sách của tôi',
    requests:           'Yêu cầu nhận sách',
    notifications:      'Hộp thư thông báo',
    volunteer:          'Hỗ trợ bàn giao',
    'admin-books':      'Duyệt bài đăng sách',
    'admin-users':      'Quản lý tài khoản',
    'admin-categories': 'Quản lý danh mục',
    'admin-stats':      'Thống kê & Báo cáo',
    profile:            'Hồ sơ cá nhân'
  };
  return map[p] || 'T.R.E.E';
}

function nav(page) {
  state.filters = { q: '', category: '' };
  document.getElementById('sidebar')?.classList.remove('open');
  Router.navigate(page);
}

function renderPage(page) {
  const el = $('#pageContent');
  const pages = {
    dashboard:          renderDashboard,
    books:              renderBooks,
    post:               renderPostBook,
    'my-books':         renderMyBooks,
    requests:           renderRequests,
    notifications:      renderNotifications,
    reshare:            renderReshare,
    volunteer:          renderVolunteer,
    'admin-books':      renderAdminBooks,
    'admin-users':      renderAdminUsers,
    'admin-categories': renderAdminCategories,
    'admin-stats':      renderAdminStats,
    'admin-permissions': renderAdminPermissions,
    'admin-volunteer-apps': renderAdminVolunteerApplications,
    'admin-reports':    renderAdminReports,
    'admin-logs':       renderAdminLogs,
    profile:            renderProfile
  };
  (pages[page] || renderDashboard)(el);
}

// ==================== DASHBOARD ====================
function renderDashboard(el) {
  const data = DB.get();
  const myBooks = data.books.filter(b => b.ownerId === state.user.id);
  const myRequests = data.requests.filter(r => r.requesterId === state.user.id);
  const pendingBooks = data.books.filter(b => b.status === 'pending').length;
  const activeBooks = data.books.filter(b => b.status === 'active').length;
  const pendingReqs = data.requests.filter(r => r.status === 'pending').length;

  el.innerHTML = `
    <div class="stats-grid">
      <div class="stat-card">
        <div class="stat-icon" style="background:#ccfbf1">📚</div>
        <div><div class="stat-value">${activeBooks}</div><div class="stat-label">Sách đang chia sẻ</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background:#fef3c7">⏳</div>
        <div><div class="stat-value">${pendingBooks}</div><div class="stat-label">Chờ duyệt</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background:#dbeafe">📩</div>
        <div><div class="stat-value">${pendingReqs}</div><div class="stat-label">Yêu cầu chờ xử lý</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background:#e0e7ff">👥</div>
        <div><div class="stat-value">${data.users.filter(u => u.status === 'active').length}</div><div class="stat-label">Người dùng hoạt động</div></div>
      </div>
    </div>

    <div style="display:grid;grid-template-columns:1fr 1fr;gap:20px" class="dash-grid">
      <div class="card">
        <div class="card-header"><div class="card-title">Sách mới đăng gần đây</div></div>
        <div class="card-body" style="padding:0">
          <div class="table-wrap">
            <table class="data-table">
              <thead>
                <tr><th>Tên sách</th><th>Danh mục</th><th>Trạng thái</th><th>Ngày</th></tr>
              </thead>
              <tbody>
                ${data.books.slice().sort((a, b) => b.createdAt.localeCompare(a.createdAt)).slice(0, 5).map(b => `
                  <tr>
                    <td><strong>${b.title}</strong><br><small style="color:var(--muted)">${b.author}</small></td>
                    <td>${getCategory(b.categoryId)?.name || '—'}</td>
                    <td>${statusBadge(b.status)}</td>
                    <td>${formatDate(b.createdAt)}</td>
                  </tr>
                `).join('') || '<tr><td colspan="4" style="text-align:center;color:var(--muted)">Chưa có sách</td></tr>'}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      <div class="card">
        <div class="card-header"><div class="card-title">Hoạt động của bạn</div></div>
        <div class="card-body">
          <p style="margin-bottom:12px"><strong>${myBooks.length}</strong> sách bạn đã đăng</p>
          <p style="margin-bottom:12px"><strong>${myRequests.length}</strong> yêu cầu bạn đã gửi</p>
          <p style="margin-bottom:16px">
            <strong>${data.requests.filter(r => getBook(r.bookId)?.ownerId === state.user.id).length}</strong>
            yêu cầu đến sách của bạn
          </p>
          <button class="btn btn-primary btn-sm" onclick="nav('post')">➕ Đăng sách mới</button>
          <button class="btn btn-secondary btn-sm" onclick="nav('books')" style="margin-left:8px">📚 Xem kho sách</button>
        </div>
      </div>
    </div>
  `;
}

// ==================== BOOKS LIST ====================
function renderBooks(el) {
  const data = DB.get();
  let books = data.books.filter(b => b.status === 'active' || (isAdmin() && b.status !== 'hidden'));

  if (state.filters.q) {
    const q = state.filters.q.toLowerCase();
    books = books.filter(b =>
      b.title.toLowerCase().includes(q) ||
      b.author.toLowerCase().includes(q) ||
      (b.description || '').toLowerCase().includes(q)
    );
  }
  if (state.filters.category) {
    books = books.filter(b => b.categoryId == state.filters.category);
  }

  el.innerHTML = `
    <div class="search-bar">
      <input class="form-control" id="searchQ" placeholder="🔍 Tìm tên sách, tác giả..." value="${state.filters.q}" />
      <select class="form-control" id="filterCat" style="max-width:180px">
        <option value="">Tất cả danh mục</option>
        ${data.categories.map(c => `
          <option value="${c.id}" ${state.filters.category == c.id ? 'selected' : ''}>${c.name}</option>
        `).join('')}
      </select>
      <button class="btn btn-primary" onclick="applyBookFilters()">Lọc</button>
      <button class="btn btn-secondary" onclick="state.filters={q:'',category:''};nav('books')">Xóa lọc</button>
      <button class="btn btn-secondary" onclick="exportBooks()">📥 Xuất Excel</button>
    </div>

    <div class="books-grid">
      ${books.length ? books.map(b => {
        const owner = getUser(b.ownerId);
        const cat = getCategory(b.categoryId);
        return `
          <div class="book-card" onclick="viewBook(${b.id})">
            <div class="book-cover">
              ${bookCoverMarkup(b)}
              <div class="status-badge">${statusBadge(b.status)}</div>
            </div>
            <div class="book-body">
              <div class="book-title">${b.title}</div>
              <div class="book-author">${b.author}</div>
              <div class="book-meta">
                <span class="badge badge-primary">${cat?.name || '—'}</span>
                <span class="badge badge-muted">${b.condition}</span>
                <span class="badge badge-info">SL: ${b.quantity}</span>
              </div>
              <div class="book-footer">
                <span>${owner?.name || '—'}</span>
                <span>${formatDate(b.createdAt)}</span>
              </div>
            </div>
          </div>
        `;
      }).join('') : `
        <div class="empty-state" style="grid-column:1/-1">
          <div class="emoji">📭</div>
          <p>Không tìm thấy sách phù hợp</p>
        </div>
      `}
    </div>
  `;
}

function applyBookFilters() {
  state.filters.q = $('#searchQ')?.value || '';
  state.filters.category = $('#filterCat')?.value || '';
  renderPage('books');
}

function exportBooks() {
  const data = DB.get();
  let books = data.books.filter(book => book.status === 'active' || (isAdmin() && book.status !== 'hidden'));
  if (state.filters.q) {
    const query = state.filters.q.toLowerCase();
    books = books.filter(book =>
      book.title.toLowerCase().includes(query) ||
      book.author.toLowerCase().includes(query) ||
      (book.description || '').toLowerCase().includes(query)
    );
  }
  if (state.filters.category) {
    books = books.filter(book => book.categoryId == state.filters.category);
  }
  exportExcelFile('kho-sach', 'Kho sach', ['ID', 'Tên sách', 'Tác giả', 'Danh mục', 'Người đăng', 'Số lượng', 'Tình trạng', 'Ngày đăng'],
    books.map(book => [
      book.id, book.title, book.author, getCategory(book.categoryId)?.name || '—',
      getUser(book.ownerId)?.name || '—', book.quantity, book.status, formatDate(book.createdAt)
    ]));
}

function viewBook(id) {
  openModal(renderBookDetail(id));
}

function renderBookDetail(id) {
  const b = getBook(id);
  if (!b) return '<p>Không tìm thấy sách</p>';

  const owner = getUser(b.ownerId);
  const cat = getCategory(b.categoryId);
  const isOwner = state.user.id === b.ownerId;
  const canRequest = !isOwner && b.status === 'active' && b.quantity > 0;

  return `
    <div class="modal-header">
      <div class="modal-title">${b.title}</div>
      <button class="modal-close" onclick="closeModal()">×</button>
    </div>
    <div class="modal-body">
      <div style="display:flex;gap:20px;margin-bottom:20px">
        <div class="book-detail-cover">${bookCoverMarkup(b)}</div>
        <div>
          <p style="color:var(--muted);margin-bottom:6px">${b.author}</p>
          <div style="display:flex;flex-wrap:wrap;gap:6px;margin-bottom:10px">
            ${statusBadge(b.status)}
            <span class="badge badge-primary">${cat?.name}</span>
            <span class="badge badge-muted">${b.condition}</span>
          </div>
          <p style="font-size:0.9rem"><strong>Số lượng còn:</strong> ${b.quantity}</p>
          <p style="font-size:0.9rem"><strong>Hình thức bàn giao:</strong> ${b.handover || '—'}</p>
          <p style="font-size:0.9rem"><strong>Người chia sẻ:</strong> ${owner?.name} (${owner?.studentId})</p>
        </div>
      </div>
      <div class="form-group">
        <label class="form-label">Mô tả</label>
        <p style="font-size:0.95rem;color:var(--muted)">${b.description || 'Không có mô tả'}</p>
      </div>
      ${canRequest ? `
        <div class="form-group">
          <label class="form-label">Lời nhắn khi yêu cầu</label>
          <textarea class="form-control" id="reqMessage" placeholder="Xin chào, mình muốn nhận cuốn sách này..."></textarea>
        </div>
        <div class="form-group">
          <label class="form-label">Phương thức nhận dự kiến</label>
          <input class="form-control" id="reqMethod" placeholder="Ví dụ: trực tiếp tại trường" />
        </div>
        <div class="form-group">
          <label class="form-label">Thời gian nhận dự kiến</label>
          <input class="form-control" id="reqTime" type="datetime-local" />
        </div>
      ` : ''}
    </div>
    <div class="modal-footer">
      <button class="btn btn-secondary" onclick="closeModal()">Đóng</button>
      ${!isOwner ? `<button class="btn btn-danger" onclick="reportBook(${b.id})">🚩 Báo cáo</button>` : ''}
      ${canRequest ? `<button class="btn btn-primary" onclick="sendRequest(${b.id})">📩 Gửi yêu cầu nhận sách</button>` : ''}
      ${isOwner ? `<button class="btn btn-secondary" onclick="closeModal();nav('my-books')">Quản lý sách của tôi</button>` : ''}
    </div>
  `;
}

function canCancelRequest(status) {
  return ['pending', 'confirmed', 'accepted', 'arranging'].includes(status);
}

function appendRequestStatus(request, fromStatus, toStatus, changedBy, note, changedAt) {
  if (!Array.isArray(request.statusHistory)) request.statusHistory = [];
  request.statusHistory.push({ fromStatus, toStatus, changedBy, note, changedAt });
}

function addRequestNotification(data, userId, title, content, type, requestId, createdAt) {
  if (!Array.isArray(data.notifications)) data.notifications = [];
  if (!data.nextIds) data.nextIds = {};
  const nextId = data.notifications.reduce((max, notification) => Math.max(max, Number(notification.id) || 0), 0) + 1;
  data.nextIds.notification = Math.max(Number(data.nextIds.notification) || 1, nextId);
  data.notifications.unshift({
    id: data.nextIds.notification++,
    userId,
    title,
    content,
    type,
    relatedType: 'request',
    relatedId: requestId,
    isRead: false,
    createdAt
  });
}

function sendRequest(bookId) {
  const msg = $('#reqMessage')?.value || '';
  const preferredMethod = $('#reqMethod')?.value.trim() || '';
  const preferredTimeInput = $('#reqTime')?.value || '';
  const preferredTime = preferredTimeInput ? new Date(preferredTimeInput) : null;
  if (preferredTime && Number.isNaN(preferredTime.getTime())) {
    toast('Thời gian nhận dự kiến không hợp lệ.', 'error');
    return;
  }

  let error = '';
  DB.update(data => {
    const requester = data.users.find(user => user.id === state.user?.id);
    const book = data.books.find(item => item.id === Number(bookId));
    if (!requester || requester.status !== 'active') {
      error = 'Vui lòng đăng nhập bằng tài khoản đang hoạt động.';
      return;
    }
    if (!book || book.status !== 'active' || book.quantity < 1) {
      error = 'Sách không còn khả dụng để nhận.';
      return;
    }
    if (book.ownerId === requester.id) {
      error = 'Bạn không thể yêu cầu nhận sách của chính mình.';
      return;
    }
    const owner = data.users.find(user => user.id === book.ownerId);
    if (!owner) {
      error = 'Không tìm thấy người chia sẻ sách này.';
      return;
    }
    if (data.requests.some(request =>
      request.bookId === book.id &&
      request.requesterId === requester.id &&
      ['pending', 'confirmed', 'accepted', 'arranging', 'scheduled', 'waiting_volunteer'].includes(request.status)
    )) {
      error = 'Bạn đã gửi yêu cầu cho sách này rồi.';
      return;
    }

    const timestamp = new Date().toISOString();
    const requestId = data.nextIds.request++;
    const request = {
      id: requestId,
      bookId: book.id,
      requesterId: requester.id,
      message: msg.trim(),
      preferredMethod,
      preferredTime: preferredTime ? preferredTime.toISOString() : '',
      status: 'pending',
      note: '',
      cancelReason: '',
      statusHistory: [],
      createdAt: timestamp,
      updatedAt: timestamp
    };
    appendRequestStatus(request, null, 'pending', requester.id, 'Gửi yêu cầu nhận sách', timestamp);
    data.requests.push(request);
    addRequestNotification(
      data,
      requester.id,
      'Đã gửi yêu cầu nhận sách',
      `Yêu cầu nhận cuốn "${book.title}" đã được gửi và đang chờ xác nhận.`,
      'request_created',
      requestId,
      timestamp
    );
    addRequestNotification(
      data,
      owner.id,
      'Yêu cầu nhận sách mới',
      `${requester.name} vừa gửi yêu cầu nhận cuốn "${book.title}" của bạn.`,
      'request_created',
      requestId,
      timestamp
    );
  });

  if (error) {
    toast(error, 'error');
    return;
  }
  toast('Đã gửi yêu cầu nhận sách!', 'success');
  closeModal();
  render();
}

// ==================== POST BOOK ====================
function renderPostBook(el) {
  const data = DB.get();

  el.innerHTML = `
    <div class="card" style="max-width:640px">
      <div class="card-header"><div class="card-title">📝 Đăng sách muốn chia sẻ</div></div>
      <div class="card-body">
        <form id="postBookForm">
          <div class="form-group">
            <label class="form-label">Tên sách *</label>
            <input class="form-control" name="title" required placeholder="Ví dụ: Giải tích 1" />
          </div>
          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Tác giả *</label>
              <input class="form-control" name="author" required />
            </div>
            <div class="form-group">
              <label class="form-label">Danh mục *</label>
              <select class="form-control" name="categoryId" required>
                ${data.categories.map(c => `<option value="${c.id}">${c.name}</option>`).join('')}
              </select>
            </div>
          </div>
          <div class="form-group">
            <label class="form-label">Mô tả</label>
            <textarea class="form-control" name="description" placeholder="Tình trạng sách, ghi chú thêm..."></textarea>
          </div>
          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Tình trạng sách</label>
              <select class="form-control" name="condition">
                <option>Mới</option>
                <option>Tốt</option>
                <option selected>Khá</option>
                <option>Trung bình</option>
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Số lượng</label>
              <input class="form-control" type="number" name="quantity" value="1" min="1" />
            </div>
          </div>
          <div class="form-group">
            <label class="form-label">Hình thức bàn giao</label>
            <input class="form-control" name="handover" placeholder="Trực tiếp tại trường / Giao tận nơi..." />
          </div>
          <button type="submit" class="btn btn-primary">Đăng sách (chờ duyệt)</button>
        </form>
      </div>
    </div>
  `;

  $('#postBookForm').onsubmit = (e) => {
    e.preventDefault();
    const fd = new FormData(e.target);

    DB.update(data => {
      data.books.push({
        id: data.nextIds.book++,
        title: fd.get('title'),
        author: fd.get('author'),
        categoryId: +fd.get('categoryId'),
        description: fd.get('description'),
        condition: fd.get('condition'),
        quantity: +fd.get('quantity') || 1,
        handover: fd.get('handover'),
        image: '',
        ownerId: state.user.id,
        status: 'pending',
        createdAt: new Date().toISOString().slice(0, 10)
      });
    });

    toast('Đã đăng sách! Chờ quản trị viên duyệt.', 'success');
    nav('my-books');
  };
}

// ==================== MY BOOKS ====================
function renderMyBooks(el) {
  const data = DB.get();
  const books = data.books.filter(b => b.ownerId === state.user.id);

  el.innerHTML = `
    <div class="card">
      <div class="card-header">
        <div class="card-title">Sách tôi đã đăng (${books.length})</div>
        <div>
          <button class="btn btn-secondary btn-sm" onclick="exportMyBooks()">📥 Xuất Excel</button>
          <button class="btn btn-primary btn-sm" onclick="nav('post')">➕ Đăng mới</button>
        </div>
      </div>
      <div class="table-wrap">
        <table class="data-table">
          <thead>
            <tr>
              <th>ID</th><th>Tên sách</th><th>Danh mục</th><th>SL</th>
              <th>Trạng thái</th><th>Ngày đăng</th><th>Thao tác</th>
            </tr>
          </thead>
          <tbody>
            ${books.length ? books.map(b => `
              <tr>
                <td class="mono">#${b.id}</td>
                <td><strong>${b.title}</strong><br><small style="color:var(--muted)">${b.author}</small></td>
                <td>${getCategory(b.categoryId)?.name || '—'}</td>
                <td>${b.quantity}</td>
                <td>${statusBadge(b.status)}</td>
                <td>${formatDate(b.createdAt)}</td>
                <td>
                  <button class="btn btn-sm btn-secondary" onclick="viewBook(${b.id})">Xem</button>
                  ${b.status !== 'hidden' ? `<button class="btn btn-sm btn-danger" onclick="hideMyBook(${b.id})">Ẩn</button>` : ''}
                </td>
              </tr>
            `).join('') : `
              <tr>
                <td colspan="7">
                  <div class="empty-state"><div class="emoji">📭</div><p>Bạn chưa đăng sách nào</p></div>
                </td>
              </tr>
            `}
          </tbody>
        </table>
      </div>
    </div>
  `;
}

function exportMyBooks() {
  const books = DB.get().books.filter(book => book.ownerId === state.user.id);
  exportExcelFile('sach-toi-da-dang', 'Sach cua toi',
    ['ID', 'Tên sách', 'Tác giả', 'Danh mục', 'Số lượng', 'Tình trạng', 'Ngày đăng'],
    books.map(book => [
      book.id, book.title, book.author, getCategory(book.categoryId)?.name || '—',
      book.quantity, book.status, formatDate(book.createdAt)
    ]));
}

function hideMyBook(id) {
  if (!confirm('Ẩn bài đăng này?')) return;
  DB.update(data => {
    const b = data.books.find(x => x.id === id && x.ownerId === state.user.id);
    if (b) b.status = 'hidden';
  });
  toast('Đã ẩn bài đăng', 'success');
  renderPage('my-books');
}

// ==================== REQUESTS ====================
function renderRequests(el) {
  const data = DB.get();
  const sent = data.requests.filter(r => r.requesterId === state.user.id);
  const received = data.requests.filter(r => getBook(r.bookId)?.ownerId === state.user.id);

  el.innerHTML = `
    <div style="display:grid;gap:24px">
      <div class="card">
        <div class="card-header">
          <div class="card-title">Yêu cầu tôi đã gửi (${sent.length})</div>
          <button class="btn btn-secondary btn-sm" onclick="exportSentRequests()">📥 Xuất Excel</button>
        </div>
        <div class="table-wrap">
          <table class="data-table">
            <thead>
              <tr><th>ID</th><th>Sách</th><th>Người chia sẻ</th><th>Phương thức / thời gian dự kiến</th><th>Trạng thái</th><th>Ngày</th><th>Thao tác</th></tr>
            </thead>
            <tbody>
              ${sent.length ? sent.map(r => {
                const b = getBook(r.bookId);
                const owner = getUser(b?.ownerId);
                return `
                  <tr>
                    <td class="mono">#${r.id}</td>
                    <td><strong>${b?.title || '—'}</strong></td>
                    <td>${owner?.name || '—'}</td>
                    <td>${escapeHtml(r.preferredMethod || '—')}<br><small>${formatDateTime(r.preferredTime)}</small></td>
                    <td>${statusBadge(r.status, 'req')}</td>
                    <td>${formatDate(r.createdAt)}</td>
                    <td>
                      ${canCancelRequest(r.status)
                        ? `<button class="btn btn-sm btn-danger" onclick="cancelRequest(${r.id})">Hủy</button>`
                        : '—'}
                    </td>
                  </tr>
                `;
              }).join('') : `
                <tr><td colspan="7" style="text-align:center;color:var(--muted);padding:24px">Chưa gửi yêu cầu nào</td></tr>
              `}
            </tbody>
          </table>
        </div>
      </div>

      <div class="card">
        <div class="card-header">
          <div class="card-title">Yêu cầu đến sách của tôi (${received.length})</div>
          <button class="btn btn-secondary btn-sm" onclick="exportReceivedRequests()">📥 Xuất Excel</button>
        </div>
        <div class="table-wrap">
          <table class="data-table">
            <thead>
              <tr><th>ID</th><th>Sách</th><th>Người yêu cầu</th><th>Lời nhắn</th><th>Phương thức / thời gian dự kiến</th><th>Trạng thái</th><th>Thao tác</th></tr>
            </thead>
            <tbody>
              ${received.length ? received.map(r => {
                const b = getBook(r.bookId);
                const requester = getUser(r.requesterId);
                return `
                  <tr>
                    <td class="mono">#${r.id}</td>
                    <td><strong>${b?.title || '—'}</strong></td>
                    <td>${requester?.name || '—'}<br><small>${requester?.studentId || ''}</small></td>
                    <td style="max-width:180px">${escapeHtml(r.message || '—')}</td>
                    <td>${escapeHtml(r.preferredMethod || '—')}<br><small>${formatDateTime(r.preferredTime)}</small></td>
                    <td>${statusBadge(r.status, 'req')}</td>
                    <td>
                      ${r.status === 'pending' ? `
                        <button class="btn btn-sm btn-success" onclick="respondRequest(${r.id},'confirmed')">Xác nhận</button>
                        <button class="btn btn-sm btn-danger" onclick="respondRequest(${r.id},'rejected')">Từ chối</button>
                      ` : r.status === 'confirmed' ? `
                        <button class="btn btn-sm btn-primary" onclick="respondRequest(${r.id},'arranging')">Sắp xếp bàn giao</button>
                      ` : r.status === 'arranging' ? `
                        <button class="btn btn-sm btn-primary" onclick="completeHandover(${r.id})">Hoàn tất</button>
                        <button class="btn btn-sm btn-danger" onclick="reportHandooverIncident(${r.id})">Sự cố</button>
                      ` : '—'}
                    </td>
                  </tr>
                `;
              }).join('') : `
                <tr><td colspan="7" style="text-align:center;color:var(--muted);padding:24px">Chưa có yêu cầu nào</td></tr>
              `}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  `;
}

function exportSentRequests() {
  const requests = DB.get().requests.filter(request => request.requesterId === state.user.id);
  exportExcelFile('yeu-cau-da-gui', 'Yeu cau da gui',
    ['Mã yêu cầu', 'Tên sách', 'Người chia sẻ', 'Phương thức nhận', 'Ngày giờ nhận dự kiến', 'Trạng thái', 'Ngày gửi'],
    requests.map(request => {
      const book = getBook(request.bookId);
      return [
        request.id, book?.title || '—', getUser(book?.ownerId)?.name || '—',
        request.preferredMethod || '—', formatDateTime(request.preferredTime),
        requestStatusLabel(request.status), formatDateTime(request.createdAt)
      ];
    }));
}

function exportReceivedRequests() {
  const requests = DB.get().requests.filter(request => getBook(request.bookId)?.ownerId === state.user.id);
  exportExcelFile('yeu-cau-den', 'Yeu cau den',
    ['Mã yêu cầu', 'Tên sách', 'Người yêu cầu', 'Mã sinh viên', 'Lời nhắn', 'Phương thức nhận', 'Ngày giờ nhận dự kiến', 'Trạng thái', 'Ngày gửi'],
    requests.map(request => {
      const book = getBook(request.bookId);
      const requester = getUser(request.requesterId);
      return [
        request.id, book?.title || '—', requester?.name || '—', requester?.studentId || '—',
        request.message || '—', request.preferredMethod || '—', formatDateTime(request.preferredTime),
        requestStatusLabel(request.status), formatDateTime(request.createdAt)
      ];
    }));
}

function renderNotifications(el) {
  const notifications = (DB.get().notifications || [])
    .filter(notification => notification.userId === state.user.id)
    .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
  const hasUnread = notifications.some(notification => !notification.isRead);

  el.innerHTML = `
    <div class="card">
      <div class="card-header">
        <div class="card-title">Thông báo của bạn (${notifications.length})</div>
        <div>
          <button class="btn btn-sm btn-secondary" onclick="exportNotifications()">📥 Xuất Excel</button>
          ${hasUnread ? '<button class="btn btn-sm btn-secondary" onclick="markAllNotificationsRead()">Đánh dấu tất cả đã đọc</button>' : ''}
        </div>
      </div>
      ${notifications.length ? `
        <div class="table-wrap">
          <table class="data-table">
            <thead>
              <tr><th>Thông báo</th><th>Nội dung</th><th>Thời gian</th><th>Trạng thái</th><th></th></tr>
            </thead>
            <tbody>
              ${notifications.map(notification => `
                <tr>
                  <td><strong>${escapeHtml(notification.title)}</strong></td>
                  <td>${escapeHtml(notification.content)}</td>
                  <td>${formatDateTime(notification.createdAt)}</td>
                  <td>${notification.isRead ? 'Đã đọc' : 'Chưa đọc'}</td>
                  <td>${notification.isRead ? '—' : `<button class="btn btn-sm btn-secondary" onclick="markNotificationRead(${notification.id})">Đánh dấu đã đọc</button>`}</td>
                </tr>
              `).join('')}
            </tbody>
          </table>
        </div>
      ` : '<div class="empty-state"><div class="emoji">🔔</div><p>Bạn chưa có thông báo nào</p></div>'}
    </div>
  `;
}

function exportNotifications() {
  const notifications = (DB.get().notifications || [])
    .filter(notification => notification.userId === state.user.id)
    .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
  exportExcelFile('thong-bao', 'Thong bao',
    ['Tiêu đề', 'Nội dung', 'Thời gian', 'Trạng thái'],
    notifications.map(notification => [
      notification.title, notification.content, formatDateTime(notification.createdAt),
      notification.isRead ? 'Đã đọc' : 'Chưa đọc'
    ]));
}

function markNotificationRead(notificationId) {
  DB.update(data => {
    const notification = (data.notifications || []).find(item =>
      item.id === Number(notificationId) && item.userId === state.user.id
    );
    if (notification) notification.isRead = true;
  });
  render();
}

function markAllNotificationsRead() {
  DB.update(data => {
    (data.notifications || []).forEach(notification => {
      if (notification.userId === state.user.id) notification.isRead = true;
    });
  });
  render();
}

function cancelRequest(id) {
  const reason = prompt('Nhập lý do hủy yêu cầu:');
  if (reason === null) return;
  const cancelReason = reason.trim();
  if (!cancelReason) {
    toast('Vui lòng nhập lý do hủy yêu cầu.', 'error');
    return;
  }

  let error = '';
  DB.update(data => {
    const request = data.requests.find(item => item.id === Number(id));
    if (!request) {
      error = 'Không tìm thấy yêu cầu.';
      return;
    }
    if (request.requesterId !== state.user?.id) {
      error = 'Chỉ người gửi yêu cầu mới có thể hủy.';
      return;
    }
    if (!canCancelRequest(request.status)) {
      error = 'Không thể hủy yêu cầu ở trạng thái này.';
      return;
    }

    const book = data.books.find(item => item.id === request.bookId);
    const requester = data.users.find(user => user.id === request.requesterId);
    const owner = data.users.find(user => user.id === book?.ownerId);
    const timestamp = new Date().toISOString();
    appendRequestStatus(request, request.status, 'cancelled', state.user.id, cancelReason, timestamp);
    request.status = 'cancelled';
    request.cancelReason = cancelReason;
    request.cancelledAt = timestamp;
    request.updatedAt = timestamp;
    if (owner) {
      addRequestNotification(
        data,
        owner.id,
        'Yêu cầu nhận sách đã bị hủy',
        `${requester?.name || 'Người yêu cầu'} đã hủy yêu cầu nhận cuốn "${book?.title || 'sách'}".`,
        'request_cancelled',
        request.id,
        timestamp
      );
    }
    addRequestNotification(
      data,
      request.requesterId,
      'Đã hủy yêu cầu nhận sách',
      `Yêu cầu nhận cuốn "${book?.title || 'sách'}" đã được hủy.`,
      'request_cancelled',
      request.id,
      timestamp
    );
  });
  if (error) {
    toast(error, 'error');
    return;
  }
  toast('Đã hủy yêu cầu', 'success');
  render();
}

function respondRequest(id, status) {
  let error = '';
  DB.update(data => {
    const request = data.requests.find(item => item.id === Number(id));
    if (!request) {
      error = 'Không tìm thấy yêu cầu.';
      return;
    }

    const book = data.books.find(item => item.id === request.bookId);
    if (book?.ownerId !== state.user.id && !isAdmin()) {
      error = 'Chỉ người chia sẻ hoặc quản trị viên mới có thể xử lý yêu cầu.';
      return;
    }

    const timestamp = new Date().toISOString();
    appendRequestStatus(request, request.status, status, state.user.id, '', timestamp);
    request.status = status;
    request.updatedAt = timestamp;
  });

  if (error) {
    toast(error, 'error');
    return;
  }

  const msg = status === 'confirmed' ? 'Đã xác nhận yêu cầu'
            : status === 'rejected' ? 'Đã từ chối yêu cầu'
            : status === 'arranging' ? 'Đã chuyển sang sắp xếp bàn giao'
            : 'Đã cập nhật yêu cầu';
  logActivity(`request.${status}`, `Cập nhật yêu cầu nhận sách #${id}: ${status}`);
  toast(msg, 'success');
  renderPage(state.page);
}

function completeHandover(requestId) {
  const conditionNote = prompt('Ghi chú tình trạng sách lúc bàn giao:', 'Sách đầy đủ, không sai lệch');
  if (conditionNote === null) return;
  if (!conditionNote.trim()) {
    toast('Vui lòng nhập ghi chú tình trạng sách.', 'error');
    return;
  }

  const signature = prompt('Nhập ký hiệu xác nhận hai bên (tên người nhận/chủ sách):', state.user.name);
  if (signature === null) return;

  let error = '';
  DB.update(data => {
    const request = data.requests.find(item => item.id === Number(requestId));
    if (!request) {
      error = 'Không tìm thấy yêu cầu.';
      return;
    }
    const book = data.books.find(item => item.id === request.bookId);
    if (!book) {
      error = 'Không tìm thấy sách.';
      return;
    }

    const timestamp = new Date().toISOString();
    appendRequestStatus(request, request.status, 'completed', state.user.id, conditionNote.trim(), timestamp);
    request.status = 'completed';
    request.updatedAt = timestamp;

    const handoverId = data.nextIds.handover++;
    data.handovers.push({
      id: handoverId,
      requestId: request.id,
      scheduledAt: request.preferredTime || '',
      actualAt: timestamp,
      locationText: request.preferredMethod || book.handover || '',
      status: 'completed',
      note: conditionNote.trim(),
      createdAt: timestamp,
      updatedAt: timestamp
    });

    const receiptCode = `BN-${String(handoverId).padStart(6, '0')}`;
    data.receipts.push({
      id: data.nextIds.receipt++,
      handoverId,
      receiptCode,
      conditionNote: conditionNote.trim(),
      digitalSignature: signature.trim(),
      completedAt: timestamp
    });

    book.quantity = Math.max(0, Number(book.quantity) - 1);
    if (book.quantity === 0) book.status = 'transferred';

    addRequestNotification(data, request.requesterId, 'Bàn giao đã hoàn tất', `Cuốn "${book.title}" đã được bàn giao. Mã biên nhận: ${receiptCode}.`, 'handover_completed', request.id, timestamp);
    addRequestNotification(data, book.ownerId, 'Đã ghi nhận bàn giao', `Đã hoàn tất bàn giao cuốn "${book.title}". Mã biên nhận: ${receiptCode}.`, 'handover_completed', request.id, timestamp);
  });

  if (error) {
    toast(error, 'error');
    return;
  }
  logActivity('handover.completed', `Hoàn tất bàn giao yêu cầu #${requestId}`);
  toast('Đã hoàn tất bàn giao và tạo biên nhận.', 'success');
  renderPage(state.page);
}

function reportHandoverIncident(requestId) {
  const incidentType = prompt('Loại sự cố (không liên hệ được, sai thông tin, người nhận vắng mặt, khác):', 'Không liên hệ được');
  if (incidentType === null) return;
  const description = prompt('Mô tả chi tiết sự cố:', '');
  if (description === null) return;
  if (!description.trim()) {
    toast('Vui lòng mô tả sự cố.', 'error');
    return;
  }

  let error = '';
  DB.update(data => {
    const request = data.requests.find(item => item.id === Number(requestId));
    if (!request) {
      error = 'Không tìm thấy yêu cầu.';
      return;
    }
    const timestamp = new Date().toISOString();
    appendRequestStatus(request, request.status, 'incident', state.user.id, description.trim(), timestamp);
    request.status = 'incident';
    request.updatedAt = timestamp;

    data.incidents.push({
      id: data.nextIds.incident++,
      requestId: request.id,
      handoverId: null,
      incidentType: incidentType.trim() || 'Khác',
      description: description.trim(),
      evidenceUrl: '',
      status: 'open',
      resolution: '',
      reportedBy: state.user.id,
      resolvedBy: null,
      createdAt: timestamp,
      resolvedAt: null
    });

    const book = data.books.find(item => item.id === request.bookId);
    addRequestNotification(data, request.requesterId, 'Bàn giao gặp sự cố', `Yêu cầu nhận cuốn "${book?.title || 'sách'}" đang có sự cố cần xử lý.`, 'handover_incident', request.id, timestamp);
  });

  if (error) {
    toast(error, 'error');
    return;
  }
  logActivity('handover.incident', `Ghi nhận sự cố bàn giao yêu cầu #${requestId}`);
  toast('Đã ghi nhận sự cố và chuyển yêu cầu sang trạng thái Có sự cố.', 'success');
  renderPage(state.page);
}

// ==================== VOLUNTEER ====================
function renderVolunteer(el) {
  const data = DB.get();
  const activeReqs = data.requests.filter(r => ['confirmed', 'arranging'].includes(r.status));

  el.innerHTML = `
    <div class="alert alert-info">
      🤝 Bạn đang ở vai trò Tình nguyện viên / Admin. Hỗ trợ thống nhất lịch và xác nhận bàn giao.
    </div>
    <div class="card">
      <div class="card-header">
        <div class="card-title">Yêu cầu cần hỗ trợ bàn giao</div>
        <button class="btn btn-secondary btn-sm" onclick="exportVolunteerRequests()">📥 Xuất Excel</button>
      </div>
      <div class="table-wrap">
        <table class="data-table">
          <thead>
            <tr><th>ID</th><th>Sách</th><th>Người nhận</th><th>Người chia sẻ</th><th>Trạng thái</th><th>Thao tác</th></tr>
          </thead>
          <tbody>
            ${activeReqs.length ? activeReqs.map(r => {
              const b = getBook(r.bookId);
              const req = getUser(r.requesterId);
              const owner = getUser(b?.ownerId);
              return `
                <tr>
                  <td class="mono">#${r.id}</td>
                  <td>${b?.title || '—'}</td>
                  <td>${req?.name || '—'}</td>
                  <td>${owner?.name || '—'}</td>
                  <td>${statusBadge(r.status, 'req')}</td>
                  <td>
                    <button class="btn btn-sm btn-primary" onclick="completeHandover(${r.id})">
                      Hoàn tất & tạo biên nhận
                    </button>
                    <button class="btn btn-sm btn-danger" onclick="reportHandooverIncident(${r.id})">
                      Ghi sự cố
                    </button>
                  </td>
                </tr>
              `;
            }).join('') : `
              <tr><td colspan="6" style="text-align:center;color:var(--muted);padding:24px">Không có yêu cầu cần hỗ trợ</td></tr>
            `}
          </tbody>
        </table>
      </div>
    </div>
  `;
}

function exportVolunteerRequests() {
  const requests = DB.get().requests.filter(request => ['confirmed', 'arranging'].includes(request.status));
  exportExcelFile('yeu-cau-ho-tro-ban-giao', 'Ho tro ban giao',
    ['Mã yêu cầu', 'Tên sách', 'Người nhận', 'Người chia sẻ', 'Phương thức nhận', 'Ngày giờ nhận dự kiến', 'Trạng thái'],
    requests.map(request => {
      const book = getBook(request.bookId);
      return [
        request.id, book?.title || '—', getUser(request.requesterId)?.name || '—',
        getUser(book?.ownerId)?.name || '—', request.preferredMethod || '—',
        formatDateTime(request.preferredTime), requestStatusLabel(request.status)
      ];
    }));
}

// ==================== ADMIN BOOKS ====================
function renderAdminBooks(el) {
  if (!isAdmin()) {
    el.innerHTML = '<div class="alert alert-error">Bạn không có quyền truy cập</div>';
    return;
  }

  const data = DB.get();
  const books = data.books.slice().sort((a, b) => b.createdAt.localeCompare(a.createdAt));

  el.innerHTML = `
    <div class="card">
      <div class="card-header">
        <div class="card-title">Tất cả bài đăng sách (${books.length})</div>
        <button class="btn btn-secondary btn-sm" onclick="exportAdminBooks()">📥 Xuất Excel</button>
      </div>
      <div class="table-wrap">
        <table class="data-table">
          <thead>
            <tr><th>ID</th><th>Tên sách</th><th>Người đăng</th><th>Danh mục</th><th>Trạng thái</th><th>Ngày</th><th>Thao tác</th></tr>
          </thead>
          <tbody>
            ${books.map(b => {
              const owner = getUser(b.ownerId);
              return `
                <tr>
                  <td class="mono">#${b.id}</td>
                  <td><strong>${b.title}</strong><br><small>${b.author}</small></td>
                  <td>${owner?.name || '—'}</td>
                  <td>${getCategory(b.categoryId)?.name || '—'}</td>
                  <td>${statusBadge(b.status)}</td>
                  <td>${formatDate(b.createdAt)}</td>
                  <td>
                    ${b.status === 'pending' ? `
                      <button class="btn btn-sm btn-success" onclick="moderateBook(${b.id},'active')">Duyệt</button>
                      <button class="btn btn-sm btn-danger" onclick="moderateBook(${b.id},'rejected')">Từ chối</button>
                    ` : b.status === 'active' ? `
                      <button class="btn btn-sm btn-danger" onclick="moderateBook(${b.id},'hidden')">Ẩn</button>
                    ` : (b.status === 'hidden' || b.status === 'rejected') ? `
                      <button class="btn btn-sm btn-success" onclick="moderateBook(${b.id},'active')">Mở lại</button>
                    ` : '—'}
                  </td>
                </tr>
              `;
            }).join('')}
          </tbody>
        </table>
      </div>
    </div>
  `;
}

function exportAdminBooks() {
  const books = DB.get().books.slice().sort((a, b) => b.createdAt.localeCompare(a.createdAt));
  exportExcelFile('tat-ca-bai-dang-sach', 'Bai dang sach',
    ['ID', 'Tên sách', 'Tác giả', 'Người đăng', 'Danh mục', 'Số lượng', 'Trạng thái', 'Ngày đăng'],
    books.map(book => [
      book.id, book.title, book.author, getUser(book.ownerId)?.name || '—',
      getCategory(book.categoryId)?.name || '—', book.quantity, bookStatusLabel(book.status),
      formatDate(book.createdAt)
    ]));
}

function moderateBook(id, status) {
  DB.update(data => {
    const b = data.books.find(x => x.id === id);
    if (b) b.status = status;
  });
  const msg = status === 'active' ? 'Đã duyệt bài đăng'
            : status === 'rejected' ? 'Đã từ chối'
            : 'Đã ẩn bài';
  toast(msg, 'success');
  renderPage('admin-books');
}

// ==================== ADMIN USERS ====================
function renderAdminUsers(el) {
  if (!isAdmin()) {
    el.innerHTML = '<div class="alert alert-error">Bạn không có quyền</div>';
    return;
  }

  const data = DB.get();

  el.innerHTML = `
    <div class="card">
      <div class="card-header">
        <div class="card-title">Danh sách tài khoản (${data.users.length})</div>
        <button class="btn btn-secondary btn-sm" onclick="exportAdminUsers()">📥 Xuất Excel</button>
      </div>
      <div class="table-wrap">
        <table class="data-table">
          <thead>
            <tr><th>ID</th><th>Họ tên</th><th>Email / Mã SV</th><th>Vai trò</th><th>Trạng thái</th><th>Thao tác</th></tr>
          </thead>
          <tbody>
            ${data.users.map(u => `
              <tr>
                <td class="mono">#${u.id}</td>
                <td><strong>${u.name}</strong></td>
                <td>${u.email}<br><small class="mono">${u.studentId}</small></td>
                <td><span class="badge badge-primary">${roleLabel(u.role)}</span></td>
                <td>
                  ${u.status === 'active'
                    ? '<span class="badge badge-success">Hoạt động</span>'
                    : '<span class="badge badge-danger">Đã khóa</span>'}
                </td>
                <td>
                  ${u.id !== state.user.id ? `
                    ${u.status === 'active'
                      ? `<button class="btn btn-sm btn-danger" onclick="toggleUser(${u.id},'locked')">Khóa</button>`
                      : `<button class="btn btn-sm btn-success" onclick="toggleUser(${u.id},'active')">Mở khóa</button>`}
                    <select class="form-control" style="width:auto;display:inline-block;padding:4px 8px;font-size:0.8rem"
                            onchange="changeRole(${u.id}, this.value)">
                      <option value="student" ${u.role === 'student' ? 'selected' : ''}>Sinh viên</option>
                      <option value="volunteer" ${u.role === 'volunteer' ? 'selected' : ''}>TNV</option>
                      <option value="admin" ${u.role === 'admin' ? 'selected' : ''}>Admin</option>
                    </select>
                  ` : '<span class="badge badge-muted">Bạn</span>'}
                </td>
              </tr>
            `).join('')}
          </tbody>
        </table>
      </div>
    </div>
  `;
}

function exportAdminUsers() {
  const users = DB.get().users;
  exportExcelFile('danh-sach-tai-khoan', 'Tai khoan',
    ['ID', 'Họ tên', 'Email', 'Mã sinh viên', 'Vai trò', 'Trạng thái', 'Ngày tạo'],
    users.map(user => [
      user.id, user.name, user.email, user.studentId, roleLabel(user.role),
      user.status === 'active' ? 'Hoạt động' : 'Đã khóa', formatDate(user.createdAt)
    ]));
}

function toggleUser(id, status) {
  DB.update(data => {
    const u = data.users.find(x => x.id === id);
    if (u) u.status = status;
  });
  toast(status === 'locked' ? 'Đã khóa tài khoản' : 'Đã mở khóa', 'success');
  renderPage('admin-users');
}

function changeRole(id, role) {
  DB.update(data => {
    const u = data.users.find(x => x.id === id);
    if (u) u.role = role;
  });
  toast('Đã cập nhật vai trò', 'success');
  renderPage('admin-users');
}

// ==================== ADMIN CATEGORIES ====================
function renderAdminCategories(el) {
  if (!isAdmin()) {
    el.innerHTML = '<div class="alert alert-error">Bạn không có quyền</div>';
    return;
  }

  const data = DB.get();

  el.innerHTML = `
    <div class="card" style="margin-bottom:20px;max-width:480px">
      <div class="card-header"><div class="card-title">Thêm danh mục mới</div></div>
      <div class="card-body">
        <form id="addCatForm" style="display:flex;gap:10px;flex-wrap:wrap">
          <input class="form-control" name="name" required placeholder="Tên danh mục" style="flex:1;min-width:160px" />
          <input class="form-control" name="description" placeholder="Mô tả" style="flex:1;min-width:160px" />
          <button type="submit" class="btn btn-primary">Thêm</button>
        </form>
      </div>
    </div>

    <div class="card">
      <div class="card-header">
        <div class="card-title">Danh sách danh mục (${data.categories.length})</div>
        <button class="btn btn-secondary btn-sm" onclick="exportAdminCategories()">📥 Xuất Excel</button>
      </div>
      <div class="table-wrap">
        <table class="data-table">
          <thead>
            <tr><th>ID</th><th>Tên</th><th>Mô tả</th><th>Số sách</th><th>Thao tác</th></tr>
          </thead>
          <tbody>
            ${data.categories.map(c => {
              const count = data.books.filter(b => b.categoryId === c.id).length;
              return `
                <tr>
                  <td class="mono">#${c.id}</td>
                  <td><strong>${c.name}</strong></td>
                  <td>${c.description || '—'}</td>
                  <td>${count}</td>
                  <td>
                    ${count === 0
                      ? `<button class="btn btn-sm btn-danger" onclick="deleteCategory(${c.id})">Xóa</button>`
                      : '<span class="badge badge-muted">Đang dùng</span>'}
                  </td>
                </tr>
              `;
            }).join('')}
          </tbody>
        </table>
      </div>
    </div>
  `;

  $('#addCatForm').onsubmit = (e) => {
    e.preventDefault();
    const fd = new FormData(e.target);

    DB.update(data => {
      if (data.categories.some(c => c.name.toLowerCase() === fd.get('name').toLowerCase())) {
        toast('Tên danh mục đã tồn tại', 'error');
        return;
      }
      data.categories.push({
        id: data.nextIds.category++,
        name: fd.get('name'),
        description: fd.get('description')
      });
      toast('Đã thêm danh mục', 'success');
    });

    renderPage('admin-categories');
  };
}

function exportAdminCategories() {
  const data = DB.get();
  exportExcelFile('danh-muc-sach', 'Danh muc',
    ['ID', 'Tên danh mục', 'Mô tả', 'Số sách'],
    data.categories.map(category => [
      category.id, category.name, category.description || '—',
      data.books.filter(book => book.categoryId === category.id).length
    ]));
}

function deleteCategory(id) {
  if (!confirm('Xóa danh mục này?')) return;
  DB.update(data => {
    data.categories = data.categories.filter(c => c.id !== id);
  });
  toast('Đã xóa danh mục', 'success');
  renderPage('admin-categories');
}

// ==================== ADMIN STATS ====================
function renderAdminStats(el) {
  if (!isAdmin()) {
    el.innerHTML = '<div class="alert alert-error">Bạn không có quyền</div>';
    return;
  }

  const data = DB.get();
  const byCat = data.categories.map(c => ({
    name: c.name,
    count: data.books.filter(b => b.categoryId === c.id).length
  }));

  el.innerHTML = `
    <div class="stats-grid">
      <div class="stat-card">
        <div class="stat-icon" style="background:#ccfbf1">📚</div>
        <div><div class="stat-value">${data.books.length}</div><div class="stat-label">Tổng bài đăng</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background:#d1fae5">✅</div>
        <div><div class="stat-value">${data.books.filter(b => b.status === 'active').length}</div><div class="stat-label">Đang chia sẻ</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background:#dbeafe">📩</div>
        <div><div class="stat-value">${data.requests.length}</div><div class="stat-label">Tổng yêu cầu</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background:#e0e7ff">👥</div>
        <div><div class="stat-value">${data.users.length}</div><div class="stat-label">Tài khoản</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background:#fef3c7">🤝</div>
        <div><div class="stat-value">${data.users.filter(u => u.role === 'volunteer').length}</div><div class="stat-label">Tình nguyện viên</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background:#fce7f3">🔄</div>
        <div><div class="stat-value">${data.requests.filter(r => r.status === 'completed').length}</div><div class="stat-label">Đã bàn giao</div></div>
      </div>
    </div>

    <div class="card">
      <div class="card-header">
        <div class="card-title">Thống kê theo danh mục</div>
        <button class="btn btn-secondary btn-sm" onclick="exportAdminStats()">📥 Xuất Excel</button>
      </div>
      <div class="table-wrap">
        <table class="data-table">
          <thead><tr><th>Danh mục</th><th>Số lượng sách</th><th>Tỷ lệ</th></tr></thead>
          <tbody>
            ${byCat.map(c => {
              const pct = data.books.length ? Math.round(c.count / data.books.length * 100) : 0;
              return `
                <tr>
                  <td>${c.name}</td>
                  <td>${c.count}</td>
                  <td>
                    <div style="display:flex;align-items:center;gap:8px">
                      <div style="flex:1;height:8px;background:#f1f5f9;border-radius:4px;overflow:hidden">
                        <div style="width:${pct}%;height:100%;background:var(--primary)"></div>
                      </div>
                      <span style="font-size:0.8rem;color:var(--muted)">${pct}%</span>
                    </div>
                  </td>
                </tr>
              `;
            }).join('')}
          </tbody>
        </table>
      </div>
    </div>
  `;
}

function exportAdminStats() {
  const data = DB.get();
  const byCategory = data.categories.map(category => {
    const count = data.books.filter(book => book.categoryId === category.id).length;
    return [category.name, count, data.books.length ? `${Math.round(count / data.books.length * 100)}%` : '0%'];
  });
  exportExcelFile('thong-ke-theo-danh-muc', 'Thong ke danh muc',
    ['Danh mục', 'Số lượng sách', 'Tỷ lệ'], byCategory);
}

// ==================== CHIA SẺ LẠI ====================
function logActivity(action, detail) {
  DB.update(data => {
    data.activityLogs.unshift({
      id: data.nextIds.activityLog++,
      userId: state.user?.id || null,
      action,
      detail,
      createdAt: new Date().toISOString()
    });
  });
}

function renderReshare(el) {
  const data = DB.get();
  const completedRequests = data.requests.filter(request =>
    request.requesterId === state.user.id && request.status === 'completed'
  );
  const receivedBooks = completedRequests.map(request => getBook(request.bookId)).filter(Boolean);
  const myReshares = data.reshares.filter(item => item.userId === state.user.id);

  el.innerHTML = `
    <div style="display:grid;gap:20px">
      <div class="card">
        <div class="card-header"><div class="card-title">Sách đã nhận có thể chia sẻ lại</div></div>
        <div class="card-body">
          ${receivedBooks.length ? receivedBooks.map(book => `
            <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;padding:10px 0;border-bottom:1px solid var(--border)">
              <div><strong>${escapeHtml(book.title)}</strong><br><small style="color:var(--muted)">${escapeHtml(book.author)}</small></div>
              <button class="btn btn-primary btn-sm" onclick="createReshare(${book.id})">Chia sẻ lại</button>
            </div>
          `).join('') : '<div class="empty-state"><div class="emoji">🔄</div><p>Bạn chưa có sách đã bàn giao để chia sẻ lại</p></div>'}
        </div>
      </div>
      <div class="card">
        <div class="card-header"><div class="card-title">Lịch sử luân chuyển (${myReshares.length})</div></div>
        <div class="table-wrap"><table class="data-table"><thead><tr><th>Sách</th><th>Nội dung</th><th>Thời gian</th></tr></thead>
        <tbody>${myReshares.length ? myReshares.map(item => { const book = getBook(item.bookId); return `<tr><td><strong>${escapeHtml(book?.title || 'Sách đã chia sẻ')}</strong></td><td>${escapeHtml(item.note)}</td><td>${formatDateTime(item.createdAt)}</td></tr>`; }).join('') : '<tr><td colspan="3" style="text-align:center;color:var(--muted);padding:24px">Chưa có lịch sử</td></tr>'}</tbody></table></div>
      </div>
    </div>`;
}

function createReshare(bookId) {
  const note = prompt('Ghi chú tình trạng sách trước khi chia sẻ lại:', 'Sách đã được đọc và tiếp tục chia sẻ');
  if (note === null) return;
  DB.update(data => {
    const source = data.books.find(book => book.id === Number(bookId));
    if (!source) return;
    const duplicate = data.books.find(book => book.sourceBookId === Number(bookId) && book.ownerId === state.user.id && book.status === 'pending');
    if (duplicate) {
      toast('Sách này đã có bài chia sẻ lại đang chờ duyệt.', 'warning');
      return;
    }
    data.reshares.push({
      id: data.nextIds.reshare++, userId: state.user.id, bookId: source.id,
      note: note.trim() || 'Tiếp tục chia sẻ sách', fromUserId: source.ownerId,
      createdAt: new Date().toISOString()
    });
    data.books.push({
      id: data.nextIds.book++, title: source.title, author: source.author,
      categoryId: source.categoryId, description: source.description,
      condition: source.condition, quantity: 1, image: source.image || '',
      ownerId: state.user.id, status: 'pending', handover: source.handover,
      sourceBookId: source.id, createdAt: new Date().toISOString().slice(0, 10)
    });
  });
  logActivity('reshare.create', `Chia sẻ lại sách #${bookId}`);
  toast('Đã gửi bài chia sẻ lại, chờ quản trị viên duyệt.', 'success');
  renderPage('reshare');
}

// ==================== QUẢN TRỊ PHÂN QUYỀN / ĐƠN TNV / BÁO CÁO / NHẬT KÝ ====================
function renderAdminPermissions(el) {
  const data = DB.get();
  const roles = ['student', 'volunteer', 'admin'];
  const permissions = ['books.view', 'books.post', 'requests.manage', 'handover.confirm', 'admin.manage', 'profile.manage'];
  el.innerHTML = `<div class="card"><div class="card-header"><div class="card-title">Ma trận vai trò & phân quyền</div></div><div class="table-wrap"><table class="data-table"><thead><tr><th>Quyền</th>${roles.map(role => `<th>${roleLabel(role)}</th>`).join('')}</tr></thead><tbody>${permissions.map(permission => `<tr><td class="mono">${permission}</td>${roles.map(role => { const checked = data.permissions?.[role]?.includes('*') || data.permissions?.[role]?.includes(permission); return `<td><input type="checkbox" ${checked ? 'checked' : ''} onchange="togglePermission('${role}','${permission}',this.checked)" ${role === 'admin' ? 'disabled' : ''}></td>`; }).join('')}</tr>`).join('')}</tbody></table></div></div>`;
}

function togglePermission(role, permission, checked) {
  DB.update(data => {
    data.permissions = data.permissions || {};
    data.permissions[role] = data.permissions[role] || [];
    data.permissions[role] = checked ? [...new Set([...data.permissions[role], permission])] : data.permissions[role].filter(item => item !== permission);
  });
  logActivity('permission.update', `Cập nhật ${permission} cho vai trò ${role}`);
  toast('Đã cập nhật phân quyền', 'success');
}

function renderAdminVolunteerApplications(el) {
  const data = DB.get();
  el.innerHTML = `<div class="card"><div class="card-header"><div class="card-title">Đơn đăng ký tình nguyện viên (${data.volunteerApplications.length})</div></div><div class="table-wrap"><table class="data-table"><thead><tr><th>Người đăng ký</th><th>Lý do</th><th>Trạng thái</th><th>Ngày</th><th>Thao tác</th></tr></thead><tbody>${data.volunteerApplications.length ? data.volunteerApplications.map(app => { const user = getUser(app.userId); return `<tr><td>${escapeHtml(user?.name || '—')}<br><small>${escapeHtml(user?.studentId || '')}</small></td><td>${escapeHtml(app.reason)}</td><td>${statusBadge(app.status === 'approved' ? 'active' : app.status === 'rejected' ? 'rejected' : 'pending')}</td><td>${formatDate(app.createdAt)}</td><td>${app.status === 'pending' ? `<button class="btn btn-sm btn-success" onclick="moderateVolunteerApplication(${app.id},'approved')">Duyệt</button> <button class="btn btn-sm btn-danger" onclick="moderateVolunteerApplication(${app.id},'rejected')">Từ chối</button>` : '—'}</td></tr>`; }).join('') : '<tr><td colspan="5" style="text-align:center;color:var(--muted);padding:24px">Chưa có đơn đăng ký</td></tr>'}</tbody></table></div></div>`;
}

function moderateVolunteerApplication(id, status) {
  DB.update(data => {
    const application = data.volunteerApplications.find(item => item.id === Number(id));
    if (!application) return;
    application.status = status;
    application.reviewedAt = new Date().toISOString();
    if (status === 'approved') {
      const user = data.users.find(item => item.id === application.userId);
      if (user) user.role = 'volunteer';
    }
  });
  logActivity('volunteer.application.review', `Duyệt đơn tình nguyện viên #${id}: ${status}`);
  toast(status === 'approved' ? 'Đã duyệt tình nguyện viên' : 'Đã từ chối đơn', 'success');
  renderPage('admin-volunteer-apps');
}

function submitVolunteerApplication() {
  const reason = prompt('Hãy cho biết lý do bạn muốn trở thành tình nguyện viên:', '');
  if (reason === null) return;
  if (!reason.trim()) return toast('Vui lòng nhập lý do.', 'error');
  let alreadyPending = false;
  DB.update(data => {
    if (data.volunteerApplications.some(app => app.userId === state.user.id && app.status === 'pending')) {
      alreadyPending = true;
      return;
    }
    data.volunteerApplications.push({ id: data.nextIds.volunteerApplication++, userId: state.user.id, reason: reason.trim(), status: 'pending', createdAt: new Date().toISOString() });
  });
  if (alreadyPending) {
    toast('Bạn đã có đơn đang chờ duyệt.', 'warning');
    return;
  }
  logActivity('volunteer.application.create', 'Gửi đơn đăng ký tình nguyện viên');
  toast('Đã gửi đơn đăng ký tình nguyện viên.', 'success');
  render();
}

function renderAdminReports(el) {
  const data = DB.get();
  const reportItems = data.reports.map(item => ({ ...item, source: 'report', title: 'Báo cáo vi phạm', personId: item.reporterId }))
    .concat(data.incidents.map(item => ({ ...item, source: 'incident', title: 'Sự cố bàn giao', personId: item.reportedBy, reason: item.description })));
  const filtered = state.reportFilter === 'all' ? reportItems : reportItems.filter(item =>
    state.reportFilter === 'open' ? item.status === 'open' : item.status === 'resolved' || item.status === 'closed'
  );

  el.innerHTML = `
    <div class="card">
      <div class="card-header">
        <div class="card-title">Báo cáo và sự cố (${filtered.length})</div>
        <select class="form-control" style="max-width:180px" onchange="state.reportFilter=this.value;renderPage('admin-reports')">
          <option value="all" ${state.reportFilter === 'all' ? 'selected' : ''}>Tất cả</option>
          <option value="open" ${state.reportFilter === 'open' ? 'selected' : ''}>Chưa xử lý</option>
          <option value="resolved" ${state.reportFilter === 'resolved' ? 'selected' : ''}>Đã xử lý</option>
        </select>
      </div>
      <div class="table-wrap">
        <table class="data-table"><thead><tr><th>Mã</th><th>Loại</th><th>Người báo cáo</th><th>Nội dung</th><th>Trạng thái</th><th>Thao tác</th></tr></thead>
        <tbody>${filtered.length ? filtered.map(item => {
          const person = getUser(item.personId);
          const status = item.status === 'resolved' || item.status === 'closed' ? 'Đã xử lý' : 'Chưa xử lý';
          const action = item.source === 'report'
            ? (item.status === 'open' ? `<button class="btn btn-sm btn-success" onclick="resolveReport(${item.id})">Đã xử lý</button>` : '—')
            : (item.status === 'open' ? `<button class="btn btn-sm btn-success" onclick="resolveIncident(${item.id})">Giải quyết</button>` : '—');
          return `<tr><td class="mono">#${item.id}</td><td>${escapeHtml(item.title)}</td><td>${escapeHtml(person?.name || '—')}</td><td>${escapeHtml(item.reason || item.description || '—')}</td><td>${status}</td><td>${action}</td></tr>`;
        }).join('') : '<tr><td colspan="6" style="text-align:center;color:var(--muted);padding:24px">Không có báo cáo phù hợp</td></tr>'}</tbody></table>
      </div>
    </div>`;
}

function reportBook(bookId) {
  const reason = prompt('Nội dung báo cáo vi phạm:', '');
  if (reason === null) return;
  if (!reason.trim()) return toast('Vui lòng nhập nội dung báo cáo.', 'error');
  DB.update(data => {
    data.reports.push({ id: data.nextIds.report++, reporterId: state.user.id, targetType: 'book', targetId: Number(bookId), reason: reason.trim(), status: 'open', createdAt: new Date().toISOString() });
  });
  logActivity('report.create', `Báo cáo sách #${bookId}`);
  toast('Đã gửi báo cáo vi phạm.', 'success');
}

function resolveReport(id) {
  DB.update(data => { const report = data.reports.find(item => item.id === Number(id)); if (report) report.status = 'resolved'; });
  logActivity('report.resolve', `Xử lý báo cáo #${id}`);
  toast('Đã xử lý báo cáo.', 'success');
  renderPage('admin-reports');
}

function resolveIncident(id) {
  const resolution = prompt('Kết quả xử lý sự cố:', 'Đã liên hệ và xử lý với các bên');
  if (resolution === null) return;
  DB.update(data => {
    const incident = data.incidents.find(item => item.id === Number(id));
    if (!incident) return;
    incident.status = 'closed';
    incident.resolution = resolution.trim() || 'Đã xử lý';
    incident.resolvedBy = state.user.id;
    incident.resolvedAt = new Date().toISOString();
  });
  logActivity('incident.resolve', `Giải quyết sự cố bàn giao #${id}`);
  toast('Đã giải quyết sự cố.', 'success');
  renderPage('admin-reports');
}

function renderAdminLogs(el) {
  const data = DB.get();
  const filtered = state.logFilter
    ? data.activityLogs.filter(log => log.action.toLowerCase().includes(state.logFilter.toLowerCase()) || log.detail.toLowerCase().includes(state.logFilter.toLowerCase()))
    : data.activityLogs;
  el.innerHTML = `
    <div class="card">
      <div class="card-header"><div class="card-title">Nhật ký hoạt động (${filtered.length})</div>
        <input id="logFilter" class="form-control" style="max-width:220px" placeholder="Lọc hành động hoặc nội dung" value="${escapeHtml(state.logFilter)}" oninput="state.logFilter=this.value;renderPage('admin-logs')">
      </div>
      <div class="table-wrap"><table class="data-table"><thead><tr><th>Mã</th><th>Người thực hiện</th><th>Hành động</th><th>Chi tiết</th><th>Thời gian</th></tr></thead><tbody>${filtered.length ? filtered.map(log => { const user = getUser(log.userId); return `<tr><td class="mono">#${log.id}</td><td>${escapeHtml(user?.name || 'Hệ thống')}</td><td class="mono">${escapeHtml(log.action)}</td><td>${escapeHtml(log.detail)}</td><td>${formatDateTime(log.createdAt)}</td></tr>`; }).join('') : '<tr><td colspan="5" style="text-align:center;color:var(--muted);padding:24px">Không có nhật ký phù hợp</td></tr>'}</tbody></table></div>
    </div>`;
}

// ==================== PROFILE ====================
function renderProfile(el) {
  const u = state.user;

  el.innerHTML = `
    <div class="card" style="max-width:520px">
      <div class="card-header"><div class="card-title">👤 Hồ sơ cá nhân</div></div>
      <div class="card-body">
        <form id="profileForm">
          <div class="form-group">
            <label class="form-label">Họ và tên</label>
            <input class="form-control" name="name" value="${u.name}" required />
          </div>
          <div class="form-group">
            <label class="form-label">Email</label>
            <input class="form-control" value="${u.email}" disabled />
            <div class="form-hint">Email không thể thay đổi</div>
          </div>
          <div class="form-group">
            <label class="form-label">Mã sinh viên</label>
            <input class="form-control" value="${u.studentId}" disabled />
          </div>
          <div class="form-group">
            <label class="form-label">Số điện thoại</label>
            <input class="form-control" name="phone" value="${u.phone || ''}" />
          </div>
          <div class="form-group">
            <label class="form-label">Vai trò</label>
            <input class="form-control" value="${roleLabel(u.role)}" disabled />
          </div>
          <button type="submit" class="btn btn-primary">Cập nhật hồ sơ</button>
        </form>

        <hr style="margin:24px 0;border:none;border-top:1px solid var(--border)" />

        <h4 style="margin-bottom:12px">Đổi mật khẩu</h4>
        <form id="passForm">
          <div class="form-group">
            <label class="form-label">Mật khẩu hiện tại</label>
            <input class="form-control" type="password" name="current" required />
          </div>
          <div class="form-group">
            <label class="form-label">Mật khẩu mới</label>
            <input class="form-control" type="password" name="newpass" required minlength="6" />
          </div>
          <button type="submit" class="btn btn-secondary">Đổi mật khẩu</button>
        </form>

        ${u.role === 'student' ? `
          <hr style="margin:24px 0;border:none;border-top:1px solid var(--border)" />
          <h4 style="margin-bottom:8px">Tham gia tình nguyện viên</h4>
          <p style="color:var(--muted);font-size:0.88rem;margin-bottom:12px">Gửi đơn để được quản trị viên xét duyệt hỗ trợ bàn giao sách.</p>
          <button type="button" class="btn btn-primary" onclick="submitVolunteerApplication()">Gửi đơn đăng ký</button>
        ` : ''}
      </div>
    </div>
  `;

  $('#profileForm').onsubmit = (e) => {
    e.preventDefault();
    const fd = new FormData(e.target);

    DB.update(data => {
      const user = data.users.find(x => x.id === state.user.id);
      if (user) {
        user.name = fd.get('name');
        user.phone = fd.get('phone');
      }
    });

    state.user.name = fd.get('name');
    state.user.phone = fd.get('phone');
    localStorage.setItem('tree_session', JSON.stringify(state.user));
    toast('Đã cập nhật hồ sơ', 'success');
    render();
  };

  $('#passForm').onsubmit = (e) => {
    e.preventDefault();
    const fd = new FormData(e.target);
    const data = DB.get();
    const user = data.users.find(x => x.id === state.user.id);

    if (!user || user.password !== fd.get('current')) {
      toast('Mật khẩu hiện tại không đúng', 'error');
      return;
    }

    user.password = fd.get('newpass');
    DB.save(data);
    toast('Đã đổi mật khẩu thành công', 'success');
    e.target.reset();
  };
}

// ==================== QUÊN MẬT KHẨU ====================
function renderForgotPassword(el) {
  el.innerHTML = `
    <div class="fly-page" style="justify-content:center;align-items:center;padding:30px">
      <div class="auth-card" style="max-width:460px;width:100%">
        <h2 style="margin-bottom:8px">Đặt lại mật khẩu</h2>
        <p style="color:var(--muted);margin-bottom:18px;font-size:0.9rem">Bước 1: xác minh tài khoản. Bước 2: nhập mã đặt lại demo và mật khẩu mới.</p>
        <form id="forgotPasswordForm">
          <div class="form-group"><label class="form-label">Email</label><input class="form-control" type="email" name="email" required></div>
          <div class="form-group"><label class="form-label">Mã sinh viên</label><input class="form-control" name="studentId" required></div>
          <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center">Tạo mã đặt lại</button>
        </form>
        <form id="resetPasswordForm" style="display:none;margin-top:16px">
          <div class="form-group"><label class="form-label">Mã đặt lại</label><input class="form-control" name="code" inputmode="numeric" required></div>
          <div class="form-group"><label class="form-label">Mật khẩu mới</label><input class="form-control" type="password" name="password" minlength="6" required></div>
          <button type="submit" class="btn btn-secondary" style="width:100%;justify-content:center">Xác nhận đặt lại</button>
        </form>
      </div>
    </div>`;

  state.resetRequest = null;
  $('#forgotPasswordForm').onsubmit = (e) => {
    e.preventDefault();
    const fd = new FormData(e.target);
    const email = String(fd.get('email')).trim();
    const studentId = String(fd.get('studentId')).trim();
    const user = DB.get().users.find(item => item.email === email && item.studentId === studentId);
    if (!user) return toast('Email hoặc mã sinh viên không đúng.', 'error');

    const code = String(Math.floor(100000 + Math.random() * 900000));
    state.resetRequest = { userId: user.id, code, expiresAt: Date.now() + 10 * 60 * 1000 };
    $('#resetPasswordForm').style.display = 'block';
    toast(`Mã đặt lại demo: ${code} (hiệu lực 10 phút).`, 'warning');
  };

  $('#resetPasswordForm').onsubmit = (e) => {
    e.preventDefault();
    const fd = new FormData(e.target);
    if (!state.resetRequest || Date.now() > state.resetRequest.expiresAt) {
      toast('Mã đặt lại đã hết hạn. Vui lòng tạo lại.', 'error');
      return;
    }
    if (String(fd.get('code')) !== state.resetRequest.code) {
      toast('Mã đặt lại không đúng.', 'error');
      return;
    }

    let updated = false;
    DB.update(data => {
      const user = data.users.find(item => item.id === state.resetRequest.userId);
      if (!user) return;
      user.password = String(fd.get('password'));
      updated = true;
    });
    if (!updated) return toast('Không tìm thấy tài khoản.', 'error');

    logActivity('password.reset', `Đặt lại mật khẩu bằng mã xác minh`);
    state.resetRequest = null;
    toast('Đã đặt lại mật khẩu. Hãy đăng nhập.', 'success');
    Router.navigate('login');
  };
}

// ==================== MODAL ====================
function openModal(html) {
  $('#modal').innerHTML = html;
  $('#modalOverlay').classList.add('show');
}

function closeModal() {
  $('#modalOverlay').classList.remove('show');
}

// ==================== INIT ====================
document.addEventListener('DOMContentLoaded', () => {
  if (typeof Router !== 'undefined') {
    Router.init();
  } else {
    render();
  }
});
