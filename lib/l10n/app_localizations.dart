import 'dart:ui';

/// Simple localization system supporting 10 languages.
/// Falls back to English for unsupported languages.
class AppL10n {
  static String _langCode = 'en';

  /// Initialize from device locale
  static void init() {
    _langCode = PlatformDispatcher.instance.locale.languageCode;
    // Map Chinese variants
    final full = PlatformDispatcher.instance.locale.toString();
    if (_langCode == 'zh') {
      _langCode = full.contains('Hant') || full.contains('TW') || full.contains('HK')
          ? 'zh_Hant'
          : 'zh_Hans';
    }
    // Map Portuguese variants
    if (_langCode == 'pt') {
      _langCode = 'pt';
    }
    if (!_translations.containsKey(_langCode)) {
      _langCode = 'en';
    }
  }

  /// Force a specific language (for screenshots)
  static void setLang(String code) {
    if (_translations.containsKey(code)) {
      _langCode = code;
    }
  }

  static String get langCode => _langCode;
  static bool get isJapanese => _langCode == 'ja';

  /// Get translated string by key
  static String t(String key) {
    return _translations[_langCode]?[key]
        ?? _translations['en']?[key]
        ?? key;
  }

  /// Weekday short labels (Mon=0 .. Sun=6)
  static List<String> get weekdayLabels {
    return _weekdays[_langCode] ?? _weekdays['en']!;
  }

  /// Timer preset labels
  static List<String> get presetLabels {
    return _presets[_langCode] ?? _presets['en']!;
  }

  /// Noodle firmness stages (top bar)
  static List<String> get firmnessStages {
    return [t('firm'), t('slightly_firm'), t('almost'), t('slightly_soft'), t('soft')];
  }

  /// Ramen categories
  static List<String> get ramenCategories {
    return [t('cat_all'), t('cat_shoyu'), t('cat_miso'), t('cat_shio'), t('cat_tonkotsu'), t('cat_tsukemen'), t('cat_other')];
  }

  /// Monthly label (e.g., "1月" or "Jan")
  static String monthLabel(int month) {
    final months = _months[_langCode] ?? _months['en']!;
    return months[month - 1];
  }

  /// Hourly label
  static String hourLabel(int hour) {
    if (_langCode == 'ja') return '$hour時';
    if (_langCode == 'ko') return '$hour시';
    if (_langCode == 'zh_Hans' || _langCode == 'zh_Hant') return '$hour时';
    if (_langCode == 'th') return '$hourน.';
    if (_langCode == 'vi') return '${hour}h';
    return '${hour}h';
  }

  /// Cup counter (e.g., "杯" / "cups")
  static String cups(int count) {
    final unit = t('cups_unit');
    if (_langCode == 'ja' || _langCode == 'ko' || _langCode == 'zh_Hans' || _langCode == 'zh_Hant' || _langCode == 'th' || _langCode == 'vi') {
      return unit;
    }
    return count == 1 ? t('cups_unit_singular') : unit;
  }

  // === Preset labels ===
  static final Map<String, List<String>> _presets = {
    'ja': ['3分', '4分', '5分'],
    'en': ['3 min', '4 min', '5 min'],
    'ko': ['3분', '4분', '5분'],
    'zh_Hans': ['3分钟', '4分钟', '5分钟'],
    'zh_Hant': ['3分鐘', '4分鐘', '5分鐘'],
    'id': ['3 mnt', '4 mnt', '5 mnt'],
    'vi': ['3 ph', '4 ph', '5 ph'],
    'th': ['3 นาที', '4 นาที', '5 นาที'],
    'pt': ['3 min', '4 min', '5 min'],
    'es': ['3 min', '4 min', '5 min'],
  };

  // === Weekday labels ===
  static final Map<String, List<String>> _weekdays = {
    'ja': ['月', '火', '水', '木', '金', '土', '日'],
    'en': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    'ko': ['월', '화', '수', '목', '금', '토', '일'],
    'zh_Hans': ['一', '二', '三', '四', '五', '六', '日'],
    'zh_Hant': ['一', '二', '三', '四', '五', '六', '日'],
    'id': ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
    'vi': ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'],
    'th': ['จ', 'อ', 'พ', 'พฤ', 'ศ', 'ส', 'อา'],
    'pt': ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'],
    'es': ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'],
  };

