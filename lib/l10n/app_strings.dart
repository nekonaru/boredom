import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/mission.dart';
import '../providers/language_provider.dart';
import '../services/history_filter.dart';

/// Hand-written EN/ID string table (English is the source of truth).
///
/// This mirrors the Swara pattern (English default, Bahasa Indonesia
/// optional, persisted language choice) but without flutter_gen codegen or
/// the intl package, so the APK stays small. To add a new user-facing
/// string: add an EN/ID pair here, then use it via `context.str`.
class AppStrings {
  final String code;
  const AppStrings(this.code);

  bool get isId => code == 'id';

  String _pick(String en, String id) => isId ? id : en;

  // Navigation
  String get navHome => _pick('Home', 'Beranda');
  String get navMissions => _pick('Missions', 'Misi');
  String get navStats => _pick('Stats', 'Statistik');
  String get navAchievements => _pick('Achievements', 'Pencapaian');
  String get navProfile => _pick('Profile', 'Profil');
  String get navCollection => _pick('Collection', 'Koleksi');
  String get collectionTitle => _pick('Your collection', 'Koleksi kamu');
  String get collectionDesc => _pick(
    'Every pack, deck, bingo line and reflection in one place.',
    'Semua pack, deck, baris bingo, dan renungan dalam satu tempat.',
  );
  String get showCollectionTabTitle =>
      _pick('Show collection tab', 'Tampilkan tab koleksi');
  String get showCollectionTabDesc => _pick(
    'Add a sixth tab for packs, decks, bingo and reflections.',
    'Tambahkan tab keenam untuk pack, deck, bingo, dan renungan.',
  );
  String get quickLinksTitle => _pick('Quick links', 'Tautan cepat');
  String get quickLinksDesc => _pick(
    'Jump straight to a section with an internal link.',
    'Langsung menuju bagian lewat tautan internal.',
  );
  String get noDecksYet => _pick('No decks yet', 'Belum ada deck');

  // Home
  String get brand => _pick('B O R E D O M', 'B O R E D O M');
  String get headline => _pick('YOU ARE BORED.', 'KAMU LAGI BOSAN.');
  String get subhead => _pick('So... what now?', 'Jadi... mau ngapain?');
  String streak(int days) => isId ? 'STREAK $days HARI' : '$days DAY STREAK';
  String get secMood => _pick('MOOD', 'SUASANA');
  String get secTime => _pick('TIME AVAILABLE', 'WAKTU LUANG');
  String get secLocation => _pick('LOCATION', 'LOKASI');
  String get secEnergy => _pick('ENERGY', 'ENERGI');
  String get chaosTitle => _pick('CHAOS MODE', 'MODE CHAOS');
  String get chaosDesc => _pick(
    'Ignore all preferences. Anything can come out.',
    'Abaikan semua preferensi. Misi apa pun bisa keluar.',
  );
  String get boredButton => _pick("I'M BORED", 'MISI BOSAN');
  String get chaosButton => _pick('CHAOS ME', 'ACAK SEBEBASNYA');

  // Mood labels
  String moodLabel(Mood m) {
    switch (m) {
      case Mood.lazy:
        return _pick('Lazy', 'Malas');
      case Mood.bored:
        return _pick('Bored', 'Bosan');
      case Mood.normal:
        return _pick('Normal', 'Normal');
      case Mood.energetic:
        return _pick('Energetic', 'Berenergi');
      case Mood.curious:
        return _pick('Curious', 'Penasaran');
    }
  }

  // Location labels
  String locationLabel(LocationType l) {
    switch (l) {
      case LocationType.home:
        return _pick('Home', 'Rumah');
      case LocationType.outside:
        return _pick('Outside', 'Di luar');
      case LocationType.computer:
        return _pick('Computer', 'Komputer');
      case LocationType.anywhere:
        return _pick('Anywhere', 'Di mana saja');
    }
  }

  // Energy labels
  String energyLabel(EnergyLevel e) {
    switch (e) {
      case EnergyLevel.low:
        return _pick('Low', 'Lemah');
      case EnergyLevel.medium:
        return _pick('Medium', 'Sedang');
      case EnergyLevel.high:
        return _pick('High', 'Tinggi');
    }
  }

  String rerollsLeft(int n) => isId
      ? '$n reroll tersisa hari ini'
      : '$n reroll${n == 1 ? '' : 's'} left today';

  // History filters and disclosure
  // Typed against the real enums so a rename is a compile error, rather
  // than silently falling through to a `default:` branch on a string.
  String historyRangeLabel(HistoryRange range) {
    switch (range) {
      case HistoryRange.today:
        return _pick('Today', 'Hari ini');
      case HistoryRange.week:
        return _pick('7 days', '7 hari');
      case HistoryRange.month:
        return _pick('30 days', '30 hari');
      case HistoryRange.all:
        return _pick('All time', 'Semua');
    }
  }

  String outcomeFilterLabel(HistoryFilter filter) {
    switch (filter) {
      case HistoryFilter.all:
        return _pick('Any result', 'Semua hasil');
      case HistoryFilter.done:
        return _pick('Done', 'Selesai');
      case HistoryFilter.partial:
        return _pick('Partly', 'Sebagian');
      case HistoryFilter.skipped:
        return _pick('Skipped', 'Dilewati');
      case HistoryFilter.untracked:
        return _pick('No rating', 'Tanpa nilai');
    }
  }

  String historySortLabel(HistorySort order) {
    switch (order) {
      case HistorySort.newestFirst:
        return _pick('Newest', 'Terbaru');
      case HistorySort.oldestFirst:
        return _pick('Oldest', 'Terlama');
      case HistorySort.xpHighest:
        return _pick('Most XP', 'XP terbesar');
    }
  }

  String historyCount(int shown, int stored) {
    if (shown == stored) {
      return isId ? '$stored catatan tersimpan' : '$stored saved entries';
    }
    return isId
        ? 'Menampilkan $shown dari $stored catatan'
        : 'Showing $shown of $stored entries';
  }

  String historyCapNotice(int cap) => isId
      ? 'Riwayat menyimpan $cap catatan terbaru. Ekspor cadangan untuk menyimpan semuanya.'
      : 'History keeps the $cap most recent entries. Export a backup to keep everything.';

