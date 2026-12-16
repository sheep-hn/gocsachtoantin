/* =====================================================
   T.R.E.E – Database Layer (localStorage)
   File: db.js
   Mô phỏng cơ sở dữ liệu bằng localStorage
   ===================================================== */

const DB = {
  key: 'tree_goc_sach_v1',

  /** Dữ liệu mặc định khi lần đầu mở app */
  default() {
    return {
      users: [
        {
          id: 1,
          name: 'Admin Hệ thống',
          email: 'admin@toantin.edu.vn',
          studentId: 'ADMIN001',
          phone: '0900000000',
          password: 'admin123',
          role: 'admin',
          status: 'active',
          createdAt: '2025-01-01'
        },
        {
          id: 2,
          name: 'Tô Nhật Minh',
          email: 'minh@toantin.edu.vn',
          studentId: 'SV001',
          phone: '0911111111',
          password: '123456',
          role: 'student',
          status: 'active',
          createdAt: '2025-02-01'
        },
        {
          id: 3,
          name: 'Nguyễn Văn Ngọc Hảo',
          email: 'hao@toantin.edu.vn',
          studentId: 'SV002',
          phone: '0922222222',
          password: '123456',
          role: 'student',
          status: 'active',
          createdAt: '2025-02-01'
        },
        {
          id: 4,
          name: 'Nguyễn Trung Hiếu',
          email: 'hieu@toantin.edu.vn',
          studentId: 'SV003',
          phone: '0933333333',
          password: '123456',
          role: 'volunteer',
          status: 'active',
          createdAt: '2025-02-15'
        }
      ],

      categories: [
        { id: 1, name: 'Toán học', description: 'Giải tích, Đại số, Xác suất...' },
        { id: 2, name: 'Tin học', description: 'Lập trình, Cấu trúc dữ liệu, Cơ sở dữ liệu...' },
        { id: 3, name: 'Vật lý', description: 'Cơ học, Điện từ, Quang học...' },
        { id: 4, name: 'Ngoại ngữ', description: 'Tiếng Anh chuyên ngành...' },
        { id: 5, name: 'Khác', description: 'Sách tham khảo khác' }
      ],

      books: [
        {
          id: 1,
          title: 'Giải tích 1',
          author: 'Nguyễn Đình Trí',
          categoryId: 1,
          description: 'Sách giáo trình giải tích 1, còn rất mới, có ghi chú nhẹ.',
          condition: 'Tốt',
          quantity: 1,
          image: '',
          ownerId: 2,
          status: 'active',
          handover: 'Trực tiếp tại trường',
          createdAt: '2025-09-10'
        },
        {
          id: 2,
          title: 'Cấu trúc dữ liệu & Giải thuật',
          author: 'Đỗ Xuân Lôi',
          categoryId: 2,
          description: 'Sách CSDL & GT, dùng 1 học kỳ, còn đẹp.',
          condition: 'Khá',
          quantity: 1,
          image: '',
          ownerId: 3,
          status: 'active',
          handover: 'Giao tận nơi trong khu A',
          createdAt: '2025-09-15'
        },
        {
          id: 3,
          title: 'Lập trình Python cơ bản',
          author: 'John Zelle',
          categoryId: 2,
          description: 'Sách tiếng Anh, bản dịch, rất hữu ích cho người mới.',
          condition: 'Mới',
          quantity: 2,
          image: '',
          ownerId: 2,
          status: 'active',
          handover: 'Trực tiếp',
          createdAt: '2025-09-20'
        },
        {
          id: 4,
          title: 'Xác suất thống kê',
          author: 'Đào Hữu Hồ',
          categoryId: 1,
          description: 'Sách XSTK, có bài tập giải sẵn.',
          condition: 'Trung bình',
          quantity: 1,
          image: '',
          ownerId: 3,
          status: 'pending',
          handover: 'Trực tiếp',
          createdAt: '2025-10-01'
        }
      ],

      requests: [
        {
          id: 1,
          bookId: 1,
          requesterId: 3,
          message: 'Em cần sách này cho học kỳ tới ạ',
          preferredMethod: 'Trực tiếp tại trường',
          preferredTime: '',
          status: 'pending',
          note: '',
          cancelReason: '',
          statusHistory: [
            {
              fromStatus: null,
              toStatus: 'pending',
              changedBy: 3,
              changedAt: '2025-10-05T00:00:00.000Z',
              note: 'Gửi yêu cầu nhận sách'
            }
          ],
          createdAt: '2025-10-05',
          updatedAt: '2025-10-05'
        }
      ],

      notifications: [],
      reshares: [],
      volunteerApplications: [],
      reports: [],
      handovers: [],
      receipts: [],
      incidents: [],
      activityLogs: [],
      permissions: {
        student: ['books.view', 'books.post', 'requests.manage', 'profile.manage'],
        volunteer: ['books.view', 'requests.manage', 'handover.confirm', 'profile.manage'],
        admin: ['*']
      },

      nextIds: {
        user: 5,
        book: 5,
        request: 2,
        category: 6,
        notification: 1,
        reshare: 1,
        volunteerApplication: 1,
        report: 1,
        handover: 1,
        receipt: 1,
        incident: 1,
        activityLog: 1
      }
    };
  },

  /** Load dữ liệu từ localStorage */
  load() {
    const raw = localStorage.getItem(this.key);
    if (!raw) {
      const data = this.default();
      this.save(data);
      return data;
    }

    const saved = JSON.parse(raw);
    const defaults = this.default();
    const merged = {
      ...defaults,
      ...saved,
      users: saved.users || defaults.users,
      categories: saved.categories || defaults.categories,
      books: saved.books || defaults.books,
      requests: saved.requests || defaults.requests,
      notifications: saved.notifications || defaults.notifications,
      reshares: saved.reshares || defaults.reshares,
      volunteerApplications: saved.volunteerApplications || defaults.volunteerApplications,
      reports: saved.reports || defaults.reports,
      handovers: saved.handovers || defaults.handovers,
      receipts: saved.receipts || defaults.receipts,
      incidents: saved.incidents || defaults.incidents,
      activityLogs: saved.activityLogs || defaults.activityLogs,
      permissions: saved.permissions || defaults.permissions,
      nextIds: { ...defaults.nextIds, ...(saved.nextIds || {}) }
    };
    return merged;
  },

  /** Lưu dữ liệu vào localStorage */
  save(data) {
    localStorage.setItem(this.key, JSON.stringify(data));
  },

  /** Lấy dữ liệu hiện tại */
  get() {
    return this.load();
  },

  /** Cập nhật dữ liệu qua hàm callback */
  update(fn) {
    const data = this.load();
    fn(data);
    this.save(data);
    return data;
  }
};