  // === Month labels ===
  static final Map<String, List<String>> _months = {
    'ja': ['1月', '2月', '3月', '4月', '5月', '6月', '7月', '8月', '9月', '10月', '11月', '12月'],
    'en': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    'ko': ['1월', '2월', '3월', '4월', '5월', '6월', '7월', '8월', '9월', '10월', '11월', '12월'],
    'zh_Hans': ['1月', '2月', '3月', '4月', '5月', '6月', '7月', '8月', '9月', '10月', '11月', '12月'],
    'zh_Hant': ['1月', '2月', '3月', '4月', '5月', '6月', '7月', '8月', '9月', '10月', '11月', '12月'],
    'id': ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'],
    'vi': ['Th1', 'Th2', 'Th3', 'Th4', 'Th5', 'Th6', 'Th7', 'Th8', 'Th9', 'Th10', 'Th11', 'Th12'],
    'th': ['ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.', 'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.'],
    'pt': ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'],
    'es': ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'],
  };

  // === All translations ===
  static final Map<String, Map<String, String>> _translations = {
    // ======== Japanese ========
    'ja': {
      'app_title': 'カップ麺タイマー',
      'splash_main': 'ズルっといこう。',
      'splash_sub': "LET'S SLURP!",
      'tab_timer': 'タイマー',
      'tab_analytics': '分析',
      'tab_encyclopedia': '図鑑',
      'tab_settings': '設定',
      'start': 'スタート',
      'noodle_name': 'カップ麺',
      // Firmness
      'firm': '硬め',
      'slightly_firm': 'やや硬め',
      'almost': 'もうすぐ',
      'ready': '出来上がり',
      'slightly_soft': 'やや柔らかめ',
      'soft': '柔らかめ',
      // Analytics
      'analytics_title': '分析',
      'weekly_slurp': '今週のカップ麺',
      'cups_unit': '杯',
      'cups_unit_singular': '杯',
      'weekly_stats': '週間カップ麺統計',
      'hourly_stats': '時間別カップ麺統計',
      'monthly_stats': '月別カップ麺統計',
      'yearly_stats': '年間カップ麺統計',
      // Encyclopedia
      'encyclopedia_title': 'ご褒美ラーメン図鑑',
      'no_entries': 'まだ登録がありません',
      'add_ramen': '新しいラーメンを追加',
      'shop_name_hint': '店舗名',
      'comment_hint': 'コメント（任意）',
      'save': '保存',
      'cat_all': 'すべて',
      'cat_shoyu': '醤油',
      'cat_miso': '味噌',
      'cat_shio': '塩',
      'cat_tonkotsu': '豚骨',
      'cat_tsukemen': 'つけ麺',
      'cat_other': 'その他',
      // Settings
      'settings_title': '設定',
      'other': 'その他',
      'about': 'アプリについて',
      'terms': '利用規約',
      'privacy': 'プライバシーポリシー',
      // Date
      'date_format': '{y}年{m}月{d}日',
    },

    // ======== English ========
    'en': {
      'app_title': 'Noodle Timer',
      'splash_main': "Let's Slurp!",
      'splash_sub': "CUP NOODLE TIMER",
      'tab_timer': 'Timer',
      'tab_analytics': 'Stats',
      'tab_encyclopedia': 'Book',
      'tab_settings': 'Settings',
      'start': 'Start',
      'noodle_name': 'Cup Noodle',
      'firm': 'Firm',
      'slightly_firm': 'Sl. Firm',
      'almost': 'Almost',
      'ready': 'Ready!',
      'slightly_soft': 'Sl. Soft',
      'soft': 'Soft',
      'analytics_title': 'Stats',
      'weekly_slurp': 'This Week',
      'cups_unit': 'cups',
      'cups_unit_singular': 'cup',
      'weekly_stats': 'Weekly Stats',
      'hourly_stats': 'Hourly Stats',
      'monthly_stats': 'Monthly Stats',
      'yearly_stats': 'Yearly Stats',
      'encyclopedia_title': 'Ramen Book',
      'no_entries': 'No entries yet',
      'add_ramen': 'Add New Ramen',
      'shop_name_hint': 'Shop name',
      'comment_hint': 'Comment (optional)',
      'save': 'Save',
      'cat_all': 'All',
      'cat_shoyu': 'Soy Sauce',
      'cat_miso': 'Miso',
      'cat_shio': 'Salt',
      'cat_tonkotsu': 'Tonkotsu',
      'cat_tsukemen': 'Tsukemen',
      'cat_other': 'Other',
      'settings_title': 'Settings',
      'other': 'Other',
      'about': 'About',
      'terms': 'Terms of Service',
      'privacy': 'Privacy Policy',
      'date_format': '{m}/{d}/{y}',
    },

    // ======== Korean ========
    'ko': {
      'app_title': '컵라면 타이머',
      'splash_main': '후루룩 먹자!',
      'splash_sub': "LET'S SLURP!",
      'tab_timer': '타이머',
      'tab_analytics': '분석',
      'tab_encyclopedia': '도감',
      'tab_settings': '설정',
      'start': '시작',
      'noodle_name': '컵라면',
      'firm': '딱딱함',
      'slightly_firm': '약간 딱딱',
      'almost': '거의 완성',
      'ready': '완성!',
      'slightly_soft': '약간 부드러움',
      'soft': '부드러움',
      'analytics_title': '분석',
      'weekly_slurp': '이번 주 후루룩',
      'cups_unit': '개',
      'cups_unit_singular': '개',
      'weekly_stats': '주간 통계',
      'hourly_stats': '시간대별 통계',
      'monthly_stats': '월별 통계',
      'yearly_stats': '연간 통계',
      'encyclopedia_title': '라면 도감',
      'no_entries': '아직 등록이 없습니다',
      'add_ramen': '새 라면 추가',
      'shop_name_hint': '가게 이름',
      'comment_hint': '코멘트 (선택)',
      'save': '저장',
      'cat_all': '전체',
      'cat_shoyu': '간장',
      'cat_miso': '된장',
      'cat_shio': '소금',
      'cat_tonkotsu': '돈코츠',
      'cat_tsukemen': '츠케멘',
      'cat_other': '기타',
      'settings_title': '설정',
      'other': '기타',
      'about': '앱 정보',
      'terms': '이용약관',
      'privacy': '개인정보처리방침',
      'date_format': '{y}년 {m}월 {d}일',
    },

    // ======== Chinese Simplified ========
    'zh_Hans': {
      'app_title': '泡面计时器',
      'splash_main': '嗦一口吧！',
      'splash_sub': "LET'S SLURP!",
      'tab_timer': '计时器',
      'tab_analytics': '统计',
      'tab_encyclopedia': '图鉴',
      'tab_settings': '设置',
      'start': '开始',
      'noodle_name': '泡面',
      'firm': '偏硬',
      'slightly_firm': '稍硬',
      'almost': '快好了',
      'ready': '完成！',
      'slightly_soft': '稍软',
      'soft': '偏软',
      'analytics_title': '统计',
      'weekly_slurp': '本周嗦面',
      'cups_unit': '碗',
      'cups_unit_singular': '碗',
      'weekly_stats': '周统计',
      'hourly_stats': '时段统计',
      'monthly_stats': '月统计',
      'yearly_stats': '年统计',
      'encyclopedia_title': '拉面图鉴',
      'no_entries': '暂无记录',
      'add_ramen': '添加新拉面',
      'shop_name_hint': '店铺名',
      'comment_hint': '备注（选填）',
      'save': '保存',
      'cat_all': '全部',
      'cat_shoyu': '酱油',
      'cat_miso': '味噌',
      'cat_shio': '盐味',
      'cat_tonkotsu': '豚骨',
      'cat_tsukemen': '蘸面',
      'cat_other': '其他',
      'settings_title': '设置',
      'other': '其他',
      'about': '关于',
      'terms': '使用条款',
      'privacy': '隐私政策',
      'date_format': '{y}年{m}月{d}日',
    },

    // ======== Chinese Traditional ========
    'zh_Hant': {
      'app_title': '泡麵計時器',
      'splash_main': '吸一口吧！',
      'splash_sub': "LET'S SLURP!",
      'tab_timer': '計時器',
      'tab_analytics': '統計',
      'tab_encyclopedia': '圖鑑',
      'tab_settings': '設定',
      'start': '開始',
      'noodle_name': '泡麵',
      'firm': '偏硬',
      'slightly_firm': '稍硬',
      'almost': '快好了',
      'ready': '完成！',
      'slightly_soft': '稍軟',
      'soft': '偏軟',
      'analytics_title': '統計',
      'weekly_slurp': '本週吸麵',
      'cups_unit': '碗',
      'cups_unit_singular': '碗',
      'weekly_stats': '週統計',
      'hourly_stats': '時段統計',
      'monthly_stats': '月統計',
      'yearly_stats': '年統計',
      'encyclopedia_title': '拉麵圖鑑',
      'no_entries': '尚無記錄',
      'add_ramen': '新增拉麵',
      'shop_name_hint': '店鋪名',
      'comment_hint': '備註（選填）',
      'save': '儲存',
      'cat_all': '全部',
      'cat_shoyu': '醬油',
      'cat_miso': '味噌',
      'cat_shio': '鹽味',
      'cat_tonkotsu': '豚骨',
      'cat_tsukemen': '沾麵',
      'cat_other': '其他',
      'settings_title': '設定',
      'other': '其他',
      'about': '關於',
      'terms': '使用條款',
      'privacy': '隱私權政策',
      'date_format': '{y}年{m}月{d}日',
    },

    // ======== Indonesian ========
    'id': {
      'app_title': 'Timer Mie Instan',
      'splash_main': 'Slurp yuk!',
      'splash_sub': "LET'S SLURP!",
      'tab_timer': 'Timer',
      'tab_analytics': 'Statistik',
      'tab_encyclopedia': 'Koleksi',
      'tab_settings': 'Pengaturan',
      'start': 'Mulai',
      'noodle_name': 'Mie Instan',
      'firm': 'Keras',
      'slightly_firm': 'Agak Keras',
      'almost': 'Hampir',
      'ready': 'Siap!',
      'slightly_soft': 'Agak Lunak',
      'soft': 'Lunak',
      'analytics_title': 'Statistik',
      'weekly_slurp': 'Minggu Ini',
      'cups_unit': 'porsi',
      'cups_unit_singular': 'porsi',
      'weekly_stats': 'Statistik Mingguan',
      'hourly_stats': 'Statistik Per Jam',
      'monthly_stats': 'Statistik Bulanan',
      'yearly_stats': 'Statistik Tahunan',
      'encyclopedia_title': 'Koleksi Ramen',
      'no_entries': 'Belum ada data',
      'add_ramen': 'Tambah Ramen Baru',
      'shop_name_hint': 'Nama toko',
      'comment_hint': 'Komentar (opsional)',
      'save': 'Simpan',
      'cat_all': 'Semua',
      'cat_shoyu': 'Kecap',
      'cat_miso': 'Miso',
      'cat_shio': 'Garam',
      'cat_tonkotsu': 'Tonkotsu',
      'cat_tsukemen': 'Tsukemen',
      'cat_other': 'Lainnya',
      'settings_title': 'Pengaturan',
      'other': 'Lainnya',
      'about': 'Tentang',
      'terms': 'Ketentuan Layanan',
      'privacy': 'Kebijakan Privasi',
      'date_format': '{d}/{m}/{y}',
    },

    // ======== Vietnamese ========
    'vi': {
      'app_title': 'Hẹn Giờ Mì',
      'splash_main': 'Xì xụp nào!',
      'splash_sub': "LET'S SLURP!",
      'tab_timer': 'Hẹn giờ',
      'tab_analytics': 'Thống kê',
      'tab_encyclopedia': 'Bộ sưu tập',
      'tab_settings': 'Cài đặt',
      'start': 'Bắt đầu',
      'noodle_name': 'Mì ăn liền',
      'firm': 'Cứng',
      'slightly_firm': 'Hơi cứng',
      'almost': 'Sắp xong',
      'ready': 'Xong!',
      'slightly_soft': 'Hơi mềm',
      'soft': 'Mềm',
      'analytics_title': 'Thống kê',
      'weekly_slurp': 'Tuần này',
      'cups_unit': 'gói',
      'cups_unit_singular': 'gói',
      'weekly_stats': 'Thống kê tuần',
      'hourly_stats': 'Thống kê theo giờ',
      'monthly_stats': 'Thống kê tháng',
      'yearly_stats': 'Thống kê năm',
      'encyclopedia_title': 'Bộ sưu tập Ramen',
      'no_entries': 'Chưa có dữ liệu',
      'add_ramen': 'Thêm Ramen mới',
      'shop_name_hint': 'Tên quán',
      'comment_hint': 'Bình luận (tùy chọn)',
      'save': 'Lưu',
      'cat_all': 'Tất cả',
      'cat_shoyu': 'Xì dầu',
      'cat_miso': 'Miso',
      'cat_shio': 'Muối',
      'cat_tonkotsu': 'Tonkotsu',
      'cat_tsukemen': 'Tsukemen',
      'cat_other': 'Khác',
      'settings_title': 'Cài đặt',
      'other': 'Khác',
      'about': 'Giới thiệu',
      'terms': 'Điều khoản',
      'privacy': 'Chính sách bảo mật',
      'date_format': '{d}/{m}/{y}',
    },

    // ======== Thai ========
    'th': {
      'app_title': 'จับเวลาบะหมี่',
      'splash_main': 'ซดกันเถอะ!',
      'splash_sub': "LET'S SLURP!",
      'tab_timer': 'จับเวลา',
      'tab_analytics': 'สถิติ',
      'tab_encyclopedia': 'สะสม',
      'tab_settings': 'ตั้งค่า',
      'start': 'เริ่ม',
      'noodle_name': 'บะหมี่กึ่งสำเร็จรูป',
      'firm': 'แข็ง',
      'slightly_firm': 'ค่อนข้างแข็ง',
      'almost': 'เกือบแล้ว',
      'ready': 'พร้อม!',
      'slightly_soft': 'ค่อนข้างนุ่ม',
      'soft': 'นุ่ม',
      'analytics_title': 'สถิติ',
      'weekly_slurp': 'สัปดาห์นี้',
      'cups_unit': 'ถ้วย',
      'cups_unit_singular': 'ถ้วย',
      'weekly_stats': 'สถิติรายสัปดาห์',
      'hourly_stats': 'สถิติรายชั่วโมง',
      'monthly_stats': 'สถิติรายเดือน',
      'yearly_stats': 'สถิติรายปี',
      'encyclopedia_title': 'สะสมราเมน',
      'no_entries': 'ยังไม่มีข้อมูล',
      'add_ramen': 'เพิ่มราเมนใหม่',
      'shop_name_hint': 'ชื่อร้าน',
      'comment_hint': 'ความคิดเห็น (ไม่บังคับ)',
      'save': 'บันทึก',
      'cat_all': 'ทั้งหมด',
      'cat_shoyu': 'โชยุ',
      'cat_miso': 'มิโซะ',
      'cat_shio': 'เกลือ',
      'cat_tonkotsu': 'ทงคตสึ',
      'cat_tsukemen': 'สึเคะเมน',
      'cat_other': 'อื่นๆ',
      'settings_title': 'ตั้งค่า',
      'other': 'อื่นๆ',
      'about': 'เกี่ยวกับ',
      'terms': 'ข้อกำหนดการใช้งาน',
      'privacy': 'นโยบายความเป็นส่วนตัว',
      'date_format': '{d}/{m}/{y}',
    },

    // ======== Portuguese (Brazil) ========
    'pt': {
      'app_title': 'Timer de Miojo',
      'splash_main': 'Vamos slurpar!',
      'splash_sub': "LET'S SLURP!",
      'tab_timer': 'Timer',
      'tab_analytics': 'Estatísticas',
      'tab_encyclopedia': 'Coleção',
      'tab_settings': 'Ajustes',
      'start': 'Iniciar',
      'noodle_name': 'Miojo',
      'firm': 'Duro',
      'slightly_firm': 'Meio duro',
      'almost': 'Quase',
      'ready': 'Pronto!',
      'slightly_soft': 'Meio mole',
      'soft': 'Mole',
      'analytics_title': 'Estatísticas',
      'weekly_slurp': 'Esta semana',
      'cups_unit': 'porções',
      'cups_unit_singular': 'porção',
      'weekly_stats': 'Estatísticas Semanais',
      'hourly_stats': 'Estatísticas por Hora',
      'monthly_stats': 'Estatísticas Mensais',
      'yearly_stats': 'Estatísticas Anuais',
      'encyclopedia_title': 'Coleção de Ramen',
      'no_entries': 'Nenhum registro',
      'add_ramen': 'Adicionar Novo Ramen',
      'shop_name_hint': 'Nome da loja',
      'comment_hint': 'Comentário (opcional)',
      'save': 'Salvar',
      'cat_all': 'Todos',
      'cat_shoyu': 'Shoyu',
      'cat_miso': 'Missô',
      'cat_shio': 'Sal',
      'cat_tonkotsu': 'Tonkotsu',
      'cat_tsukemen': 'Tsukemen',
      'cat_other': 'Outro',
      'settings_title': 'Ajustes',
      'other': 'Outros',
      'about': 'Sobre',
      'terms': 'Termos de Uso',
      'privacy': 'Política de Privacidade',
      'date_format': '{d}/{m}/{y}',
    },

    // ======== Spanish ========
    'es': {
      'app_title': 'Timer de Fideos',
      'splash_main': '¡A sorber!',
      'splash_sub': "LET'S SLURP!",
      'tab_timer': 'Timer',
      'tab_analytics': 'Estadísticas',
      'tab_encyclopedia': 'Colección',
      'tab_settings': 'Ajustes',
      'start': 'Iniciar',
      'noodle_name': 'Fideos instantáneos',
      'firm': 'Duro',
      'slightly_firm': 'Algo duro',
      'almost': 'Casi',
      'ready': '¡Listo!',
      'slightly_soft': 'Algo suave',
      'soft': 'Suave',
      'analytics_title': 'Estadísticas',
      'weekly_slurp': 'Esta semana',
      'cups_unit': 'porciones',
      'cups_unit_singular': 'porción',
      'weekly_stats': 'Estadísticas Semanales',
      'hourly_stats': 'Estadísticas por Hora',
      'monthly_stats': 'Estadísticas Mensuales',
      'yearly_stats': 'Estadísticas Anuales',
      'encyclopedia_title': 'Colección de Ramen',
      'no_entries': 'Sin registros',
      'add_ramen': 'Agregar Nuevo Ramen',
      'shop_name_hint': 'Nombre de la tienda',
      'comment_hint': 'Comentario (opcional)',
      'save': 'Guardar',
      'cat_all': 'Todos',
      'cat_shoyu': 'Soja',
      'cat_miso': 'Miso',
      'cat_shio': 'Sal',
      'cat_tonkotsu': 'Tonkotsu',
      'cat_tsukemen': 'Tsukemen',
      'cat_other': 'Otro',
      'settings_title': 'Ajustes',
      'other': 'Otros',
      'about': 'Acerca de',
      'terms': 'Términos de Servicio',
      'privacy': 'Política de Privacidad',
      'date_format': '{d}/{m}/{y}',
    },
  };
}