  // Outcome tracking
  String get outcomePartial => _pick('Partly done', 'Dikerjakan sebagian');
  String get outcomeSkipped => _pick("Didn't do it", 'Tidak dikerjakan');
  String get outcomeDone => _pick('Done', 'Selesai');
  String get outcomePartialShort => _pick('Partly', 'Sebagian');
  String get outcomeQuestion =>
      _pick('Did you actually do it?', 'Beneran dikerjakan?');
  String get skippedSnack => _pick(
    'Logged as not done. No XP, streak untouched.',
    'Dicatat tidak dikerjakan. Tanpa XP, streak tidak berubah.',
  );

  // Favorites
  String favoriteOrphans(int n) => isId
      ? '$n favorit menunjuk misi yang sudah tidak ada di katalog.'
      : '$n favorites point at missions that are no longer in the catalog.';
  String get favoritePruneAction => _pick('Remove them', 'Hapus yang ini');

  // Insights
  String get insightsTitle => _pick('What your data says', 'Apa kata datamu');
  String get replayOnboarding => _pick('Replay the intro', 'Ulangi intro');

  /// Names for the five accent swatches, for screen readers.
  String accentName(int index) {
    const en = ['Coral', 'Amber', 'Mint', 'Sky', 'Violet'];
    const id = ['Koral', 'Kuning', 'Hijau', 'Biru', 'Ungu'];
    if (index < 0 || index >= en.length) return _pick('Accent', 'Aksen');
    return _pick(en[index], id[index]);
  }

  String get outcomeSkippedShort => _pick('Skipped', 'Dilewati');
  String get outcomeDoneShort => _pick('Done', 'Selesai');
  String get mFollowThrough => _pick('Follow-through', 'Tuntas');
  String get mFollowThroughDesc => _pick(
    'Share of missions you actually did',
    'Misi yang benar-benar dikerjakan',
  );

  // Time budget labels
  String timeLabel(TimeBudget t) {
    switch (t) {
      case TimeBudget.fiveMin:
        return '5 min';
      case TimeBudget.fifteenMin:
        return '15 min';
      case TimeBudget.thirtyMin:
        return '30 min';
      case TimeBudget.oneHour:
        return _pick('1 hour', '1 jam');
      case TimeBudget.twoHourPlus:
        return _pick('2 hours+', '2 jam+');
    }
  }

  String minutesShort(int minutes) => '$minutes min';

  // Daily challenge
  String get todayChallenge => _pick("TODAY'S CHALLENGE", 'TANTANGAN HARI INI');
  String challengeDone(int xp) =>
      _pick('Challenge complete! +$xp XP', 'Tantangan selesai! +$xp XP');

  // Mission sheet
  String missionNo(int n) {
    final padded = n.toString().padLeft(3, '0');
    return _pick('MISSION #$padded', 'Misi #$padded');
  }

  String rerollBtn(int n) => _pick('REROLL ($n)', 'ROLL ULANG ($n)');
  String get rerollEmpty => _pick(
    'Daily rerolls are used up. Try again tomorrow.',
    'Reroll harian sudah habis. Coba lagi besok.',
  );
  String get filterTitle => _pick('Mission filters', 'Filter Misi');
  String get acceptBtn => _pick('ACCEPT & COMPLETE', 'TERIMA & SELESAIKAN');
  String get finishBtn => _pick('FINISH MISSION', 'SELESAIKAN MISI');
  String stepsDone(int done, int total) =>
      _pick('$done/$total steps', '$done/$total langkah');
  String get missionStepsTitle => _pick('Mission steps', 'Langkah misi');
  String get missionStepsDone =>
      _pick('All steps done! Nice.', 'Semua langkah selesai! Mantap.');
  String get skipBtn => _pick('Skip for now', 'Lewati dulu');
  String get favoritesOnlyTitle => _pick('Only favorites', 'Hanya favorit');
  String get favoritesOnlyDesc => _pick(
    'Roll only from missions you pinned.',
    'Roll hanya dari misi yang kamu simpan.',
  );
  String get doItAgain => _pick('Do it again', 'Lakukan lagi');
  String get replayBlocked => _pick(
    'Finish or skip the current mission first.',
    'Selesaikan atau lewati misi saat ini dulu.',
  );
  String get journalTitle => _pick('Reflection', 'Renungan');
  String get journalHint => _pick(
    'What did this mission feel like? Only you can see this.',
    'Bagaimana rasanya misi ini? Hanya kamu yang bisa melihat.',
  );
  String get journalMoodGreat => _pick('Great', 'Mantap');
  String get journalMoodOkay => _pick('Okay', 'Biasa');
  String get journalMoodMeh => _pick('Meh', 'Meleset');
  String get quickFindTitle => _pick('Quick find', 'Pencarian cepat');
  String get quickFindHint =>
      _pick('Search missions or your history', 'Cari misi atau riwayatmu');
  String get quickFindEmptyPrompt => _pick(
    'Type to search missions and history',
    'Ketik untuk mencari misi dan riwayat',
  );
  String get quickFindMissions => _pick('Missions', 'Misi');
  String get quickFindHistory => _pick('History', 'Riwayat');
  String get quickFindJournal => _pick('Reflections', 'Renungan');
  String get quickFindSaved => _pick('Saved ideas', 'Ide tersimpan');
  String get quickFindNoResults =>
      _pick('Nothing matches that search', 'Tidak ada yang cocok');
  String get shareMonthly =>
      _pick('Share monthly recap', 'Bagikan laporan bulanan');
  String bossHp(int left, int total) =>
      _pick('HP $left/$total', 'HP $left/$total');
  String get insightRollAction => _pick('Roll one now', 'Roll satu sekarang');
  String get journalViewAll =>
      _pick('View all reflections', 'Lihat semua renungan');
  String get journalEmptyAll => _pick(
    'No reflections yet. Add one from a completed mission in History.',
    'Belum ada renungan. Tambahkan dari misi selesai di Riwayat.',
  );
  String get importPreviewTitle =>
      _pick('Restore backup?', 'Pulihkan cadangan?');
  String get importPreviewBody => _pick(
    'This replaces the current data on this phone.',
    'Ini menggantikan data saat ini di ponselmu.',
  );
  String get historyCalendarTitle =>
      _pick('Activity by day', 'Aktivitas per hari');
  String get bingoTitle => _pick('Boredom Bingo', 'Bingo Boredom');
  String get bingoDesc => _pick(
    'Complete missions from the highlighted categories to fill a line.',
    'Selesaikan misi dari kategori yang disorot untuk mengisi satu baris.',
  );
  String get weeklyChallengeTitle =>
      _pick('Weekly challenge', 'Tantangan mingguan');
  String get ritualTitle => _pick('First mission bonus', 'Bonus misi pertama');
  String get ritualDesc => _pick(
    'Your first completed mission today pays a small bonus.',
    'Misi pertama yang selesai hari ini memberi bonus kecil.',
  );
  String get ritualBonusValue => _pick('10 XP', '10 XP');
  String get categoryMasteryTitle =>
      _pick('Category mastery', 'Penguasaan kategori');
  String get achievementFilterAll => _pick('All', 'Semua');
  String get achievementFilterUnlocked => _pick('Unlocked', 'Terbuka');
  String get achievementFilterLocked => _pick('Locked', 'Terkunci');
  String get undoWindowTitle => _pick('Undo window', 'Jendela undo');
  String get undoWindowDesc => _pick(
    'How long a completion can be restored.',
    'Berapa lama penyelesaian bisa dikembalikan.',
  );
  String undoMinutes(int minutes) =>
      _pick('$minutes minutes', '$minutes menit');
  String get coachmarkPacks => _pick(
    'Mission packs steer your next roll toward a theme.',
    'Mission pack mengarahkan roll berikutnya ke sebuah tema.',
  );
  String get coachmarkDecks => _pick(
    'Group saved missions into decks, then roll a whole deck.',
    'Kelompokkan misi tersimpan ke deck, lalu roll satu deck penuh.',
  );
  String get gotIt => _pick('Got it', 'Mengerti');
  String get coachmarkUndo => _pick(
    'Changed your mind? Undo stays available here for a while.',
    'Berubah pikiran? Undo tersedia di sini selama beberapa saat.',
  );
  String get coachmarkJournal => _pick(
    'Search, edit or delete your reflections here.',
    'Cari, ubah, atau hapus renunganmu di sini.',
  );

