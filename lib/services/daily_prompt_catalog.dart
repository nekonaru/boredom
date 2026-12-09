/// One reflection question, available in both languages.
class DailyPrompt {
  final String id;
  final String text;
  final String textId;

  const DailyPrompt({
    required this.id,
    required this.text,
    required this.textId,
  });
}

/// A small bilingual prompt catalog, rotated deterministically by date so the
/// same question appears for everyone on the same day, like the daily
/// challenge.
class DailyPromptCatalog {
  DailyPromptCatalog._();

  static const List<DailyPrompt> all = [
    DailyPrompt(
      id: 'p01',
      text: 'What made you smile today?',
      textId: 'Apa yang membuatmu tersenyum hari ini?',
    ),
    DailyPrompt(
      id: 'p02',
      text: 'What is one thing you keep postponing?',
      textId: 'Satu hal apa yang terus kamu tunda?',
    ),
    DailyPrompt(
      id: 'p03',
      text: 'What did you do today that future you will thank you for?',
      textId:
          'Apa yang kamu lakukan hari ini yang akan disyukuri dirimu nanti?',
    ),
    DailyPrompt(
      id: 'p04',
      text: 'What drained your energy the most?',
      textId: 'Apa yang paling menguras energimu?',
    ),
    DailyPrompt(
      id: 'p05',
      text: 'Who did you appreciate today, and did they know it?',
      textId: 'Siapa yang kamu hargai hari ini, dan apakah mereka tahu?',
    ),
    DailyPrompt(
      id: 'p06',
      text: 'What was the best five minutes of your day?',
      textId: 'Apa lima menit terbaik hari ini?',
    ),
    DailyPrompt(
      id: 'p07',
      text: 'What would make tomorrow 10 percent easier?',
      textId: 'Apa yang membuat besok 10 persen lebih mudah?',
    ),
    DailyPrompt(
      id: 'p08',
      text: 'What did you learn about yourself this week?',
      textId: 'Apa yang kamu pelajari tentang dirimu minggu ini?',
    ),
    DailyPrompt(
      id: 'p09',
      text: 'What are you proud of, even if it is small?',
      textId: 'Apa yang kamu banggakan, walau kecil?',
    ),
    DailyPrompt(
      id: 'p10',
      text: 'What did you avoid, and why?',
      textId: 'Apa yang kamu hindari, dan kenapa?',
    ),
    DailyPrompt(
      id: 'p11',
      text: 'What felt easier than expected?',
      textId: 'Apa yang ternyata lebih mudah dari perkiraan?',
    ),
    DailyPrompt(
      id: 'p12',
      text: 'If today repeated, what would you change?',
      textId: 'Kalau hari ini terulang, apa yang akan kamu ubah?',
    ),
    DailyPrompt(
      id: 'p13',
      text: 'What is one thing you want to do more often?',
      textId: 'Satu hal apa yang ingin kamu lakukan lebih sering?',
    ),
    DailyPrompt(
      id: 'p14',
      text: 'What did you notice that most people miss?',
      textId: 'Apa yang kamu perhatikan tapi dilewatkan orang lain?',
    ),
  ];

  /// Stable per calendar day, independent of the time of day.
  static DailyPrompt forDate(DateTime date) {
    final day = DateTime(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime(2026)).inDays;
    return all[day.abs() % all.length];
  }
}
