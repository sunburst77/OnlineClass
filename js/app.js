(function () {
  console.log('[app.js] 시작');

  const url = window.ONLINE_CLASS_SUPABASE_URL;
  const key = window.ONLINE_CLASS_SUPABASE_ANON_KEY;
  const sb = window.supabase;

  console.log('[app.js] url:', !!url, 'key:', !!key, 'supabase:', typeof sb);

  if (!url || !key) {
    console.error('[app.js] config.js에서 URL/KEY를 찾을 수 없습니다.');
    window.loginFromModal = function () { alert('config.js 로드 실패'); };
    window.signupFromModal = window.loginFromModal;
    return;
  }

  if (!sb) {
    console.error('[app.js] window.supabase가 undefined — CDN 로드 실패');
    window.loginFromModal = function () { alert('Supabase CDN 로드 실패'); };
    window.signupFromModal = window.loginFromModal;
    return;
  }

  /** localStorage 실패 시 세션 저장이 멈추는 경우 방지 */
  var authStorage;
  try {
    var __sbT = '__sb_ls_test__';
    localStorage.setItem(__sbT, '1');
    localStorage.removeItem(__sbT);
    authStorage = localStorage;
  } catch (lsErr) {
    console.warn('[app.js] localStorage 사용 불가 → 메모리 저장소', lsErr);
    var __mem = {};
    authStorage = {
      getItem: function (key) {
        return Object.prototype.hasOwnProperty.call(__mem, key) ? __mem[key] : null;
      },
      setItem: function (key, val) {
        __mem[key] = String(val);
      },
      removeItem: function (key) {
        delete __mem[key];
      },
    };
  }

  /**
   * 일부 브라우저/환경에서 navigator.locks(Web Locks)가 풀리지 않아
   * getSession / setSign이 영구 대기하는 경우가 있음 → 잠금 없이 즉시 실행.
   * (단일 탭·단일 클라이언트 정적 페이지에서는 보통 안전함.)
   */
  async function authLockBypass(_name, _acquireTimeout, fn) {
    return await fn();
  }

  /** Supabase JS 기본 storage 키와 동일 */
  function getAuthStorageKeyFromUrl() {
    var base = String(url).replace(/\/+$/, '');
    var host = new URL(base + '/auth/v1').hostname;
    return 'sb-' + host.split('.')[0] + '-auth-token';
  }

  function readSessionFromAuthStorage() {
    try {
      var raw = authStorage.getItem(getAuthStorageKeyFromUrl());
      if (!raw) return null;
      var s = JSON.parse(raw);
      if (
        s &&
        typeof s.access_token === 'string' &&
        typeof s.refresh_token === 'string' &&
        typeof s.expires_at === 'number' &&
        s.user &&
        s.user.id
      ) {
        return s;
      }
    } catch (_e) {}
    return null;
  }

  var client;
  try {
    client = sb.createClient(url, key, {
      auth: {
        storage: authStorage,
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: false,
        lock: authLockBypass,
      },
    });
    console.log('[app.js] client 생성 완료');
    window.onlineClassClient = client;
  } catch (e) {
    console.error('[app.js] createClient 실행 오류:', e);
    window.loginFromModal = function () { alert('createClient 오류: ' + e.message); };
    window.signupFromModal = window.loginFromModal;
    return;
  }

  /** GoTrue getSession 이 영구 대기할 때 REST/Storage 로그인은 이미 끝난 상태이므로 storage 에서 즉시 복구 */
  (function patchAuthGetSessionRace() {
    var orig = client.auth.getSession.bind(client.auth);
    var raceMs = 1800;
    client.auth.getSession = async function getSessionWithStorageFallback() {
      try {
        return await Promise.race([
          orig(),
          new Promise(function (_, rej) {
            setTimeout(function () {
              rej(new Error('__auth_get_session_timeout'));
            }, raceMs);
          }),
        ]);
      } catch (err) {
        if (!err || err.message !== '__auth_get_session_timeout') {
          throw err;
        }
        console.warn('[auth] getSession ' + raceMs + 'ms 초과 → storage 세션으로 대체');
        var stored = readSessionFromAuthStorage();
        if (stored) {
          return { data: { session: stored }, error: null };
        }
        return { data: { session: null }, error: null };
      }
    };
  })();

  const APP_SLUG = window.APP_SLUG || 'online-class-landing';
  const COURSE_CATALOG = {
    'react-nextjs': 'React & Next.js 프로덕션 레벨 웹앱',
    'python-data': 'Python 데이터 분석 & 시각화',
    'ux-ui-design': 'UX/UI 디자인 시스템 워크숍',
    'nodejs-api': 'Node.js API 설계와 운영 자동화',
    'ai-automation': '생성형 AI 실무 자동화',
    'performance-marketing': '퍼포먼스 마케팅 데이터 캠프',
    'spring-boot-api': 'Spring Boot & JPA 실전 서버 개발',
    'flutter-mobile': 'Flutter 앱 개발 A to Z',
    'sql-analytics': 'SQL & 데이터 분석 실무',
  };
  window.COURSE_CATALOG = COURSE_CATALOG;
  const POST_TYPE_LABELS = {
    free: '자유',
    qa: 'QA',
  };
  window.POST_TYPE_LABELS = POST_TYPE_LABELS;
  const COURSE_META = {
    'react-nextjs': { track: 'Frontend', duration: '8주 과정', image: 'Slice 1.png', badge: 'HOT', live: '342명 수강중', instructor: '강민호 강사', instructorChar: '강', rating: '4.9', desc: 'SSR, ISR부터 최적화 전략까지 실무 프로젝트로 배우는 풀스택 과정', startAt: '2026-05-20T19:30:00+09:00', endAt: '2026-07-08T21:30:00+09:00' },
    'python-data': { track: 'Data', duration: '10주 과정', image: 'Slice 2.png', badge: 'NEW', live: '187명 수강중', instructor: '정유진 강사', instructorChar: '정', rating: '4.8', desc: 'Pandas, Matplotlib부터 실무 대시보드 제작까지 한 번에 정복', startAt: '2026-05-22T20:00:00+09:00', endAt: '2026-07-24T22:00:00+09:00' },
    'ux-ui-design': { track: 'Design', duration: '6주 과정', image: 'Slice 3.png', badge: 'BEST', live: '256명 수강중', instructor: '윤서아 강사', instructorChar: '윤', rating: '4.9', desc: 'Figma 기반 디자인 토큰, 컴포넌트 설계부터 핸드오프까지', startAt: '2026-05-25T19:00:00+09:00', endAt: '2026-06-29T21:00:00+09:00' },
    'nodejs-api': { track: 'Backend', duration: '7주 과정', image: 'Slice 4.png', badge: 'RISING', live: '213명 수강중', instructor: '한지훈 강사', instructorChar: '한', rating: '4.7', desc: '인증, 모니터링, 배포까지 실전 백엔드 운영 노하우를 배우는 과정', startAt: '2026-05-27T20:00:00+09:00', endAt: '2026-07-15T22:00:00+09:00' },
    'ai-automation': { track: 'AI', duration: '5주 과정', image: 'Slice 5.png', badge: 'TREND', live: '168명 수강중', instructor: '오지은 강사', instructorChar: '오', rating: '4.8', desc: '프롬프트 설계부터 업무 자동화 워크플로우 구축까지 빠르게 학습', startAt: '2026-05-30T20:00:00+09:00', endAt: '2026-07-04T22:00:00+09:00' },
    'performance-marketing': { track: 'Marketing', duration: '4주 과정', image: 'Slice 6.png', badge: 'LIVE', live: '294명 수강중', instructor: '서주원 강사', instructorChar: '서', rating: '4.8', desc: '광고 성과 분석과 예산 최적화 전략을 실습 중심으로 학습', startAt: '2026-06-01T19:30:00+09:00', endAt: '2026-06-22T21:30:00+09:00' },
  };

  function formatDateTime(iso) {
    if (!iso) return '';
    const d = new Date(iso);
    if (isNaN(d.getTime())) return '';
    const date = d.toLocaleDateString('ko-KR', { month: '2-digit', day: '2-digit' });
    const time = d.toLocaleTimeString('ko-KR', { hour: '2-digit', minute: '2-digit', hour12: false });
    return date + ' ' + time;
  }
  let currentUserId = null;

  /** JWT user_metadata.app_slugs 에 현재 앱을 넣어야 글/댓글 쓰기 RLS 통과 */
  async function ensureAppSlugs() {
    const {
      data: { session },
    } = await client.auth.getSession();
    if (!session?.user) return;
    const meta = session.user.user_metadata || {};
    const raw = meta.app_slugs;
    let slugs = Array.isArray(raw) ? raw.map(String) : [];
    if (typeof meta.app_slug === 'string' && meta.app_slug && !slugs.includes(meta.app_slug)) {
      slugs.push(meta.app_slug);
    }
    if (slugs.includes(APP_SLUG)) return;
    slugs.push(APP_SLUG);
    const { error } = await client.auth.updateUser({
      data: {
        app_slugs: slugs,
        app_slug: APP_SLUG,
      },
    });
    if (error) console.warn('app_slugs 갱신 실패:', error.message);
  }

  function escapeHtml(s) {
    const d = document.createElement('div');
    d.textContent = s;
    return d.innerHTML;
  }

  function formatTime(iso) {
    if (!iso) return '';
    const d = new Date(iso);
    const now = new Date();
    const diff = Math.floor((now - d) / 1000);
    if (diff < 60) return '방금 전';
    if (diff < 3600) return `${Math.floor(diff / 60)}분 전`;
    if (diff < 86400) return `${Math.floor(diff / 3600)}시간 전`;
    return d.toLocaleDateString('ko-KR');
  }

  function firstChar(name) {
    if (!name || !name.trim()) return '?';
    return name.trim().charAt(0);
  }

  async function getSession() {
    const { data } = await client.auth.getSession();
    return data.session;
  }

  function showToast(msg, isErr) {
    let el = document.getElementById('app-toast');
    if (!el) {
      el = document.createElement('div');
      el.id = 'app-toast';
      el.className =
        'fixed bottom-6 left-1/2 -translate-x-1/2 z-[200] max-w-md px-4 py-3 rounded-lg text-sm text-white shadow-lg transition-opacity';
      document.body.appendChild(el);
    }
    el.textContent = msg;
    el.className =
      'fixed bottom-6 left-1/2 -translate-x-1/2 z-[200] max-w-md px-4 py-3 rounded-lg text-sm text-white shadow-lg ' +
      (isErr ? 'bg-red-900/90' : 'bg-slate-800/95');
    el.style.opacity = '1';
    clearTimeout(el._t);
    el._t = setTimeout(() => {
      el.style.opacity = '0';
    }, 3200);
  }

  async function updateNav() {
    const session = await getSession();
    currentUserId = session?.user?.id || null;
    const guestWrap = document.getElementById('nav-guest-wrap');
    const userWrap = document.getElementById('nav-user-wrap');
    const userLabel = document.getElementById('nav-user-label');
    if (!guestWrap || !userWrap) return;

    if (session?.user) {
      guestWrap.classList.add('hidden');
      userWrap.classList.remove('hidden');
      userWrap.classList.add('flex');
      const email = session.user.email || '';
      const meta = session.user.user_metadata || {};
      userLabel.textContent = meta.display_name || email.split('@')[0] || '회원';
      await loadEnrollments(session.user.id);
    } else {
      enrolledSet.clear();
      if (typeof updateCourseButtons === 'function') updateCourseButtons();
      guestWrap.classList.remove('hidden');
      userWrap.classList.add('hidden');
      userWrap.classList.remove('flex');
    }
  }

  window.openSignupModal = function () {
    switchAuthTab('signup');
    const modal = document.getElementById('loginModal');
    if (!modal) return;
    modal.classList.remove('hidden');
    modal.classList.add('flex');
    document.body.style.overflow = 'hidden';
  };

  window.openLoginModal = function () {
    location.href = 'login.html';
  };

  window.closeLoginModal = function () {};
  window.switchAuthTab = function () {};

  // 프로필 편집은 dashboard.html에서 직접 처리
  window.openProfileModal  = function () { location.href = 'dashboard.html'; };
  window.closeProfileModal = function () {};
  window.saveProfile       = function () {};

  // ─────────── 수강신청 ───────────

  var enrolledSet = new Set();

  function courseCardThumbEl(card) {
    if (!card || !card.children || !card.children.length) return null;
    for (var i = 0; i < card.children.length; i++) {
      var ch = card.children[i];
      if (!ch.classList) continue;
      if (ch.classList.contains('glass-top-line')) continue;
      var img = ch.querySelector ? ch.querySelector('img') : null;
      if (img) return ch;
    }
    return null;
  }

  function setCourseCardEnrolledHighlight(card, enrolled) {
    if (!card) return;
    var CLS = 'course-card--my-enrollment';
    var pill = card.querySelector('.course-enrolled-pill');
    if (!enrolled) {
      card.classList.remove(CLS);
      if (pill) pill.remove();
      return;
    }
    card.classList.add(CLS);
    var thumb = courseCardThumbEl(card);
    if (!thumb) return;
    if (!pill) {
      pill = document.createElement('span');
      pill.className = 'course-enrolled-pill';
      pill.setAttribute('aria-hidden', 'true');
      pill.textContent = '내 강좌';
      thumb.appendChild(pill);
    }
  }

  function updateCourseButtons() {
    document.querySelectorAll('[id^="enroll-btn-"]').forEach(function (btn) {
      var courseId = btn.id.replace('enroll-btn-', '');
      var card = btn.closest('.course-card');
      var enrolled = enrolledSet.has(courseId);

      setCourseCardEnrolledHighlight(card, enrolled);

      if (enrolled) {
        btn.textContent = '✓ 수강 중';
        var mtClass = /\bmt-3\b/.test(btn.className) ? 'mt-3' : 'mt-5';
        btn.className =
          'enroll-btn ' + mtClass + ' w-full text-sm py-2.5 rounded-lg border-[0.5px] border-white/30 bg-white/[0.10] backdrop-blur-md text-white/90 cursor-default transition-all font-normal shadow-[inset_0_1px_0_rgba(255,255,255,0.2),inset_0_-1px_0_rgba(0,0,0,0.25)]';
        btn.disabled = true;
      } else {
        btn.textContent = '수강신청';
        var mtClass2 = /\bmt-3\b/.test(btn.className) ? 'mt-3' : 'mt-5';
        btn.className =
          'enroll-btn ' + mtClass2 + ' w-full text-sm py-2.5 rounded-lg emboss-btn border-[0.5px] border-white/20 text-white/60 hover:text-white hover:bg-white/5 transition-all';
        btn.disabled = false;
      }
    });
  }

  async function loadEnrollments(userId) {
    var res = await client
      .from('enrollments')
      .select('course_id')
      .eq('user_id', userId)
      .eq('app_slug', APP_SLUG);
    enrolledSet.clear();
    if (res.data) res.data.forEach(function (e) { enrolledSet.add(e.course_id); });
    updateCourseButtons();
  }

  async function loadCoursesFromDb() {
    const container = document.getElementById('courses-container');
    if (!container) return;

    const { data, error } = await client
      .from('courses')
      .select('id, name, short_desc, track, duration_label, level, instructor_name, instructor_avatar_char, thumbnail_url, badge_label, live_count, rating, price_krw, start_at, end_at, is_open, sort_order')
      .eq('app_slug', APP_SLUG)
      .eq('is_open', true)
      .order('sort_order', { ascending: true })
      .limit(6);
    if (error || !data || !data.length) return; // DB 미연동 환경에서는 정적 카드 fallback

    container.innerHTML = data
      .map(function (c) {
        const m = COURSE_META[c.id] || {};
        const courseName = c.name || COURSE_CATALOG[c.id] || '강의명';
        const badge = c.badge_label || m.badge || 'COURSE';
        const track = c.track || m.track || 'General';
        const duration = c.duration_label || m.duration || '상시';
        const desc = c.short_desc || m.desc || '강의 상세를 확인해보세요.';
        const image = c.thumbnail_url || m.image || 'Slice 1.png';
        const live = (typeof c.live_count === 'number' ? (c.live_count + '명 수강중') : null) || m.live || '수강생 정보 준비중';
        const inst = c.instructor_name ? (c.instructor_name + ' 강사') : (m.instructor || '강사 정보 준비중');
        const instChar = c.instructor_avatar_char || m.instructorChar || firstChar(inst);
        const rating = c.rating != null ? String(c.rating) : (m.rating || '-');
        const priceText = (typeof c.price_krw === 'number' && c.price_krw > 0)
          ? ('₩ ' + c.price_krw.toLocaleString('ko-KR'))
          : null;
        return `
        <div class="course-card relative rounded-2xl overflow-hidden bg-white/[0.02] backdrop-blur-md text-left">
          <div class="glass-top-line"></div>
          <div class="aspect-[16/9] relative overflow-hidden">
            <img src="${escapeHtml(image)}" alt="강좌 썸네일" class="absolute inset-0 w-full h-full object-cover object-top" />
            <div class="absolute top-4 left-4 z-10">
              <span class="emboss-badge course-thumb-badge backdrop-blur-md text-white text-xs px-2.5 py-1 rounded-full">${escapeHtml(badge)}</span>
            </div>
            <div class="course-thumb-meta absolute top-4 right-4 z-10 flex items-center gap-1.5">
              <span class="w-2 h-2 shrink-0 rounded-full bg-green-400 pulse-dot shadow-[0_0_6px_rgba(74,222,128,0.85)]"></span>
              <span class="live-label text-xs">${escapeHtml(live)}</span>
            </div>
          </div>
          <div class="p-8">
            <p class="text-primary-300 text-xs font-normal tracking-wider uppercase mb-2">${escapeHtml(track)} · ${escapeHtml(duration)}</p>
            <h3 class="text-white text-lg font-light leading-snug">${escapeHtml(courseName)}</h3>
            <p class="text-white/40 text-sm mt-3 leading-relaxed">${escapeHtml(desc)}</p>
            <div class="flex items-center justify-between mt-6">
              <div class="flex items-center gap-2">
                <div class="w-7 h-7 rounded-full bg-white/10 flex items-center justify-center">
                  <span class="text-white/60 text-xs">${escapeHtml(instChar)}</span>
                </div>
                <span class="text-white/50 text-xs">${escapeHtml(inst)}</span>
              </div>
              <span class="text-white/30 text-xs">⭐ ${escapeHtml(rating)}</span>
            </div>
            ${priceText ? `<p class="mt-3 text-primary-300 text-sm">${escapeHtml(priceText)}</p>` : ''}
            <a href="course-detail.html?course=${encodeURIComponent(c.id)}"
              class="mt-5 w-full inline-flex items-center justify-center text-sm py-2.5 rounded-lg border-[0.5px] border-white/15 text-white/45 hover:text-white/70 hover:bg-white/5 transition-all">
              상세보기
            </a>
            <button type="button" id="enroll-btn-${escapeHtml(c.id)}"
              onclick="enrollCourse('${escapeHtml(c.id)}', '${escapeHtml(courseName).replace(/'/g, "\\'")}')"
              class="enroll-btn mt-5 w-full text-sm py-2.5 rounded-lg emboss-btn border-[0.5px] border-white/20 text-white/60 hover:text-white hover:bg-white/5 transition-all">
              수강신청
            </button>
          </div>
        </div>`;
      })
      .join('');

    updateCourseButtons();
  }

  window.enrollCourse = async function (courseId, courseName) {
    var session = await getSession();
    if (!session) { openLoginModal(); return; }

    if (enrolledSet.has(courseId)) {
      showToast('이미 수강 중인 강좌입니다.');
      return;
    }

    var btn = document.getElementById('enroll-btn-' + courseId);
    if (btn) { btn.disabled = true; btn.textContent = '신청 중…'; }

    var res = await client.from('enrollments').insert({
      user_id:     session.user.id,
      course_id:   courseId,
      course_name: courseName,
      app_slug:    APP_SLUG,
    });

    if (res.error) {
      if (btn) { btn.disabled = false; btn.textContent = '수강신청'; }
      showToast(res.error.message || '수강신청에 실패했습니다.', true);
      return;
    }

    enrolledSet.add(courseId);
    updateCourseButtons();
    // 강의 상세 페이지의 줌 버튼도 즉시 표시
    if (typeof window.__showDetailZoomButtons === 'function') {
      window.__showDetailZoomButtons(courseId);
    }
    showToast('수강신청이 완료되었습니다! 마이페이지에서 확인하세요.');
  };

  window.signOut = async function () {
    await client.auth.signOut();
    showToast('로그아웃되었습니다.');
    await updateNav();
    await loadPosts();
  };

  function jwtExpiresAt(accessToken) {
    try {
      var p = accessToken.split('.')[1];
      var b = p.replace(/-/g, '+').replace(/_/g, '/');
      while (b.length % 4) b += '=';
      var pl = JSON.parse(atob(b));
      return typeof pl.exp === 'number' ? pl.exp : null;
    } catch (_e) {
      return null;
    }
  }

  async function fetchAuthUser(accessToken) {
    var userUrl = String(url).replace(/\/+$/, '') + '/auth/v1/user';
    var res = await fetch(userUrl, {
      headers: { apikey: key, Authorization: 'Bearer ' + accessToken },
    });
    var text = await res.text();
    var j;
    try {
      j = text ? JSON.parse(text) : {};
    } catch (_e) {
      return null;
    }
    return res.ok ? j : null;
  }

  /**
   * setSession 이 Web Locks 등으로 영구 대기할 때, GoTrue 가 쓰는 storage 형식과 동일하게 직접 저장.
   * @see @supabase/auth-js _isValidSession
   */
  async function writeSessionToAuthStorage(tokenJson) {
    var expiresAt = tokenJson.expires_at;
    if (typeof expiresAt !== 'number') {
      if (typeof tokenJson.expires_in === 'number') {
        expiresAt = Math.floor(Date.now() / 1000) + tokenJson.expires_in;
      } else {
        var jexp = jwtExpiresAt(tokenJson.access_token);
        expiresAt = jexp != null ? jexp : Math.floor(Date.now() / 1000) + 3600;
      }
    }
    var user = tokenJson.user;
    if (!user || !user.id) {
      user = await fetchAuthUser(tokenJson.access_token);
    }
    if (!user || !user.id) {
      return { ok: false, message: '사용자 정보를 가져오지 못했습니다.' };
    }
    var sessionObj = {
      access_token: tokenJson.access_token,
      refresh_token: tokenJson.refresh_token,
      expires_at: expiresAt,
      expires_in: tokenJson.expires_in,
      token_type: tokenJson.token_type || 'bearer',
      user: user,
    };
    authStorage.setItem(getAuthStorageKeyFromUrl(), JSON.stringify(sessionObj));
    console.log('[login] auth storage 직접 저장 (setSession 우회)');
    return { ok: true, session: sessionObj };
  }

  /**
   * token 은 fetch 로 받고 storage 에 맞춰 저장한 뒤 getSession 으로 클라이언트와 맞춤.
   * (setSession 만 따로 쓰면 Web Locks 등으로 멈추는 환경이 있었음 → lockBypass + 직접 저장)
   */
  async function signInWithPasswordViaFetch(email, password) {
    var base = String(url).replace(/\/+$/, '');
    var tokenUrl = base + '/auth/v1/token?grant_type=password';
    var ctrl = new AbortController();
    var tid = setTimeout(function () {
      console.warn('[login] fetch abort (20s)');
      ctrl.abort();
    }, 20000);
    try {
      console.log('[login] fetch POST', '/auth/v1/token?grant_type=password');
      var res = await fetch(tokenUrl, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          apikey: key,
          Authorization: 'Bearer ' + key,
        },
        body: JSON.stringify({ email: email, password: password }),
        signal: ctrl.signal,
      });
      var text = await res.text();
      console.log('[login] fetch status', res.status, text.length > 160 ? text.slice(0, 160) + '…' : text);
      var json = {};
      try {
        json = text ? JSON.parse(text) : {};
      } catch (_parseErr) {
        return { data: null, error: { message: '서버 응답을 해석할 수 없습니다.' } };
      }
      if (!res.ok) {
        var errMsg =
          json.error_description ||
          json.msg ||
          json.message ||
          json.error ||
          'HTTP ' + res.status;
        return { data: null, error: { message: String(errMsg) } };
      }
      if (!json.access_token || !json.refresh_token) {
        return { data: null, error: { message: '응답에 access_token / refresh_token 이 없습니다.' } };
      }
      var written = await writeSessionToAuthStorage(json);
      if (!written.ok) {
        return { data: null, error: { message: written.message } };
      }
      console.log('[login] 완료 (이후 API 는 getSession 패치가 storage 로 응답)');
      return { data: { session: written.session }, error: null };
    } catch (e) {
      if (e && e.name === 'AbortError') {
        return {
          data: null,
          error: { message: '요청 시간 초과 또는 취소됨. 방화벽·VPN·광고 차단기를 확인하세요.' },
        };
      }
      return { data: null, error: { message: e && e.message ? e.message : String(e) } };
    } finally {
      clearTimeout(tid);
    }
  }

  /** index.html 폼 — 인라인 이벤트(CSP 등) 대비: JS 로만 연결 */
  window.loginFromModal = async function () {
    console.log('[loginFromModal] 호출됨');
    const email = document.getElementById('login-email')?.value.trim() ?? '';
    const password = document.getElementById('login-password')?.value ?? '';
    if (!email || !password) {
      showToast('이메일과 비밀번호를 입력하세요.', true);
      return;
    }
    const submitBtn = document.getElementById('btn-login-submit');
    if (submitBtn) {
      submitBtn.disabled = true;
      submitBtn.dataset.prevText = submitBtn.textContent || '';
      submitBtn.textContent = '로그인 중…';
    }
    try {
      console.log('[loginFromModal] fetch 토큰 + storage 직접 저장 경로');
      const { data, error } = await signInWithPasswordViaFetch(email, password);
      console.log('[loginFromModal] 응답', error ? 'error:' + error.message : data?.session ? 'ok(session)' : 'ok(no session)');
      if (error) {
        showToast(error.message, true);
        return;
      }
      showToast('로그인되었습니다.');
      closeLoginModal();
      location.href = 'dashboard.html';
      return;
    } catch (err) {
      console.error(err);
      showToast(err?.message || '로그인 처리 중 오류가 발생했습니다.', true);
    } finally {
      if (submitBtn) {
        submitBtn.disabled = false;
        if (submitBtn.dataset.prevText != null) submitBtn.textContent = submitBtn.dataset.prevText;
      }
    }
  };

  window.signupFromModal = async function () {
    console.log('[signupFromModal] 호출됨');
    const email = document.getElementById('signup-email')?.value.trim() ?? '';
    const password = document.getElementById('signup-password')?.value ?? '';
    const fullName = document.getElementById('signup-full-name')?.value.trim() ?? '';
    const displayName = document.getElementById('signup-display-name')?.value.trim() ?? '';
    const courseTag = document.getElementById('signup-course-tag')?.value.trim() ?? '';

    if (!fullName) {
      showToast('성명을 입력하세요.', true);
      return;
    }

    try {
      const { error } = await client.auth.signUp({
        email,
        password,
        options: {
          data: {
            full_name: fullName,
            display_name: displayName || fullName,
            course_tag: courseTag || undefined,
            app_slugs: [APP_SLUG],
            app_slug: APP_SLUG,
          },
        },
      });
      if (error) {
        showToast(error.message, true);
        return;
      }
      showToast('가입 메일이 설정되어 있으면 메일을 확인하세요. 로그인해 보세요.');
      switchAuthTab('login');
      const {
        data: { session },
      } = await client.auth.getSession();
      if (session?.user) {
        await ensureAppSlugs();
        await updateNav();
        await loadPosts();
      }
    } catch (err) {
      console.error(err);
      showToast(err?.message || '회원가입 처리 중 오류가 발생했습니다.', true);
    }
  };

  function bindAuthFormButtons() {
    var lb = document.getElementById('btn-login-submit');
    if (lb) {
      lb.addEventListener(
        'click',
        function (e) {
          e.preventDefault();
          e.stopPropagation();
          console.log('[login] addEventListener(click)');
          window.loginFromModal();
        },
        true
      );
    }
    var lf = document.getElementById('form-login');
    if (lf) {
      lf.addEventListener(
        'submit',
        function (e) {
          e.preventDefault();
          e.stopPropagation();
          console.log('[login] addEventListener(submit)');
          window.loginFromModal();
        },
        true
      );
    }
    var sb = document.getElementById('btn-signup-submit');
    if (sb) {
      sb.addEventListener(
        'click',
        function (e) {
          e.preventDefault();
          e.stopPropagation();
          console.log('[signup] addEventListener(click)');
          window.signupFromModal();
        },
        true
      );
    }
    var sf = document.getElementById('form-signup');
    if (sf) {
      sf.addEventListener(
        'submit',
        function (e) {
          e.preventDefault();
          e.stopPropagation();
          console.log('[signup] addEventListener(submit)');
          window.signupFromModal();
        },
        true
      );
    }
  }

  bindAuthFormButtons();

  document.getElementById('btn-google')?.addEventListener('click', async () => {
    const { error } = await client.auth.signInWithOAuth({
      provider: 'google',
      options: { redirectTo: window.location.origin + window.location.pathname },
    });
    if (error) showToast(error.message, true);
  });

  window.openPostEditorModal = async function () {
    const session = await getSession();
    if (!session) {
      openLoginModal();
      return;
    }
    document.getElementById('post-editor-title').value = '';
    document.getElementById('post-editor-content').value = '';
    var typeSel = document.getElementById('post-editor-type');
    if (typeSel) typeSel.value = '';
    var courseSel = document.getElementById('post-editor-course');
    if (courseSel) courseSel.value = '';
    const m = document.getElementById('postEditorModal');
    m.classList.remove('hidden');
    m.classList.add('flex');
    document.body.style.overflow = 'hidden';
  };

  window.closePostEditorModal = function (e) {
    if (e && e.target !== e.currentTarget) return;
    const m = document.getElementById('postEditorModal');
    m.classList.add('hidden');
    m.classList.remove('flex');
    document.body.style.overflow = '';
  };

  document.getElementById('form-new-post')?.addEventListener('submit', async (ev) => {
    ev.preventDefault();
    const submitBtn =
      ev.submitter || document.querySelector('#form-new-post button[type="submit"]');
    const prevLabel = submitBtn ? submitBtn.textContent : '';
    if (submitBtn) {
      submitBtn.disabled = true;
      submitBtn.textContent = '등록 중...';
    }
    const finishSubmit = function () {
      if (!submitBtn) return;
      submitBtn.disabled = false;
      submitBtn.textContent = prevLabel || '등록';
    };

    const session = await getSession();
    if (!session) {
      showToast('로그인 세션이 만료되었습니다. 다시 로그인해 주세요.', true);
      finishSubmit();
      return;
    }
    // 예전 가입 유저(트리거 적용 전)도 글 작성 가능하도록 profiles 행을 보정
    const fallbackName =
      session.user.user_metadata?.display_name ||
      session.user.user_metadata?.full_name ||
      session.user.user_metadata?.name ||
      (session.user.email ? session.user.email.split('@')[0] : '사용자');
    const { error: profileError } = await client.from('profiles').upsert(
      {
        id: session.user.id,
        display_name: fallbackName,
      },
      { onConflict: 'id' }
    );
    if (profileError) {
      showToast(profileError.message, true);
      finishSubmit();
      return;
    }
    const title = document.getElementById('post-editor-title').value.trim();
    const content = document.getElementById('post-editor-content').value.trim();
    const typeSel = document.getElementById('post-editor-type');
    const postType = typeSel ? typeSel.value : '';
    const courseSel = document.getElementById('post-editor-course');
    const courseId = courseSel ? courseSel.value : '';
    if (!postType) {
      showToast('게시판을 선택하세요.', true);
      finishSubmit();
      return;
    }
    if (!courseId) {
      showToast('강의명을 선택하세요.', true);
      finishSubmit();
      return;
    }
    if (!title || !content) {
      showToast('제목과 내용을 입력하세요.', true);
      finishSubmit();
      return;
    }

    const payload = {
      author_id: session.user.id,
      app_slug: APP_SLUG,
      post_type: postType,
      course_id: courseId,
      title,
      content,
    };
    let { error } = await client.from('posts').insert(payload);
    // 로그인 직후에는 JWT의 user_metadata(app_slugs) 반영이 늦어 RLS가 간헐적으로 거절될 수 있어 1회 재시도
    if (error && /row-level security|policy|permission/i.test(String(error.message || ''))) {
      await ensureAppSlugs();
      await client.auth.refreshSession();
      ({ error } = await client.from('posts').insert(payload));
    }
    if (error && /post_type|course_id|column/i.test(String(error.message || ''))) {
      const legacyPayload = {
        author_id: session.user.id,
        app_slug: APP_SLUG,
        course_id: courseId,
        title: POST_TYPE_LABELS[postType] ? '[' + POST_TYPE_LABELS[postType] + '] ' + title : title,
        content,
      };
      ({ error } = await client.from('posts').insert(legacyPayload));
      if (error && /course_id|column/i.test(String(error.message || ''))) {
        delete legacyPayload.course_id;
        ({ error } = await client.from('posts').insert(legacyPayload));
      }
    }

    if (error) {
      const msg = String(error.message || '');
      if (/row-level security|policy|permission|forbidden/i.test(msg)) {
        showToast(
          '권한 정책(RLS)으로 글 등록이 차단되었습니다. Supabase SQL 마이그레이션 적용이 필요합니다.',
          true
        );
      } else {
        showToast(error.message, true);
      }
      finishSubmit();
      return;
    }
    showToast('글이 등록되었습니다.');
    closePostEditorModal();
    await loadPosts();
    finishSubmit();
  });

  let currentPostId = null;

  window.openPostDetailModal = async function (postId) {
    currentPostId = postId;
    const m = document.getElementById('postDetailModal');
    const body = document.getElementById('post-detail-body');
    const titleEl = document.getElementById('post-detail-title');
    if (!m || !body || !titleEl) {
      location.href = 'community.html?openPost=' + encodeURIComponent(postId);
      return;
    }
    body.innerHTML = '<p class="text-white/40 text-sm">불러오는 중…</p>';
    m.classList.remove('hidden');
    m.classList.add('flex');
    document.body.style.overflow = 'hidden';

    let post = null;
    let error = null;
    const withCourseRes = await client
      .from('posts')
      .select('id, title, content, course_id, post_type, created_at, author_id, profiles ( display_name, course_tag )')
      .eq('id', postId)
      .eq('app_slug', APP_SLUG);
    post = withCourseRes.data && withCourseRes.data[0];
    error = withCourseRes.error;
    if (error) {
      const legacyRes = await client
        .from('posts')
        .select('id, title, content, course_id, created_at, author_id, profiles ( display_name, course_tag )')
        .eq('id', postId)
        .eq('app_slug', APP_SLUG);
      post = legacyRes.data && legacyRes.data[0] ? Object.assign({ post_type: null }, legacyRes.data[0]) : null;
      error = legacyRes.error;
      if (error && /course_id|column/i.test(String(error.message || ''))) {
        const minRes = await client
          .from('posts')
          .select('id, title, content, created_at, author_id, profiles ( display_name, course_tag )')
          .eq('id', postId)
          .eq('app_slug', APP_SLUG);
        post = minRes.data && minRes.data[0] ? Object.assign({ course_id: null, post_type: null }, minRes.data[0]) : null;
        error = minRes.error;
      }
    }
    if (error) {
      const bareRes = await client
        .from('posts')
        .select('id, title, content, course_id, post_type, created_at, author_id')
        .eq('id', postId)
        .eq('app_slug', APP_SLUG);
      post = bareRes.data && bareRes.data[0] ? Object.assign({ profiles: null }, bareRes.data[0]) : null;
      error = bareRes.error;
      if (error && /post_type|course_id|column/i.test(String(error.message || ''))) {
        const bareLegacyRes = await client
          .from('posts')
          .select('id, title, content, created_at, author_id')
          .eq('id', postId)
          .eq('app_slug', APP_SLUG);
        post = bareLegacyRes.data && bareLegacyRes.data[0]
          ? Object.assign({ course_id: null, post_type: null, profiles: null }, bareLegacyRes.data[0])
          : null;
        error = bareLegacyRes.error;
      }
    }

    if (error || !post) {
      body.innerHTML = '<p class="text-red-400 text-sm">글을 불러오지 못했습니다.</p>';
      return;
    }

    const likeMeta = await fetchPostLikeMeta(post.id);
    const name = post.profiles?.display_name || '익명';
    const tag = post.profiles?.course_tag;
    const s = await getSession();
    const canComment = !!s;
    const canDeletePost = !!(s?.user?.id && post.author_id && s.user.id === post.author_id);
    titleEl.textContent = post.title;
    body.innerHTML = `
      <div class="flex items-start gap-3 mb-4">
        <div class="avatar-glass w-10 h-10 rounded-full flex items-center justify-center flex-shrink-0">
          <span class="text-primary-300 text-sm font-normal">${escapeHtml(firstChar(name))}</span>
        </div>
        <div>
          <div class="flex items-center gap-2 flex-wrap">
            <span class="text-white text-sm">${escapeHtml(name)}</span>
            ${tag ? `<span class="text-white/30 text-xs">· ${escapeHtml(tag)}</span>` : ''}
          </div>
          <p class="text-white/30 text-xs mt-1">${formatTime(post.created_at)}</p>
        </div>
      </div>
      <p class="text-white/80 text-sm leading-relaxed whitespace-pre-wrap">${escapeHtml(post.content)}</p>
      <div class="mt-4 flex flex-wrap gap-2">
        <span class="emboss-badge bg-white/10 text-white/70 text-xs px-2.5 py-0.5 rounded-full">
          ${escapeHtml(POST_TYPE_LABELS[post.post_type] || '게시판 미지정')}
        </span>
        <span class="emboss-badge bg-primary-500/15 text-primary-300 text-xs px-2.5 py-0.5 rounded-full">
          ${escapeHtml(COURSE_CATALOG[post.course_id] || '강의 미지정')}
        </span>
      </div>
      <div class="mt-5 flex justify-end">
        <button type="button" data-like-post-id="${escapeHtml(post.id)}"
          onclick="return togglePostLike('${escapeHtml(post.id)}', this, event)"
          class="emboss-btn inline-flex items-center gap-1.5 border-[0.5px] ${likeMeta.liked ? 'border-red-300/35 text-red-300 bg-red-500/10' : 'border-white/15 text-white/55 hover:text-red-300 hover:bg-red-500/10'} text-xs px-4 py-2 rounded-lg transition-all">
          ♥ <span data-like-count-for="${escapeHtml(post.id)}">${likeMeta.count}</span> 좋아요
        </button>
      </div>
      ${
        canDeletePost
          ? `<div class="mt-6 flex justify-end">
              <button type="button" data-delete-post-id="${escapeHtml(post.id)}"
                id="post-delete-button"
                class="emboss-btn border-[0.5px] border-red-400/25 text-red-300/80 text-xs px-4 py-2 rounded-lg hover:bg-red-500/10 hover:text-red-200 transition-all">
                삭제
              </button>
            </div>`
          : ''
      }
    `;

    // 댓글 입력창 로그인 상태 동기화
    const commentInput = document.getElementById('comment-input');
    const commentSubmitBtn = document.querySelector('#form-new-comment button[type="submit"]');
    if (commentInput) {
      commentInput.disabled = !canComment;
      commentInput.placeholder = canComment ? '댓글을 입력하세요' : '로그인 후 작성할 수 있습니다';
    }
    if (commentSubmitBtn) commentSubmitBtn.disabled = !canComment;

    const postDeleteButton = document.getElementById('post-delete-button');
    if (postDeleteButton) {
      postDeleteButton.addEventListener('click', function (ev) {
        ev.preventDefault();
        ev.stopPropagation();
        window.deletePost(postDeleteButton.getAttribute('data-delete-post-id'), postDeleteButton);
      });
    }

    await loadCommentsIntoModal(postId);
  };

  window.closePostDetailModal = function (e) {
    if (e && e.target !== e.currentTarget) return;
    const m = document.getElementById('postDetailModal');
    m.classList.add('hidden');
    m.classList.remove('flex');
    currentPostId = null;
    currentReplyToId = null;
    document.body.style.overflow = '';
  };

  var currentReplyToId = null;
  var commentsSupportsParentId = null;

  window.deletePost = async function (postId, triggerButton) {
    const session = await getSession();
    if (!session) {
      showToast('로그인이 필요합니다.', true);
      return;
    }
    postId = postId || currentPostId;
    if (!postId || postId !== currentPostId) {
      showToast('삭제할 글을 확인할 수 없습니다.', true);
      return;
    }
    if (!confirm('이 글을 삭제할까요? 댓글도 함께 삭제됩니다.')) return;
    if (triggerButton) {
      triggerButton.disabled = true;
      triggerButton.textContent = '삭제 중...';
    }

    const { data, error } = await client
      .from('posts')
      .delete()
      .eq('id', postId)
      .eq('author_id', session.user.id)
      .eq('app_slug', APP_SLUG)
      .select('id');

    if (error) {
      const msg = String(error.message || 'unknown error');
      if (/row-level security|policy|permission|forbidden/i.test(msg)) {
        showToast('권한 정책(RLS)으로 글 삭제가 차단되었습니다.', true);
      } else {
        showToast('글 삭제 오류: ' + msg, true);
      }
      if (triggerButton) {
        triggerButton.disabled = false;
        triggerButton.textContent = '삭제';
      }
      return;
    }
    if (!data || !data.length) {
      showToast('본인이 작성한 글만 삭제할 수 있습니다.', true);
      if (triggerButton) {
        triggerButton.disabled = false;
        triggerButton.textContent = '삭제';
      }
      return;
    }

    showToast('글이 삭제되었습니다.');
    closePostDetailModal();
    await loadPosts();
  };

  window.togglePostLike = async function (postId, triggerEl, ev) {
    if (ev) {
      ev.preventDefault();
      ev.stopPropagation();
    }
    const session = await getSession();
    if (!session) {
      openLoginModal();
      return;
    }
    if (!postId) return;
    if (triggerEl) {
      triggerEl.style.pointerEvents = 'none';
      triggerEl.style.opacity = '0.65';
      triggerEl.setAttribute('aria-busy', 'true');
    }

    var existing = await client
      .from('post_likes')
      .select('post_id')
      .eq('post_id', postId)
      .eq('user_id', session.user.id)
      .maybeSingle();

    if (existing.error && /post_likes|schema cache|relation|does not exist/i.test(String(existing.error.message || ''))) {
      showToast('좋아요 기능을 사용하려면 Supabase 마이그레이션을 적용해 주세요.', true);
      if (triggerEl) {
        triggerEl.style.pointerEvents = '';
        triggerEl.style.opacity = '';
        triggerEl.removeAttribute('aria-busy');
      }
      return;
    }
    if (existing.error && !/0 rows|no rows|PGRST116/i.test(String(existing.error.message || existing.error.code || ''))) {
      showToast('좋아요 상태 확인 오류: ' + String(existing.error.message || 'unknown error'), true);
      if (triggerEl) {
        triggerEl.style.pointerEvents = '';
        triggerEl.style.opacity = '';
        triggerEl.removeAttribute('aria-busy');
      }
      return;
    }

    var error = null;
    if (existing.data) {
      ({ error } = await client
        .from('post_likes')
        .delete()
        .eq('post_id', postId)
        .eq('user_id', session.user.id));
    } else {
      ({ error } = await client
        .from('post_likes')
        .insert({ post_id: postId, user_id: session.user.id }));
    }

    if (error) {
      showToast('좋아요 처리 오류: ' + String(error.message || 'unknown error'), true);
      if (triggerEl) {
        triggerEl.style.pointerEvents = '';
        triggerEl.style.opacity = '';
        triggerEl.removeAttribute('aria-busy');
      }
      return;
    }

    var meta = await fetchPostLikeMeta(postId);
    document.querySelectorAll('[data-like-count-for="' + postId + '"]').forEach(function (el) {
      el.textContent = String(meta.count);
    });
    document.querySelectorAll('[data-like-post-id="' + postId + '"]').forEach(function (el) {
      el.classList.toggle('text-red-300', meta.liked);
      el.classList.toggle('text-white/35', !meta.liked && el.tagName !== 'BUTTON');
      if (el.tagName === 'BUTTON') {
        el.classList.toggle('border-red-300/35', meta.liked);
        el.classList.toggle('bg-red-500/10', meta.liked);
        el.classList.toggle('border-white/15', !meta.liked);
        el.classList.toggle('text-white/55', !meta.liked);
      }
    });
    if (triggerEl) {
      triggerEl.style.pointerEvents = '';
      triggerEl.style.opacity = '';
      triggerEl.removeAttribute('aria-busy');
    }
    return false;
  };

  document.addEventListener('click', function (ev) {
    var likeBtn = ev.target && ev.target.closest ? ev.target.closest('[data-like-post-id]') : null;
    if (likeBtn) {
      ev.preventDefault();
      ev.stopPropagation();
      window.togglePostLike(likeBtn.getAttribute('data-like-post-id'), likeBtn);
      return;
    }

    var btn = ev.target && ev.target.closest ? ev.target.closest('[data-delete-post-id]') : null;
    if (!btn) return;
    ev.preventDefault();
    ev.stopPropagation();
    window.deletePost(btn.getAttribute('data-delete-post-id'), btn);
  }, true);

  window.replyTo = function (commentId, authorName) {
    currentReplyToId = commentId;
    var label = document.getElementById('comment-form-label');
    if (label) label.textContent = '@' + authorName + ' 에게 답글';
    var cancelBtn = document.getElementById('btn-cancel-reply');
    if (cancelBtn) cancelBtn.classList.remove('hidden');
    var input = document.getElementById('comment-input');
    if (input) { input.placeholder = '답글을 입력하세요'; input.focus(); }
  };

  window.cancelReply = function () {
    currentReplyToId = null;
    var label = document.getElementById('comment-form-label');
    if (label) label.textContent = '댓글 작성';
    var cancelBtn = document.getElementById('btn-cancel-reply');
    if (cancelBtn) cancelBtn.classList.add('hidden');
    var input = document.getElementById('comment-input');
    if (input) input.placeholder = '로그인 후 작성할 수 있습니다';
  };

  function renderComment(c, repliesMap, isReply) {
    const name = c.profiles?.display_name || '익명';
    const tag  = c.profiles?.course_tag;
    const replies = repliesMap[c.id] || [];
    const indentClass = isReply ? 'ml-8 mt-2' : 'mt-3';
    const canDelete = !!(currentUserId && c.author_id && c.author_id === currentUserId);
    return `
      <div class="${indentClass}">
        <div class="question-card relative rounded-xl overflow-hidden p-5 md:p-6">
          <div class="glass-top-line"></div>
          <div class="flex items-start gap-3">
            <div class="avatar-glass w-8 h-8 rounded-full flex items-center justify-center flex-shrink-0">
              <span class="text-primary-300 text-xs font-normal">${escapeHtml(firstChar(name))}</span>
            </div>
            <div class="flex-1 min-w-0">
              <div class="flex items-center gap-2 flex-wrap">
                <span class="text-white text-xs">${escapeHtml(name)}</span>
                ${tag ? `<span class="text-white/30 text-[11px]">· ${escapeHtml(tag)}</span>` : ''}
                <span class="text-white/25 text-[11px]">${formatTime(c.created_at)}</span>
              </div>
              <p class="text-white/70 text-sm mt-1.5 leading-relaxed whitespace-pre-wrap">${escapeHtml(c.content)}</p>
              ${
                commentsSupportsParentId
                  ? `<button type="button" onclick="replyTo('${c.id}', '${escapeHtml(name).replace(/'/g,"&#39;")}')"
                class="mt-2 text-white/25 text-[11px] hover:text-white/50 transition-colors">
                ↩ 답글
              </button>`
                  : ''
              }
              ${
                canDelete
                  ? `<button type="button" onclick="deleteComment('${c.id}')"
                class="mt-2 ml-3 text-red-300/70 text-[11px] hover:text-red-200 transition-colors">
                삭제
              </button>`
                  : ''
              }
            </div>
          </div>
        </div>
        ${replies.map(function(r) { return renderComment(r, repliesMap, true); }).join('')}
      </div>`;
  }

  async function loadCommentsIntoModal(postId) {
    const list = document.getElementById('comments-list');
    let rows = null;
    let error = null;

    // migration 미적용 DB(parent_id 없음)도 동작하도록 하위호환 처리
    const withParentRes = await client
      .from('comments')
      .select('id, author_id, content, created_at, parent_id, profiles ( display_name, course_tag )')
      .eq('post_id', postId)
      .order('created_at', { ascending: true });

    rows = withParentRes.data;
    error = withParentRes.error;

    if (error && /parent_id|column/i.test(String(error.message || ''))) {
      commentsSupportsParentId = false;
      const legacyRes = await client
        .from('comments')
        .select('id, author_id, content, created_at, profiles ( display_name, course_tag )')
        .eq('post_id', postId)
        .order('created_at', { ascending: true });
      rows = (legacyRes.data || []).map(function (c) {
        return Object.assign({ parent_id: null }, c);
      });
      error = legacyRes.error;
    } else if (!error) {
      commentsSupportsParentId = true;
    }

    if (error) {
      list.innerHTML = '<p class="text-red-400 text-sm">댓글을 불러오지 못했습니다.</p>';
      showToast('댓글 조회 오류: ' + String(error.message || 'unknown error'), true);
      return;
    }
    if (!rows?.length) {
      list.innerHTML = '<p class="text-white/30 text-xs">아직 댓글이 없습니다.</p>';
      return;
    }

    // top-level / replies 분리
    const topLevel = rows.filter(function(c) { return !c.parent_id; });
    const repliesMap = {};
    rows.filter(function(c) { return !!c.parent_id; }).forEach(function(c) {
      if (!repliesMap[c.parent_id]) repliesMap[c.parent_id] = [];
      repliesMap[c.parent_id].push(c);
    });

    list.innerHTML = topLevel.map(function(c) { return renderComment(c, repliesMap, false); }).join('');
  }

  window.deleteComment = async function (commentId) {
    const session = await getSession();
    if (!session) {
      showToast('로그인이 필요합니다.', true);
      return;
    }
    if (!confirm('이 댓글을 삭제할까요?')) return;
    const { error } = await client
      .from('comments')
      .delete()
      .eq('id', commentId)
      .eq('author_id', session.user.id);
    if (error) {
      showToast('댓글 삭제 오류: ' + String(error.message || 'unknown error'), true);
      return;
    }
    showToast('댓글이 삭제되었습니다.');
    if (currentPostId) await loadCommentsIntoModal(currentPostId);
    await loadPosts();
  };

  document.getElementById('form-new-comment')?.addEventListener('submit', async (ev) => {
    ev.preventDefault();
    const session = await getSession();
    if (!session) { openLoginModal(); return; }
    if (!currentPostId) return;
    const input = document.getElementById('comment-input');
    const content = input.value.trim();
    if (!content) return;
    if (currentReplyToId && commentsSupportsParentId === false) {
      showToast('답글 기능을 사용하려면 comments.parent_id 마이그레이션을 적용해 주세요.', true);
      return;
    }

    const payload = { post_id: currentPostId, author_id: session.user.id, content };
    if (currentReplyToId) payload.parent_id = currentReplyToId;

    let { error } = await client.from('comments').insert(payload);
    // legacy schema(parent_id 없음) fallback
    if (error && /parent_id|column/i.test(String(error.message || ''))) {
      const fallbackPayload = { post_id: currentPostId, author_id: session.user.id, content };
      ({ error } = await client.from('comments').insert(fallbackPayload));
    }
    if (error) {
      showToast('댓글 등록 오류: ' + String(error.message || 'unknown error'), true);
      return;
    }
    input.value = '';
    cancelReply();
    await loadCommentsIntoModal(currentPostId);
    await loadPosts();
  });

  /**
   * 강의 상세 페이지 등에서 특정 course_id 게시글만 컨테이너에 렌더링합니다.
   * @param {string} courseId
   * @param {HTMLElement|null} container
   */
  async function loadCoursePostsIntoContainer(courseId, container) {
    if (!container || !courseId) return;
    container.innerHTML =
      '<p class="text-white/40 text-sm py-6 text-center">게시글을 불러오는 중…</p>';
    var query = client
      .from('posts')
      .select('id, title, content, course_id, created_at, profiles ( display_name, course_tag )')
      .eq('app_slug', APP_SLUG)
      .eq('course_id', courseId)
      .order('created_at', { ascending: false })
      .limit(20);
    var { data: posts, error } = await query;
    if (error && /course_id|column/i.test(String(error.message || ''))) {
      container.innerHTML =
        '<p class="text-white/45 text-sm py-6 text-center">커뮤니티 DB에 강좌 필드가 없어 게시글을 필터할 수 없습니다. SQL 마이그레이션을 적용해 주세요.</p>';
      return;
    }
    if (error) {
      container.innerHTML =
        '<p class="text-white/50 text-sm py-6 text-center">게시글을 불러오지 못했습니다.</p>';
      return;
    }
    if (!posts?.length) {
      container.innerHTML =
        '<p class="text-white/40 text-sm py-6 text-center">이 강의 게시판에 아직 글이 없습니다. 커뮤니티에서 첫 글을 남겨보세요.</p>';
      return;
    }
    container.innerHTML = '';
    posts.forEach(function (p) {
      var preview =
        p.content && p.content.length > 120 ? p.content.slice(0, 120).trim() + '…' : p.content || '';
      var name = p.profiles && p.profiles.display_name ? p.profiles.display_name : '익명';
      var btn = document.createElement('button');
      btn.type = 'button';
      btn.className =
        'question-card relative rounded-2xl overflow-hidden bg-white/[0.02] backdrop-blur-md p-6 w-full text-left';
      btn.addEventListener('click', function () {
        var href = 'community.html?openPost=' + encodeURIComponent(p.id);
        if (courseId) href += '&course=' + encodeURIComponent(courseId);
        location.href = href;
      });
      btn.innerHTML =
        '<div class="glass-top-line"></div>' +
        '<div class="flex items-start gap-3">' +
        '<div class="avatar-glass w-9 h-9 rounded-full flex items-center justify-center flex-shrink-0">' +
        '<span class="text-primary-300 text-sm font-normal">' +
        escapeHtml(firstChar(name)) +
        '</span></div>' +
        '<div class="flex-1 min-w-0">' +
        '<h3 class="text-white text-sm font-light leading-snug mb-1">' +
        escapeHtml(p.title || '') +
        '</h3>' +
        '<p class="text-white/55 text-xs mb-2">' +
        escapeHtml(name) +
        '</p>' +
        '<p class="text-white/60 text-xs leading-relaxed line-clamp-2">' +
        escapeHtml(preview) +
        '</p>' +
        '<p class="text-white/25 text-[11px] mt-3">' +
        escapeHtml(formatTime(p.created_at)) +
        '</p>' +
        '</div></div>';
      container.appendChild(btn);
    });
  }
  window.loadCoursePostsIntoContainer = loadCoursePostsIntoContainer;

  function getReplyCountFromPost(p) {
    var c = p.comments;
    if (Array.isArray(c) && c.length && typeof c[0].count === 'number') return c[0].count;
    return 0;
  }

  function getLikeCountFromPost(p) {
    var likes = p.post_likes;
    if (Array.isArray(likes) && likes.length && typeof likes[0].count === 'number') return likes[0].count;
    return typeof p.like_count === 'number' ? p.like_count : 0;
  }

  async function fetchPostLikeMeta(postId) {
    var meta = { count: 0, liked: false, supported: true };
    if (!postId) return meta;
    var countRes = await client
      .from('post_likes')
      .select('post_id', { count: 'exact', head: true })
      .eq('post_id', postId);
    if (countRes.error) {
      meta.supported = false;
      return meta;
    }
    meta.count = typeof countRes.count === 'number' ? countRes.count : 0;
    var session = await getSession();
    if (!session?.user) return meta;
    var likedRes = await client
      .from('post_likes')
      .select('post_id')
      .eq('post_id', postId)
      .eq('user_id', session.user.id)
      .maybeSingle();
    if (!likedRes.error && likedRes.data) meta.liked = true;
    return meta;
  }

  async function hydratePostLikeState(posts) {
    if (!posts || !posts.length) return posts || [];
    var ids = posts.map(function (p) { return p.id; }).filter(Boolean);
    if (!ids.length) return posts;

    var res = await client
      .from('post_likes')
      .select('post_id, user_id')
      .in('post_id', ids);
    if (res.error) return posts;

    var session = await getSession();
    var currentUserIdForLikes = session?.user?.id || null;
    var likeCounts = {};
    var likedSet = new Set();
    (res.data || []).forEach(function (r) {
      if (!r.post_id) return;
      likeCounts[r.post_id] = (likeCounts[r.post_id] || 0) + 1;
      if (currentUserIdForLikes && r.user_id === currentUserIdForLikes) {
        likedSet.add(r.post_id);
      }
    });

    posts.forEach(function (p) {
      p.like_count = likeCounts[p.id] || getLikeCountFromPost(p);
      p._likedByMe = likedSet.has(p.id);
    });
    return posts;
  }

  function renderPostCardClassic(p, isPreview) {
    var name = p.profiles?.display_name || '익명';
    var tag = p.profiles?.course_tag || '';
    var bodyRaw = p.content || '';
    var bodyText = bodyRaw.length > 280 ? bodyRaw.slice(0, 280).trim() + '…' : bodyRaw;
    var replyCount = getReplyCountFromPost(p);
    var likeCount = getLikeCountFromPost(p);
    var liked = !!p._likedByMe;
    var views = typeof p.view_count === 'number' ? p.view_count : 0;
    var resolved = p.answer_state === 'resolved';
    var postTypeLabel = POST_TYPE_LABELS[p.post_type] || '게시판';
    var typeHtml = '<span class="emboss-badge bg-white/10 text-white/70 text-xs px-2.5 py-0.5 rounded-full">' +
      escapeHtml(postTypeLabel) +
      '</span>';
    var statusHtml = resolved
      ? '<span class="emboss-badge bg-green-500/15 text-green-400 text-xs px-2.5 py-0.5 rounded-full">답변완료</span>'
      : '<span class="emboss-badge bg-amber-500/15 text-amber-300 text-xs px-2.5 py-0.5 rounded-full">답변대기</span>';
    var clickHandler = isPreview
      ? `onclick="location.href='community.html?openPost=${encodeURIComponent(p.id)}'"`
      : `onclick="openPostDetailModal('${p.id}')"`;
    return (
      '<button type="button" ' +
      clickHandler +
      ' class="question-card relative rounded-2xl overflow-hidden bg-white/[0.02] backdrop-blur-md p-8 md:p-10 w-full text-left">' +
      '<div class="glass-top-line"></div>' +
      '<div class="flex items-start gap-4">' +
      '<div class="avatar-glass w-10 h-10 rounded-full flex items-center justify-center flex-shrink-0">' +
      '<span class="text-primary-300 text-sm font-normal">' +
      escapeHtml(firstChar(name)) +
      '</span></div>' +
      '<div class="flex-1 min-w-0">' +
      '<div class="flex items-center gap-2 mb-2">' +
      '<span class="text-white text-sm">' +
      escapeHtml(name) +
      '</span>' +
      (tag
        ? '<span class="text-white/30 text-xs">· ' + escapeHtml(tag) + '</span>'
        : '') +
      '</div>' +
      '<p class="text-white/70 text-sm leading-relaxed">' +
      escapeHtml(bodyText) +
      '</p>' +
      '<div class="mt-4 flex flex-wrap items-center gap-3">' +
      '<span class="text-white/30 text-xs">' +
      escapeHtml(formatTime(p.created_at)) +
      '</span>' +
      typeHtml +
      statusHtml +
      '<span class="text-white/35 text-xs">💬 ' +
      replyCount +
      ' 답변</span>' +
      '<span class="text-white/35 text-xs">👁 ' +
      views +
      ' 조회</span>' +
      '<span role="button" tabindex="0" data-like-post-id="' +
      escapeHtml(p.id) +
      '" onclick="return togglePostLike(\'' +
      escapeHtml(p.id).replace(/'/g, "\\'") +
      '\', this, event)" ' +
      'class="inline-flex items-center gap-1 text-xs transition-colors ' +
      (liked ? 'text-red-300' : 'text-white/35 hover:text-red-300') +
      '">♥ <span data-like-count-for="' +
      escapeHtml(p.id) +
      '">' +
      likeCount +
      '</span> 좋아요</span>' +
      '</div></div></div></button>'
    );
  }

  async function fetchPostList(isPreview, selectedCourse, selectedType) {
    var limit = isPreview ? 4 : 50;
    var selFull =
      'id, title, content, course_id, post_type, created_at, view_count, answer_state, profiles ( display_name, course_tag ), comments(count), post_likes(count)';
    var selNoLikesFull =
      'id, title, content, course_id, post_type, created_at, view_count, answer_state, profiles ( display_name, course_tag ), comments(count)';
    var selCourseFull =
      'id, title, content, course_id, created_at, view_count, answer_state, profiles ( display_name, course_tag ), comments(count)';
    var selMid =
      'id, title, content, course_id, post_type, created_at, profiles ( display_name, course_tag ), comments(count)';
    var selCourseMid =
      'id, title, content, course_id, created_at, profiles ( display_name, course_tag ), comments(count)';
    var selTypeMin = 'id, title, content, course_id, post_type, created_at, profiles ( display_name, course_tag )';
    var selMin = 'id, title, content, course_id, created_at, profiles ( display_name, course_tag )';
    var selLegacy = 'id, title, content, created_at, profiles ( display_name, course_tag )';
    var selBareFull = 'id, title, content, course_id, post_type, created_at, view_count, answer_state, author_id';
    var selBareNoType = 'id, title, content, course_id, created_at, view_count, answer_state, author_id';
    var selBareLegacy = 'id, title, content, created_at, author_id';

    async function runQuery(sel, applyCourseFilter, applyTypeFilter) {
      var q = client
        .from('posts')
        .select(sel)
        .eq('app_slug', APP_SLUG)
        .order('created_at', { ascending: false })
        .limit(limit);
      if (applyCourseFilter && selectedCourse) q = q.eq('course_id', selectedCourse);
      if (applyTypeFilter && selectedType) q = q.eq('post_type', selectedType);
      return await q;
    }

    function filterLegacyTypeRows(data) {
      if (!selectedType) return data || [];
      var label = POST_TYPE_LABELS[selectedType];
      if (!label) return data || [];
      var prefix = '[' + label + ']';
      return (data || []).filter(function (p) {
        return String(p.title || '').trim().indexOf(prefix) === 0;
      });
    }

    function patchRows(data, flags) {
      return (data || []).map(function (p) {
        var o = Object.assign({}, p);
        if (flags.fillCourse) o.course_id = o.course_id == null ? null : o.course_id;
        if (flags.fillType) o.post_type = o.post_type == null ? null : o.post_type;
        if (flags.fillViews) {
          if (typeof o.view_count !== 'number') o.view_count = 0;
          if (!o.answer_state) o.answer_state = 'open';
        }
        if (flags.fillComments) {
          if (!Array.isArray(o.comments) || !o.comments.length) o.comments = [{ count: 0 }];
        }
        return o;
      });
    }

    var res = await runQuery(selFull, true, true);
    if (!res.error) {
      res.data = patchRows(res.data, { fillComments: true, fillViews: false, fillCourse: false });
      res.data = await hydratePostLikeState(res.data);
      return res;
    }
    var err0 = String(res.error.message || '');

    // post_likes 임베드 관계가 Supabase 스키마 캐시에 늦게 반영되어도 게시글 목록은 먼저 표시한다.
    var noLikesRes = await runQuery(selNoLikesFull, true, true);
    if (!noLikesRes.error) {
      noLikesRes.data = patchRows(noLikesRes.data, { fillComments: true, fillViews: false, fillCourse: false });
      noLikesRes.data = await hydratePostLikeState(noLikesRes.data);
      return noLikesRes;
    }
    err0 = String(noLikesRes.error.message || err0);

    if (/post_type|column/i.test(err0)) {
      res = await runQuery(selCourseFull, true, false);
      if (!res.error) {
        res.data = patchRows(res.data, { fillComments: true, fillViews: false, fillCourse: false, fillType: true });
        res.data = await hydratePostLikeState(res.data);
        res.data = filterLegacyTypeRows(res.data);
        return res;
      }
      err0 = String(res.error.message || '');
    }

    if (selectedCourse && /course_id|column/i.test(err0)) {
      return { data: [], error: null };
    }

    res = await runQuery(selMid, true, true);
    if (!res.error) {
        res.data = patchRows(res.data, { fillComments: true, fillViews: true, fillCourse: false });
        res.data = await hydratePostLikeState(res.data);
      return res;
    }

    if (/post_type|column/i.test(String(res.error.message || ''))) {
      res = await runQuery(selCourseMid, true, false);
      if (!res.error) {
        res.data = patchRows(res.data, { fillComments: true, fillViews: true, fillCourse: false, fillType: true });
        res.data = await hydratePostLikeState(res.data);
        res.data = filterLegacyTypeRows(res.data);
        return res;
      }
    }

    res = await runQuery(selTypeMin, true, true);
    if (!res.error) {
      res.data = patchRows(res.data, { fillComments: true, fillViews: true, fillCourse: false });
      res.data = await hydratePostLikeState(res.data);
      return res;
    }

    res = await runQuery(selMin, true, false);
    if (!res.error) {
      res.data = patchRows(res.data, { fillComments: true, fillViews: true, fillCourse: false, fillType: true });
      res.data = await hydratePostLikeState(res.data);
      res.data = filterLegacyTypeRows(res.data);
      return res;
    }

    res = await runQuery(selBareFull, true, true);
    if (!res.error) {
      res.data = patchRows(res.data, { fillComments: true, fillViews: false, fillCourse: false });
      res.data = await hydratePostLikeState(res.data);
      return res;
    }

    res = await runQuery(selBareNoType, true, false);
    if (!res.error) {
      res.data = patchRows(res.data, { fillComments: true, fillViews: false, fillCourse: false, fillType: true });
      res.data = filterLegacyTypeRows(res.data);
      res.data = await hydratePostLikeState(res.data);
      return res;
    }

    if (selectedCourse) {
      return { data: [], error: null };
    }

    res = await runQuery(selLegacy, false, false);
    if (res.error) {
      res = await runQuery(selBareLegacy, false, false);
      if (res.error) return res;
    }
    res.data = (res.data || []).map(function (p) {
      var o = Object.assign({ course_id: null, post_type: null, view_count: 0, answer_state: 'open', comments: [{ count: 0 }] }, p);
      return o;
    });
    res.data = filterLegacyTypeRows(res.data);
    res.data = await hydratePostLikeState(res.data);
    return res;
  }

  async function fetchPostListBareFallback(isPreview) {
    var limit = isPreview ? 4 : 50;
    var res = await client
      .from('posts')
      .select('id, title, content, created_at, author_id')
      .eq('app_slug', APP_SLUG)
      .order('created_at', { ascending: false })
      .limit(limit);
    if (res.error) return res;
    res.data = (res.data || []).map(function (p) {
      return Object.assign(
        { course_id: null, post_type: null, view_count: 0, answer_state: 'open', comments: [{ count: 0 }] },
        p
      );
    });
    res.data = await hydratePostLikeState(res.data);
    return res;
  }

  const PREVIEW_FALLBACK_POSTS = [
    { char: '김', name: '김서연', tag: 'React 심화반', body: 'useEffect 내부에서 비동기 함수를 직접 호출하면 안 되는 이유가 정확히 무엇인가요? cleanup 함수와 관련이 있나요?', time: '3분 전', resolved: true, replies: 7, views: 125 },
    { char: '박', name: '박준형', tag: 'Python 데이터분석', body: 'Pandas에서 groupby 후 apply와 transform의 차이가 헷갈립니다. 실무에서는 어떤 상황에 어떤 걸 사용하나요?', time: '12분 전', resolved: false, replies: 3, views: 88 },
    { char: '이', name: '이하늘', tag: 'UX/UI 디자인', body: '디자인 시스템을 처음 구축할 때 토큰 구조는 어디서부터 시작하는 게 좋을까요? 컬러부터? 타이포부터?', time: '25분 전', resolved: true, replies: 5, views: 140 },
    { char: '최', name: '최민수', tag: 'Node.js 백엔드', body: 'Express에서 미들웨어 에러 핸들링할 때 next(err)로 넘기는 패턴이 있는데, 프로덕션에서도 이 방식으로 충분한가요?', time: '31분 전', resolved: false, replies: 1, views: 63 },
  ];

  function renderPreviewFallback(container) {
    container.innerHTML = PREVIEW_FALLBACK_POSTS.map(function (p) {
      var statusHtml = p.resolved
        ? '<span class="emboss-badge bg-green-500/15 text-green-400 text-xs px-2.5 py-0.5 rounded-full">답변완료</span>'
        : '<span class="emboss-badge bg-amber-500/15 text-amber-300 text-xs px-2.5 py-0.5 rounded-full">답변대기</span>';
      return (
        '<button type="button" onclick="location.href=\'community.html\'" ' +
        'class="question-card relative rounded-2xl overflow-hidden bg-white/[0.02] backdrop-blur-md p-8 md:p-10 w-full text-left">' +
        '<div class="glass-top-line"></div>' +
        '<div class="flex items-start gap-4">' +
        '<div class="avatar-glass w-10 h-10 rounded-full flex items-center justify-center flex-shrink-0">' +
        '<span class="text-primary-300 text-sm font-normal">' +
        p.char +
        '</span></div>' +
        '<div class="flex-1 min-w-0">' +
        '<div class="flex items-center gap-2 mb-2">' +
        '<span class="text-white text-sm">' +
        escapeHtml(p.name) +
        '</span>' +
        '<span class="text-white/30 text-xs">· ' +
        escapeHtml(p.tag) +
        '</span></div>' +
        '<p class="text-white/70 text-sm leading-relaxed">' +
        escapeHtml(p.body) +
        '</p>' +
        '<div class="mt-4 flex flex-wrap items-center gap-3">' +
        '<span class="text-white/30 text-xs">' +
        p.time +
        '</span>' +
        statusHtml +
        '<span class="text-white/35 text-xs">💬 ' +
        p.replies +
        ' 답변</span>' +
        '<span class="text-white/35 text-xs">👁 ' +
        p.views +
        ' 조회</span>' +
        '</div></div></div></button>'
      );
    }).join('');
  }

  async function loadPosts() {
    const isPreview = !!window.__communityPreviewMode;
    const containerId = isPreview ? 'posts-preview-container' : 'posts-container';
    const container = document.getElementById(containerId);
    if (!container) return;

    var filterEl = document.getElementById('community-course-filter');
    var selectedCourse = filterEl ? filterEl.value : '';
    var typeFilterEl = document.getElementById('community-type-filter');
    var selectedType = typeFilterEl ? typeFilterEl.value : '';

    var res = await fetchPostList(isPreview, selectedCourse, selectedType);
    var posts = res.data;
    var error = res.error;

    if (error && !selectedCourse && !selectedType) {
      var bareRes = await fetchPostListBareFallback(isPreview);
      if (!bareRes.error) {
        posts = bareRes.data;
        error = null;
      }
    }

    if (error) {
      if (isPreview) {
        renderPreviewFallback(container);
        return;
      }
      container.innerHTML = `<p class="text-white/50 text-sm">게시글을 불러오지 못했습니다. SQL 스키마를 적용했는지 확인하세요.</p>`;
      return;
    }

    if (!posts?.length) {
      if (isPreview) {
        renderPreviewFallback(container);
        return;
      }
      container.innerHTML =
        '<p class="text-white/40 text-sm text-center py-8">아직 게시글이 없습니다. 로그인 후 첫 글을 남겨보세요.</p>';
      return;
    }

    container.innerHTML = posts.map(function (p) {
      return renderPostCardClassic(p, isPreview);
    }).join('');
  }

  client.auth.onAuthStateChange(async () => {
    await updateNav();
    const s = await getSession();
    if (s?.user) await ensureAppSlugs();
    await loadPosts();
  });

  document.addEventListener('DOMContentLoaded', async () => {
    await loadCoursesFromDb();
    await updateNav();
    const s = await getSession();
    if (s?.user) await ensureAppSlugs();
    await loadPosts();
    var courseFilter = document.getElementById('community-course-filter');
    if (courseFilter) {
      courseFilter.addEventListener('change', async function () {
        await loadPosts();
      });
    }
    var typeFilter = document.getElementById('community-type-filter');
    if (typeFilter) {
      typeFilter.addEventListener('change', async function () {
        await loadPosts();
      });
    }

    var _openPost = new URLSearchParams(location.search).get('openPost');
    if (_openPost && document.getElementById('postDetailModal')) {
      await openPostDetailModal(_openPost);
    }
  });

  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
      closeLoginModal({ type: 'keydown' });
      closeProfileModal();
      closePostEditorModal();
      closePostDetailModal();
    }
  });
})();