  // v7.0: the 60-second first minute.
  String get microHeroTitle => _pick('Bored?', 'Bosan?');
  String get microHeroSubtitle =>
      _pick('One small thing. 60 seconds.', 'Satu hal kecil. 60 detik.');
  String get microHeroButton => _pick('Give me one thing', 'Beri aku satu hal');
  String get microCheckinTitle =>
      _pick('How do you feel right now?', 'Kamu sedang merasa apa?');
  String get microCheckinTired => _pick('Tired', 'Lelah');
  String get microCheckinTiredDesc =>
      _pick('Something calm', 'Sesuatu yang menenangkan');
  String get microCheckinRestless => _pick('Restless', 'Gelisah');
  String get microCheckinRestlessDesc =>
      _pick('Something that moves my body', 'Sesuatu yang menggerakkan badan');
  String get microCheckinCurious => _pick('Curious', 'Ingin otak jalan');
  String get microCheckinCuriousDesc =>
      _pick('Something to figure out', 'Sesuatu yang bikin penasaran');
  String get microStart => _pick('Start the timer', 'Mulai timer');
  String get microDone => _pick('Done, I did it', 'Sudah, aku lakukan');
  String get microReroll => _pick('Another idea', 'Ganti ide');
  String get microTimeUp => _pick(
    'Time is up. Finish whenever you are done.',
    'Waktu habis. Selesaikan saja kalau sudah.',
  );
  String get microMore => _pick('More', 'Lainnya');
  String get microLess => _pick('Show less', 'Sembunyikan');
  String get microFirstWin => _pick(
    'That counts. Real life, not a feed.',
    'Itu dihitung. Dunia nyata, bukan feed.',
  );
  String get microBusy => _pick(
    'Finish the mission you already started first.',
    'Selesaikan misi yang sudah dimulai dulu.',
  );

  // v8.0: focus, reveal, plan and the two-mission chooser.
  String get focusTitle => _pick('Focus mode', 'Mode fokus');
  String get focusStart => _pick('Start', 'Mulai');
  String get focusPause => _pick('Pause', 'Jeda');
  String get focusResume => _pick('Resume', 'Lanjutkan');
  String get focusDone => _pick('Done', 'Selesai');
  String get focusBack => _pick('Back to the mission', 'Kembali ke misi');
  String get planTitle => _pick('Session plan', 'Rencana sesi');
  String get planDesc => _pick(
    'Up to three short missions for the next hour.',
    'Hingga tiga misi pendek untuk satu jam ke depan.',
  );
  String get planCreate => _pick('Plan my hour', 'Rencanakan satu jam');
  String get planEmpty => _pick('No plan yet.', 'Belum ada rencana.');
  String masteryTitle(int level) {
    const en = ['Curious', 'Explorer', 'Regular', 'Specialist', 'Master'];
    const id = ['Penasaran', 'Penjelajah', 'Rutin', 'Spesialis', 'Ahli'];
    final i = level.clamp(1, 5) - 1;
    return _pick(en[i], id[i]);
  }

  String get radarTitle => _pick('Category shape', 'Bentuk kategori');
  String get radarDesc => _pick(
    'Your six strongest categories, normalized.',
    'Enam kategori terkuatmu, dinormalisasi.',
  );
  String planReady(int count) =>
      _pick('$count missions ready.', '$count misi siap.');
  String get ratherTitle => _pick('Which one?', 'Pilih mana?');
  String get ratherDesc => _pick(
    'Two missions. Pick the one you would actually do.',
    'Dua misi. Pilih yang benar-benar akan kamu lakukan.',
  );
  String get ratherPick => _pick('Do this one', 'Lakukan ini');
  String get difficultyFeedbackTitle =>
      _pick('How was it?', 'Bagaimana rasanya?');
  String get tooEasy => _pick('Too easy', 'Terlalu mudah');
  String get justRight => _pick('Just right', 'Pas');
  String get tooHard => _pick('Too hard', 'Terlalu sulit');
  String get achievementSearchHint =>
      _pick('Search achievements', 'Cari pencapaian');
  String get bingoLineDone => _pick('A line complete!', 'Satu garis penuh!');
  String get todayZone => _pick('Today', 'Hari ini');
  String get moreStats => _pick('More stats', 'Statistik lainnya');
  String get moreSettings => _pick('More settings', 'Pengaturan lainnya');
  String get moreCollection => _pick('More collection', 'Koleksi lainnya');
  String get heatmapYearSummary =>
      _pick('365 days of activity', '365 hari aktivitas');
  String get progressZone => _pick('Progress', 'Progres');
  String get dailyChallengeRow => _pick('Daily challenge', 'Tantangan harian');

