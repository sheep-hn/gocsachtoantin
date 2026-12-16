/* =====================================================
   T.R.E.E – Helper Functions
   File: helpers.js
   ===================================================== */

const $ = (sel, el = document) => el.querySelector(sel);
const $$ = (sel, el = document) => [...el.querySelectorAll(sel)];

/** Hiển thị toast thông báo */
function toast(msg, type = 'info') {
  const el = document.createElement('div');
  el.className = `toast ${type}`;
  el.textContent = msg;
  $('#toasts').appendChild(el);
  setTimeout(() => el.remove(), 3200);
}

/** Định dạng ngày */
function formatDate(d) {
  if (!d) return '—';
  const dt = new Date(d);
  return dt.toLocaleDateString('vi-VN');
}

/** Định dạng ngày và giờ */
function formatDateTime(d) {
  if (!d) return '—';
  const dt = new Date(d);
  return Number.isNaN(dt.getTime()) ? '—' : dt.toLocaleString('vi-VN');
}

function exportExcelFile(fileName, sheetName, headers, rows) {
  const escapeXml = value => String(value == null ? '' : value)
    .replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F]/g, '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&apos;');
  const makeRow = (cells, styleId = '') => `
    <Row>${cells.map(value => `<Cell${styleId ? ` ss:StyleID="${styleId}"` : ''}><Data ss:Type="String">${escapeXml(value)}</Data></Cell>`).join('')}</Row>`;
  const safeSheetName = String(sheetName || 'Du lieu').replace(/[\\/?*\[\]:]/g, ' ').slice(0, 31) || 'Du lieu';
  const workbook = `<?xml version="1.0" encoding="UTF-8"?>
<?mso-application progid="Excel.Sheet"?>
<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet"
 xmlns:o="urn:schemas-microsoft-com:office:office"
 xmlns:x="urn:schemas-microsoft-com:office:excel"
 xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet"
 xmlns:html="http://www.w3.org/TR/REC-html40">
 <Styles><Style ss:ID="Header"><Font ss:Bold="1"/><Interior ss:Color="#D9EDE9" ss:Pattern="Solid"/></Style></Styles>
 <Worksheet ss:Name="${escapeXml(safeSheetName)}"><Table>
 ${makeRow(headers, 'Header')}
 ${rows.map(row => makeRow(row)).join('')}
 </Table></Worksheet>
</Workbook>`;
  const blob = new Blob(['\uFEFF', workbook], { type: 'application/vnd.ms-excel;charset=utf-8' });
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = fileName.endsWith('.xls') ? fileName : `${fileName}.xls`;
  document.body.appendChild(link);
  link.click();
  link.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}

function escapeHtml(value) {
  const entities = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };
  return String(value == null ? '' : value).replace(/[&<>"']/g, char => entities[char]);
}

function bookCoverMarkup(book) {
  const category = getCategory(book.categoryId)?.name || 'Khác';
  const categoryKey = category.toLowerCase();
  const theme = categoryKey.includes('toán')
    ? 'math'
    : categoryKey.includes('tin')
      ? 'computer'
      : categoryKey.includes('vật lý')
        ? 'physics'
        : categoryKey.includes('ngoại ngữ')
          ? 'language'
          : 'general';
  const symbol = {
    math: '∑',
    computer: '{ }',
    physics: '⚛',
    language: 'A',
    general: '✦'
  }[theme];
  const rawImage = typeof book.image === 'string' ? book.image.trim() : '';
  const image = /^(https?:\/\/|data:image\/(?:png|jpe?g|webp);base64,)/i.test(rawImage)
    ? rawImage
    : '';

  return `
    <div class="book-cover-art book-cover-art--${theme}${image ? ' has-image' : ''}">
      ${image ? `<img class="book-cover-image" src="${escapeHtml(image)}" alt="Bìa sách ${escapeHtml(book.title)}" loading="lazy" onerror="this.remove()" />` : ''}
      <span class="book-cover-kicker">${escapeHtml(category)}</span>
      <span class="book-cover-symbol" aria-hidden="true">${symbol}</span>
      <div class="book-cover-copy">
        <small>GIÁO TRÌNH T.R.E.E</small>
        <strong>${escapeHtml(book.title || 'Sách chia sẻ')}</strong>
        <span>${escapeHtml(book.author || '')}</span>
      </div>
      <span class="book-cover-brand">TOÁN–TIN</span>
    </div>
  `;
}

/**
 * Badge trạng thái
 * @param {string} status
 * @param {'book'|'req'} type
 */
function statusBadge(status, type = 'book') {
  const map = type === 'book'
    ? {
        active:      ['Đang chia sẻ', 'badge-success'],
        pending:     ['Chờ duyệt', 'badge-warning'],
        hidden:      ['Tạm ẩn', 'badge-muted'],
        exhausted:   ['Đã hết', 'badge-muted'],
        out_of_stock:['Đã hết', 'badge-muted'],
        transferred: ['Đã trao', 'badge-info'],
        rejected:    ['Từ chối', 'badge-danger']
      }
    : {
        pending:    ['Chờ xác nhận', 'badge-warning'],
        confirmed:  ['Đã xác nhận', 'badge-info'],
        accepted:   ['Đã xác nhận', 'badge-info'],
        arranging:  ['Đang sắp xếp bàn giao', 'badge-primary'],
        completed:  ['Đã bàn giao', 'badge-success'],
        handed_over:['Đã bàn giao', 'badge-success'],
        rejected:   ['Bị từ chối', 'badge-danger'],
        cancelled:  ['Đã hủy', 'badge-muted'],
        issue:      ['Có sự cố', 'badge-danger'],
        incident:   ['Có sự cố', 'badge-danger']
      };

  const [label, cls] = map[status] || [status, 'badge-muted'];
  return `<span class="badge ${cls}">${label}</span>`;
}

/** Nhãn vai trò */
function roleLabel(role) {
  return {
    student:   'Sinh viên',
    volunteer: 'Tình nguyện viên',
    admin:     'Quản trị viên'
  }[role] || role;
}

function requestStatusLabel(status) {
  return {
    pending: 'Chờ xác nhận',
    confirmed: 'Đã xác nhận',
    accepted: 'Đã xác nhận',
    arranging: 'Đang sắp xếp bàn giao',
    completed: 'Đã bàn giao',
    handed_over: 'Đã bàn giao',
    rejected: 'Bị từ chối',
    cancelled: 'Đã hủy',
    incident: 'Có sự cố',
    issue: 'Có sự cố'
  }[status] || status || '—';
}

function bookStatusLabel(status) {
  return {
    active: 'Đang chia sẻ',
    pending: 'Chờ duyệt',
    hidden: 'Tạm ẩn',
    exhausted: 'Đã hết',
    out_of_stock: 'Đã hết',
    transferred: 'Đã trao',
    rejected: 'Từ chối'
  }[status] || status || '—';
}

/** Lấy user theo id */
function getUser(id) {
  return DB.get().users.find(u => u.id === id);
}

/** Lấy category theo id */
function getCategory(id) {
  return DB.get().categories.find(c => c.id === id);
}

/** Lấy book theo id */
function getBook(id) {
  return DB.get().books.find(b => b.id === id);
}
