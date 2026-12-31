(() => {
  document.getElementById('year').textContent = new Date().getFullYear();
  const langBtn = document.getElementById('langBtn'); let lang = 'fa';
  langBtn.addEventListener('click', () => { lang = lang === 'fa' ? 'en' : 'fa'; document.documentElement.lang = lang; document.documentElement.dir = lang === 'fa' ? 'rtl' : 'ltr'; document.querySelectorAll('[data-fa]').forEach(el => el.textContent = el.dataset[lang]); langBtn.textContent = lang === 'fa' ? 'EN' : 'FA'; });
  const gallery = document.getElementById('gallery');
  if (!window.supabase || !window.SUPABASE_URL || !window.SUPABASE_ANON_KEY) { gallery.innerHTML = '<div class="empty">اتصال به گالری در دسترس نیست.</div>'; return; }
  const db = window.supabase.createClient(window.SUPABASE_URL, window.SUPABASE_ANON_KEY);
  async function load() {
    const { data, error } = await db.from('en_gallery').select('*').eq('is_published', true).order('sort_order', {ascending:true}).order('created_at', {ascending:false});
    if (error) { gallery.innerHTML = '<div class="empty">دریافت نمونه‌کارها ناموفق بود. تنظیمات اتصال را بررسی کنید.</div>'; return; }
    if (!data?.length) { gallery.innerHTML = '<div class="empty">هنوز نمونه‌کاری منتشر نشده است. عکس‌ها را از پنل مدیریت اضافه کن.</div>'; return; }
    gallery.innerHTML = data.map(item => { const {data:{publicUrl}} = db.storage.from('ehsan-portfolio').getPublicUrl(item.image_path); return `<article class="gallery-card"><img loading="lazy" src="${publicUrl}" alt="${escapeHtml(item.alt_text || item.title)}"><div class="meta"><h3>${escapeHtml(item.title)}</h3><p>${escapeHtml(item.caption)}</p></div></article>`; }).join('');
  }
  function escapeHtml(s='') { return String(s).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c])); }
  load();
})();