  // v8.2: control over reminders and data safety.
  String get quietTitle => _pick('Quiet hours', 'Jam senyap');
  String get quietDesc => _pick(
    'Pause the reminder during these hours.',
    'Jeda pengingat selama jam ini.',
  );
  String get quietFrom => _pick('From', 'Dari');
  String get quietTo => _pick('To', 'Sampai');
  String get quietSkipped => _pick(
    'The reminder stays off inside quiet hours.',
    'Pengingat tidak dijadwalkan di dalam jam senyap.',
  );
  String backupAgeTitle(int days) => _pick(
    'Last backup was $days days ago',
    'Cadangan terakhir $days hari lalu',
  );
  String get backupAgeAction => _pick('Open Profile', 'Buka Profil');

  // v8.1: memory and meaning.
  String get onThisDayTitle => _pick('On this day', 'Hari ini di masa lalu');
  String memoryAgo(int days) => days >= 365
      ? _pick('1 year ago', '1 tahun lalu')
      : _pick('$days days ago', '$days hari lalu');
  String get moodInsightTitle =>
      _pick('What lifts your mood', 'Apa yang mengangkat suasana hatimu');
  String moodInsightDesc(String category) => _pick(
    'Missions like $category most often leave you in a great mood.',
    'Misi seperti $category paling sering membuatmu merasa bagus.',
  );
  String get dailyPromptTitle => _pick('Daily question', 'Pertanyaan harian');
  String get personalBestsTitle => _pick('Personal bests', 'Rekor pribadi');
  String get bestLongestStreak => _pick('Longest streak', 'Streak terpanjang');
  String get bestBusiestDay => _pick('Busiest day', 'Hari tersibuk');
  String get bestHour => _pick('Favourite hour', 'Jam favorit');
  String get wrappedTitle =>
      _pick('Your Boredom Wrapped', 'Wrapped Boredom-mu');
  String get wrappedOpen => _pick('Open Wrapped', 'Buka Wrapped');
  String get wrappedShare => _pick('Share Wrapped', 'Bagikan Wrapped');
  String get wrappedNoData => _pick(
    'Finish a mission to start your Wrapped.',
    'Selesaikan satu misi untuk memulai Wrapped-mu.',
  );
  String wrappedRealThings(int count) =>
      _pick('$count real things done', '$count hal nyata dikerjakan');
  String get wrappedTopCategory => _pick('Top category', 'Kategori teratas');
  String wrappedText(int real, String category, String rank) => _pick(
    'My Boredom Wrapped: $real real things, top category $category, rank $rank.',
    'Wrapped Boredom-ku: $real hal nyata, kategori teratas $category, peringkat $rank.',
  );

  // v7.1: meaning from the record.
  String memoryCategory(String category) => _pick(
    'You often finish $category missions.',
    'Kamu sering menyelesaikan misi $category.',
  );
  String memoryFinished(int count) => _pick(
    'You have finished $count real things.',
    'Kamu sudah menyelesaikan $count hal nyata.',
  );
  String realThingsThisWeek(int count) =>
      _pick('$count real things this week', '$count hal nyata minggu ini');
  String get microReflectTitle =>
      _pick('How do you feel now?', 'Bagaimana perasaanmu sekarang?');
  String get microReflectHint =>
      _pick('One line about it (optional)', 'Satu baris tentangnya (opsional)');
  String get microSkipReflect => _pick('Skip', 'Lewati');

  // v7.2: identity and a reason to come back.
  String xpToNextRank(int xp) =>
      _pick('$xp XP to the next rank', '$xp XP lagi ke peringkat berikutnya');
  String get resumeTitle =>
      _pick('You have a mission in progress', 'Ada misi yang sedang berjalan');
  String get resumeAction => _pick('Continue', 'Lanjutkan');
  String get reminderMorning => _pick(
    'Morning is a good time for one small thing.',
    'Pagi waktu bagus untuk satu hal kecil.',
  );
  String get reminderAfternoon => _pick(
    'A five minute break beats another scroll.',
    'Jeda lima menit lebih baik daripada scroll lagi.',
  );
  String get reminderEvening => _pick(
    'One small thing before the day ends?',
    'Satu hal kecil sebelum hari berakhir?',
  );
  String get reminderNight => _pick(
    'Still bored? Something calm for tonight.',
    'Masih bosan? Sesuatu yang tenang untuk malam ini.',
  );
  String weeklyShareText(int real, int missions, int xp) => _pick(
    'This week on Boredom: $real real things, $missions missions, $xp XP.',
    'Minggu ini di Boredom: $real hal nyata, $missions misi, $xp XP.',
  );
  String get shareWeekly => _pick('Share week', 'Bagikan minggu');
  String get loadFailedTitle => _pick(
    'Could not read your saved data.',
    'Data tersimpan tidak bisa dibaca.',
  );
  String get loadFailedDesc => _pick(
    'Your progress is still on this phone. Try again, and if it keeps '
        'failing, restart the app.',
    'Progresmu masih ada di ponsel ini. Coba lagi, dan jika tetap gagal, '
        'mulai ulang aplikasi.',
  );
  String get tryAgain => _pick('Try again', 'Coba lagi');
  String get pinAchievement => _pick('Pin achievement', 'Sematkan pencapaian');
  String get unpinAchievement =>
      _pick('Unpin achievement', 'Lepaskan pencapaian');
  String pinAchievementNamed(String title) =>
      _pick('Pin $title', 'Sematkan $title');
  String unpinAchievementNamed(String title) =>
      _pick('Unpin $title', 'Lepaskan $title');
  String get categoryNameHint => _pick('Category name', 'Nama kategori');

  // v5.7: deeper reflection, history and collection.
  String get journalSearchHint =>
      _pick('Search reflections...', 'Cari renungan...');
  String get journalTagsHint =>
      _pick('Tags, comma separated', 'Tag, pisahkan dengan koma');
  String get wishTitle => _pick('Want to try', 'Ingin dicoba');
  String get wishDesc => _pick(
    'A someday list. Turn one into a mission when you are ready.',
    'Daftar suatu hari. Ubah jadi misi saat siap.',
  );
  String get wishHint =>
      _pick('Something you want to try', 'Sesuatu yang ingin kamu coba');
  String get wishEmpty => _pick('Nothing here yet.', 'Belum ada apa-apa.');
  String get wishMakeMission => _pick('Make a mission', 'Jadikan misi');
  String get journalDeleteTitle =>
      _pick('Delete this reflection?', 'Hapus renungan ini?');
  String get journalDeleteDesc =>
      _pick('This cannot be undone.', 'Ini tidak bisa dibatalkan.');
  String get journalEdit => _pick('Edit reflection', 'Ubah renungan');
  String get journalDelete => _pick('Delete reflection', 'Hapus renungan');
  String get journalFilterAll => _pick('All moods', 'Semua mood');
  String get journalEmptySearch => _pick(
    'No reflection matches that search.',
    'Tidak ada renungan yang cocok.',
  );
  String get journalOpenMission => _pick('Open mission', 'Buka misi');
  String journalDaysAgo(int days) => _pick(
    days == 0 ? 'Today' : '$days days ago',
    days == 0 ? 'Hari ini' : '$days hari lalu',
  );
  String bingoDaysLeft(int days) =>
      _pick('$days days left', '$days hari tersisa');
  String bingoNextLine(int done, int total) =>
      _pick('Next line: $done/$total', 'Garis berikutnya: $done/$total');
  String masteryNextLevel(int count) =>
      _pick('Next level at $count', 'Level berikutnya di $count');
  String get masteryViewHistory => _pick('View history', 'Lihat riwayat');
  String get clearFilters => _pick('Clear filters', 'Hapus filter');
  String get dayPartTitle => _pick('Time of day', 'Waktu hari ini');
  String get dayPartAny => _pick('Anytime', 'Kapan saja');
  String get dayPartMorning => _pick('Morning', 'Pagi');
  String get dayPartAfternoon => _pick('Afternoon', 'Siang');
  String get dayPartEvening => _pick('Evening', 'Sore');
  String get dayPartNight => _pick('Night', 'Malam');
  String xpSnack(int xp) => _pick('Nice! +$xp XP', 'Mantap! +$xp XP');
  String get achievementSnack =>
      _pick('Achievement unlocked:', 'Pencapaian terbuka:');

  // Missions tab
  String get missionsTitle => _pick('Missions', 'Misi');
  String get historyTitle => _pick('History', 'Riwayat');
  String get historyEmptyTitle => _pick('No missions yet', 'Belum ada misi');
  String get rollMissionShort => _pick('Roll a mission', 'Roll misi');
  String get historyEmpty => _pick(
    "No completed missions yet.\nGo back to Home and tap \"I'M BORED\".",
    'Belum ada misi yang selesai.\nKembali ke Beranda dan tekan "I\'M BORED".',
  );

  // Quest chains
  String get chainsTitle => _pick('Quest Chains', 'Rantai Misi');
  String get chainsDesc => _pick(
    'Step-by-step chains with a big XP reward at the end.',
    'Rantai misi bertahap dengan hadiah XP besar di akhir.',
  );
  String stepOf(int i, int n) => isId ? 'Langkah $i/$n' : 'Step $i/$n';
  String chainStepsReward(int steps, int rewardXp) => isId
      ? '$steps langkah · +$rewardXp XP'
      : '$steps step${steps == 1 ? '' : 's'} · +$rewardXp XP';
  String get chainCancel => _pick('Cancel', 'Batalkan');
  String get chainStepDone => _pick('COMPLETE STEP', 'SELESAIKAN LANGKAH');
  String get chainFinish => _pick('FINISH CHAIN', 'SELESAIKAN RANTAI');
  String get abandonTitle =>
      _pick('Abandon this quest chain?', 'Batalkan rantai misi ini?');
  String get abandonBody => _pick(
    'Progress on this chain will be lost.',
    'Progres rantai ini akan hilang.',
  );
  String get abandonKeep => _pick('Keep going', 'Lanjutkan');
  String get abandonConfirm => _pick('Abandon', 'Batalkan');
  String chainComplete(String name, int xp) =>
      _pick('$name complete! +$xp XP', '$name tuntas! +$xp XP');
  String get chainStepNext => _pick(
    'Step done, on to the next one!',
    'Langkah selesai, lanjut ke berikutnya!',
  );

  // Stats
  String get statsTitle => _pick('Statistics', 'Statistik');
  String get mTotalMissions => _pick('Total Missions', 'Total Misi');
  String get mLongestStreak => _pick('Longest Streak', 'Streak Terpanjang');
  String get mTotalRerolls => _pick('Total Rerolls', 'Total Reroll');
  String get mChaos => _pick('Chaos Missions', 'Misi Chaos');
  String days(int n) => isId ? '$n hari' : '$n day${n == 1 ? '' : 's'}';
  String get statsEmpty => _pick(
    'No data yet. Complete a few missions first.',
    'Belum ada data. Selesaikan beberapa misi dulu.',
  );

  // Achievements
  String get achievementsTitle => _pick('Achievements', 'Pencapaian');
  String get lockedName => '???';
  String get lockedDesc => _pick('Not unlocked yet', 'Belum terbuka');
  String get progressTitle => _pick('Progress', 'Progres');

  // Profile
  String get profileTitle => _pick('Profile', 'Profil');
  String get mActiveStreak => _pick('Active Streak', 'Streak Aktif');
  String get mTotalXp => _pick('Total XP', 'Total Pengalaman');
  String get mRerollsToday => _pick('Rerolls Today', 'Reroll Hari Ini');
  String get aboutTitle => _pick('About Boredom', 'Tentang Boredom');
  String get aboutBody => _pick(
    'All your progress (level, XP, streak, achievements, history) is stored locally on this phone. No account, no server.',
    'Semua progresmu (level, XP, streak, pencapaian, riwayat) tersimpan lokal di HP ini. Tanpa akun, tanpa server.',
  );
  String get languageTitle => _pick('Language', 'Bahasa');
  String get languageEnglish => 'English';
  String get languageIndonesian => 'Bahasa Indonesia';

  // Appearance (v2.2)
  String get appearanceTitle => _pick('Appearance', 'Tampilan');
  String get themeDark => _pick('Dark', 'Gelap');
  String get themeLight => _pick('Light', 'Terang');
  String get themeSystem => _pick('System', 'Sistem');
  String get themeBlack => _pick('Black', 'Hitam');
  String get rankTitle => _pick('Rank', 'Peringkat');
  String rankToNext(int xp) =>
      _pick('$xp XP to next rank', '$xp XP lagi ke peringkat berikutnya');
  String get rankMaxed =>
      _pick('Top rank reached', 'Peringkat tertinggi tercapai');
  String levelUpTitle(int level) =>
      _pick('Level $level reached!', 'Level $level tercapai!');
  String get themeModeTitle => _pick('Theme mode', 'Mode tema');
  String get fontScaleTitle => _pick('Text size', 'Ukuran teks');
  String get fontScaleSmall => _pick('Small', 'Kecil');
  String get fontScaleNormal => _pick('Normal', 'Normal');
  String get fontScaleLarge => _pick('Large', 'Besar');
  String get reduceMotionTitle => _pick('Reduce motion', 'Kurangi animasi');
  String get reduceMotionDesc => _pick(
    'Keep transitions gentle and still.',
    'Perubahan tampilan dibuat lebih tenang.',
  );
  String get accentTitle => _pick('Accent color', 'Warna aksen');
  String get hapticsTitle => _pick('Haptic feedback', 'Getaran haptic');
  String get hapticsDesc => _pick(
    'Tiny vibration on taps and completions.',
    'Getaran kecil saat ketuk dan selesai.',
  );
  String get resetBtn => _pick('Reset Progress', 'Hapus Progres');
  String get resetTitle => _pick('Reset all progress?', 'Hapus semua progres?');
  String get resetBody => _pick(
    'Level, XP, streak, achievements, quest chains, and mission history will all be deleted. This cannot be undone.',
    'Level, XP, streak, pencapaian, rantai misi, dan riwayat akan terhapus semua. Tidak bisa dikembalikan.',
  );
  String get dialogCancel => _pick('Cancel', 'Batal');
  String get dialogSave => _pick('Save', 'Simpan');
  String get resetConfirm => _pick('Reset', 'Hapus');
  String versionFooter(String v) => _pick('Boredom v$v', 'Boredom versi $v');

  // Onboarding (v2.1)
  String get onbSkip => _pick('Skip', 'Lewati');
  String get onbNext => _pick('Next', 'Lanjut');
  String get onbStart => _pick('Start playing', 'Mulai main');

  // Interactive onboarding (v5)
  String get onbWelcomeTitle => _pick(
    'Turn 60 bored seconds into something real',
    'Ubah 60 detik bosan jadi sesuatu yang nyata',
  );
  String get onbWelcomeBody => _pick(
    'No feed, no scrolling. Tell us how you feel and get one small thing you can actually do right now.',
    'Tanpa feed, tanpa scroll. Katakan perasaanmu dan dapatkan satu hal kecil yang benar-benar bisa kamu lakukan sekarang.',
  );
  String get onbMoodTitle =>
      _pick('How do you feel?', 'Bagaimana perasaanmu sekarang?');
  String get onbMoodBody => _pick(
    'Pick a mood. It quietly steers what kind of mission you get.',
    'Pilih suasana hati. Pilihan ini diam diam mengarahkan misi yang muncul.',
  );
  String get onbRollTitle =>
      _pick('Meet your first mission', 'Kenali misi pertamamu');
  String get onbRollBody => _pick(
    'Tap the button and see a real mission from the catalog.',
    'Tekan tombol dan lihat misi asli dari katalog.',
  );
  String get onbRollBtn => _pick('Roll a mission', 'Roll misi');
  String get onbRolledLabel => _pick('Your mission:', 'Misi kamu:');
  String get onbDoneTitle =>
      _pick('One tap, one win', 'Satu ketuk, satu kemenangan');
  String get onbDoneBody => _pick(
    'Accept it when you are done. You earn XP and keep your streak alive.',
    'Terima misi saat selesai. Kamu dapat XP dan streak tetap hidup.',
  );
  String get onbAcceptPreview => _pick('Accept it', 'Terima misi');
  String get onbSkippedPreview =>
      _pick('Skip this preview', 'Lewati contoh ini');
  String get onbRemindTitle => _pick('Come back tomorrow', 'Kembali besok');
  String get onbRemindBody => _pick(
    'An optional daily reminder keeps the streak honest. You can change it anytime.',
    'Pengingat harian opsional menjaga streak tetap jujur. Bisa diubah kapan saja.',
  );
  String get onbRemindToggle => _pick('Remind me daily', 'Pengingat harian');
  String get onb1Title =>
      _pick('One tap, one mission', 'Satu ketuk, satu misi');
  String get onb1Body => _pick(
    'Tell Boredom your mood, time, place, and energy. One tap rolls a real-world mission you can do right now.',
    'Beri tahu Boredom mood, waktu, tempat, dan energimu. Satu ketuk menghasilkan misi nyata yang bisa langsung dikerjakan.',
  );
  String get onb2Title =>
      _pick('Earn XP, keep streaks', 'Kumpulkan XP, jaga streak');
  String get onb2Body => _pick(
    'Accept missions for XP and level up from Bored to the Final Boss of Boredom. Come back daily to grow your streak.',
    'Terima misi untuk XP dan naik level dari Bored sampai Final Boss of Boredom. Kembali tiap hari untuk memperbesar streak.',
  );
  String get onb3Title => _pick(
    'Yours, offline, in your language',
    'Milikmu, offline, dalam bahasamu',
  );
  String get onb3Body => _pick(
    'Custom missions, favorites, and backups live only on this phone. Switch between English and Bahasa Indonesia anytime.',
    'Misi buatanmu, favorit, dan cadangan hanya ada di HP ini. Ganti antara English dan Bahasa Indonesia kapan saja.',
  );
  // History search (v1.3)
  String get searchHint => _pick('Search history...', 'Cari riwayat...');
  String get searchEmpty => _pick(
    'Nothing matches your search.',
    'Tidak ada yang cocok dengan pencarian.',
  );

  // Favorites (v1.3)
  String get favoritesTitle => _pick('Favorites', 'Favorit');
  String get favoritesEmpty => _pick(
    'No favorites yet. Tap the heart on a mission to pin it here.',
    'Belum ada favorit. Ketuk ikon hati pada misi untuk menyimpan di sini.',
  );
  String get deleteTitle => _pick('Delete this mission?', 'Hapus misi ini?');
  String get deleteConfirm => _pick('Delete', 'Hapus');

  // Custom missions (v1.3)
  String get customTitle => _pick('Custom Missions', 'Misi Buatanmu');
  String get customDesc => _pick(
    'Missions you created yourself. Complete them for XP like normal ones.',
    'Misi yang kamu buat sendiri. Selesaikan untuk XP seperti misi biasa.',
  );
  String get customAdd => _pick('Add custom mission', 'Tambah misi sendiri');
  String get customEdit => _pick('Edit custom mission', 'Ubah misi buatanmu');
  String get archivedTitle => _pick('Archived', 'Diarsipkan');
  String get defaultsTitle => _pick('Preferred defaults', 'Default pilihanmu');
  String get defaultsDesc => _pick(
    'Applied on the first roll of every fresh session.',
    'Diterapkan pada roll pertama setiap sesi baru.',
  );
  String get customCategoriesTitle =>
      _pick('Custom categories', 'Kategori buatanmu');
  String get customCategoriesDesc => _pick(
    'Categories for your custom missions. Create as many as you want.',
    'Kategori buat misi buatanmu. Buat sebanyak yang kamu mau.',
  );
  String get customCategoriesAdd => _pick('Add category', 'Tambah kategori');
  String get customCategoriesEmpty =>
      _pick('No custom categories yet.', 'Belum ada kategori buatanmu.');
  String get customNameHint => _pick('Mission title', 'Judul misi');
  String get customDescHint =>
      _pick('What should you do?', 'Apa yang harus dilakukan?');
  String get customXp => _pick('XP reward', 'Hadiah XP');
  String get customSave => _pick('Save mission', 'Simpan misi');
  String get customEmpty =>
      _pick('No custom missions yet.', 'Belum ada misi buatanmu.');
  String get customInvalid => _pick(
    'Fill in a title and description first.',
    'Isi judul dan deskripsi dulu.',
  );
  String customDone(String name, int xp) =>
      _pick('$name done! +$xp XP', '$name selesai! +$xp XP');

  // Backup (v1.3)
  String get backupTitle => _pick('Backup', 'Cadangan');
  String get backupDesc => _pick(
    'Copy your data as text, or paste it back to restore. Useful before switching phones.',
    'Salin datamu sebagai teks, atau tempel kembali untuk memulihkan. Berguna sebelum ganti HP.',
  );
  String get backupExport => _pick('Export data', 'Ekspor data');
  String get backupImport => _pick('Import data', 'Impor data');
  String get backupCopied => _pick(
    'Backup text copied. Keep it somewhere safe.',
    'Teks cadangan disalin. Simpan di tempat yang aman.',
  );
  String get backupPasteHint =>
      _pick('Paste backup text here', 'Tempel teks cadangan di sini');
  String get backupInvalid => _pick(
    'That text is not a valid Boredom backup.',
    'Teks itu bukan cadangan Boredom yang valid.',
  );
  String get backupRestored => _pick(
    'Backup restored. Welcome back!',
    'Cadangan dipulihkan. Selamat datang kembali!',
  );

  // Undo (v1.3)
  String get undoAction => _pick('Undo', 'Urungkan');
  String get undoDone =>
      _pick('Last mission restored.', 'Misi terakhir dikembalikan.');

  // Weekly chart + streak (v2.0)
  String get weekTitle => _pick('This Week', 'Minggu Ini');
  String get streakRisk => _pick(
    'Streak at risk: complete a mission today to keep it alive.',
    'Streak terancam: selesaikan satu misi hari ini agar tidak putus.',
  );

  // Inbox, quick wins, reminders, share card (v2.4)
  String get inboxTitle => _pick('Inbox', 'Kotak Masuk');
  String get inboxEmpty => _pick(
    'Nothing saved for later. Tap the bookmark on a mission to park it here.',
    'Belum ada yang disimpan untuk nanti. Ketuk ikon bookmark pada misi untuk menaruhnya di sini.',
  );
  String get inboxDone =>
      _pick('Removed from inbox', 'Dihapus dari kotak masuk');
  String get playSaved => _pick('Roll it', 'Mulai kerjakan');
  String get savedForLater => _pick('Saved for later', 'Disimpan untuk nanti');
  String get quickWins => _pick('Quick wins', 'Misi Kilat');
  String get quickWinsDesc => _pick(
    'Only missions that take 15 minutes or less.',
    'Hanya misi yang butuh 15 menit atau kurang.',
  );
  String get weeklySummary => _pick('Your week', 'Pekanmu');
  String get missionsWord => _pick('missions', 'misi');
  String get notInterested => _pick('Not interested', 'Tidak tertarik');
  String get mutedLabel => _pick('CATEGORY MUTED', 'KATEGORI DIMATIKAN');
  String get muteLastBlocked => _pick(
    'Keep at least one category on, otherwise nothing would be left to roll.',
    'Sisakan minimal satu kategori, kalau tidak tidak ada yang bisa keluar.',
  );
  String get mutedCategories =>
      _pick('Muted categories', 'Kategori yang dimatikan');
  String get mutedDesc => _pick(
    'Muted categories never come out of the generator.',
    'Kategori yang dimatikan tidak akan keluar dari generator.',
  );
  String get unmuted => _pick('Unmute', 'Aktifkan lagi');
  String get remindersTitle => _pick('Daily reminder', 'Pengingat harian');
  String get remindersDesc => _pick(
    'One notification a day at the time you pick. Off by default.',
    'Satu notifikasi sehari pada waktu yang kamu pilih. Mati secara default.',
  );
  String get reminderBlocked => _pick(
    'Notifications are blocked. Enable them in system settings.',
    'Notifikasi diblokir. Aktifkan di pengaturan sistem.',
  );
  String get reminderBlockedSettings => _pick(
    'Android is blocking notifications for Boredom. Open Settings, '
        'Apps, Boredom, Notifications and allow them, then turn the '
        'reminder on again.',
    'Android memblokir notifikasi Boredom. Buka Pengaturan, Aplikasi, '
        'Boredom, Notifikasi dan izinkan, lalu aktifkan pengingat lagi.',
  );
  String get shareCard => _pick('Share card', 'Bagikan kartu');
  String get shareCardFailed => _pick(
    'Could not build the share card. Sharing as text instead.',
    'Kartu berbagi gagal dibuat. Bagikan sebagai teks saja.',
  );

  // Freeze + weekend (v2.3)
  String get freezeTitle => _pick('Streak Freeze', 'Beku Streak');
  String freezeDesc(int n) => isId
      ? '$n token. Satu token menyelamatkan streak yang terputus 2 hari. Dapat 1 token tiap streak kelipatan 7.'
      : '$n token${n == 1 ? '' : 's'}. One token saves a streak broken for 2 days. Earn 1 token every 7-day streak.';
  String get freezeTokens => _pick('Streak Freeze Tokens', 'Token Beku Streak');
  String freezeTokensDesc(int n) => isId
      ? 'Kamu punya $n token beku. Satu token menyelamatkan streak yang terputus 2 hari.'
      : 'You have $n freeze token${n == 1 ? '' : 's'}. One token saves a streak broken for 2 days.';
  String get freezeUsed => _pick(
    'Freeze token used: streak saved!',
    'Token beku dipakai: streak selamat!',
  );
  String get weekendTag => _pick('2x WEEKEND', '2x AKHIR PEKAN');

  // Monthly stats (v2.2)
  String get monthTitle => _pick('Last 30 Days', '30 Hari Terakhir');
  // The denominator is days you were actually active, not calendar days,
  // so the label says so. "Avg XP / Day" read as a calendar average.
  String get mAvgXp => _pick('XP / Active Day', 'XP / Hari Aktif');
  String get mBestDay => _pick('Busiest Day', 'Hari Tersibuk');
  String get streakCalendarTitle => _pick('Streak Calendar', 'Kalender Streak');
  String get heatmapTitle => _pick('Year in Review', 'Setahun dalam Sekilas');
  String get xpPerCategoryTitle => _pick('XP per Category', 'XP per Kategori');

  String weekdayName(int weekday) {
    // 1=Monday .. 7=Sunday.
    const en = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const id = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    final list = isId ? id : en;
    return list[(weekday - 1).clamp(0, 6)];
  }

  // v5.2: decks, reroll tokens, difficulty, mood check-in, packs.
  String get deckTitle => _pick('Decks', 'Dek');
  String get deckGeneral => _pick('General', 'Umum');
  String get deckCreate => _pick('Create deck', 'Buat dek');
  String get deckRename => _pick('Rename deck', 'Ganti nama dek');
  String get deckDelete => _pick('Delete deck', 'Hapus dek');
  String get deckAssign => _pick('Assign to deck', 'Tetapkan ke dek');
  String get deckRoll => _pick('Roll from deck', 'Roll dari dek');
  String get deckEmpty =>
      _pick('No missions in this deck yet.', 'Belum ada misi di dek ini.');
  String deckSavedCount(int n) =>
      _pick('$n saved mission${n == 1 ? '' : 's'}', '$n misi tersimpan');

  String get rerollTokenTitle => _pick('Reroll Tokens', 'Token Reroll');
  String get rerollTokenDesc => _pick(
    'Extra tokens let you reroll past your daily limit.',
    'Token ekstra memberi reroll melebihi batas harian.',
  );
  String rerollTokenBalance(int n) => _pick(
    'You have $n reroll token${n == 1 ? '' : 's'}.',
    'Kamu punya $n token reroll.',
  );

  String get difficultyTitle => _pick('Difficulty', 'Tingkat Kesulitan');
  String get difficultyDesc => _pick(
    'Pick how hard your missions should feel.',
    'Pilih seberapa sulit misi yang kamu inginkan.',
  );
  String difficultyLabel(int stars) =>
      _pick('$stars star${stars == 1 ? '' : 's'}', '$stars bintang');

  String get moodCheckinTitle =>
      _pick('How are you feeling?', 'Bagaimana perasaanmu?');
  String get moodCheckinDesc => _pick(
    'A quick check-in before your next mission.',
    'Cek singkat sebelum misi berikutnya.',
  );

  String get packTitle => _pick('Mission Packs', 'Paket Misi');
  String get packEmpty =>
      _pick('No packs available yet.', 'Belum ada paket tersedia.');
  String get packFilterLabel =>
      _pick('Filter by pack', 'Filter berdasarkan paket');

  String shareText(String title, int xp, int level) => isId
      ? 'Aku baru saja menyelesaikan "$title" (+$xp XP) dan mencapai level $level di Boredom!'
      : 'I just completed "$title" (+$xp XP) and reached level $level on Boredom!';
}

/// Shortcut: grabs the strings for the active language.
/// Subscribes to LanguageProvider, so widgets rebuild on language switch.
extension StringsX on BuildContext {
  AppStrings get str {
    final code = Provider.of<LanguageProvider>(this, listen: true).code;
    return AppStrings(code);
  }
}

/// Picks the display title/description of catalog content by language.
/// English fields are canonical; Indonesian fields fall back to English
/// when missing so old or partial translations never render blank.
String localizedTitle({
  required String en,
  required String? id,
  required String code,
}) => (code == 'id' && (id != null && id.isNotEmpty)) ? id : en;
