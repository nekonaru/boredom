<div align="center">
  <h1>Boredom: Ubah Rasa Bosan Jadi Misi</h1>
  <p><b>Ubah rasa bosan menjadi misi dunia nyata (Flutter) dengan XP, level, streak, rantai quest, dan pencapaian. Sepenuhnya offline.</b></p>

  <img src="assets/icon/icon.png" alt="Boredom logo" width="120" />

  <a href="https://github.com/nekonaru/boredom/releases"><img src="https://img.shields.io/github/v/release/nekonaru/boredom?style=flat-square&color=blue" alt="Release" /></a>
  <a href="https://github.com/nekonaru/boredom/actions/workflows/build-apk.yml"><img src="https://github.com/nekonaru/boredom/actions/workflows/build-apk.yml/badge.svg" alt="CI" /></a>
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Platform" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" alt="License" />
  <img src="https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square" alt="Status" />
</div>

<br />

[English](README.md) | **Bahasa Indonesia**

> [!NOTE]
> Boredom berjalan sepenuhnya offline. Semuanya (XP, level, streak, riwayat, achievement, misi kustom, favorit) disimpan secara lokal di ponselmu, dan cadangan bekerja dengan menyalin teks, tidak pernah dengan mengunggah.

---

## Daftar Isi

- [Tentang](#tentang)
- [Fitur](#fitur)
- [Persyaratan](#persyaratan)
- [Instalasi](#instalasi)
- [Penggunaan](#penggunaan)
- [Bahasa Tampilan](#bahasa-tampilan)
- [Struktur Proyek](#struktur-proyek)
- [Pengembangan](#pengembangan)
- [Pengujian](#pengujian)
- [Continuous Integration](#continuous-integration)
- [FAQ](#faq)
- [Penulis](#penulis)
- [Lisensi](#lisensi)

---

## Tentang

**Boredom** adalah game Flutter mungil untuk kehidupan sehari-hari, bukan aplikasi produktivitas. Pilih **mood**, **waktu luang**, **lokasi**, dan **energi**, ketuk **I'M BORED**, dan dapatkan satu misi konkret yang bisa kamu lakukan sekarang juga (bukan nasihat umum). **Terima** misinya untuk XP, atau **reroll** (3x per hari) kalau tidak cocok. XP menaikkan levelmu lewat gelar-gelar absurd, dari "Bored" sampai "The Final Boss of Boredom".

Ada juga **Chaos Mode**, yang mengabaikan semua filter sehingga apa pun bisa muncul.

> _"Kamu lagi bosan. Jadi... sekarang ngapain?"_

---

## Fitur

### Misi

| Fitur | Deskripsi |
|-------|-----------|
| **Generator misi** | Misi acak dari katalog 85 misi, disesuaikan dengan mood, waktu, lokasi, energi, dan kesulitan, diberi bobot ke kategori yang paling jarang dimainkan, dengan misi musiman dan fallback cerdas sehingga kamu selalu dapat satu |
| **Alur 60 detik** | Pilih perasaanmu, dapatkan satu misi pendek, mulai timer bila mau, dan konfirmasi dengan satu ketukan |
| **Mode fokus** | Timer layar penuh untuk misi aktif dengan cincin progres, jeda, dan lanjutkan |
| **Swipe pintas** | Geser kanan untuk menerima dan kiri untuk ganti ide di mission sheet |
| **Rencana sesi** | Antrekan hingga tiga misi pendek untuk satu jam ke depan di deck Plan |
| **Hari ini di masa lalu** | Menampilkan lagi penyelesaian dari tanggal yang sama seminggu, sebulan, atau setahun lalu |
| **Pertanyaan harian** | Satu prompt renungan bilingual per hari, tersimpan di jurnal |
| **Rekor pribadi** | Streak terpanjang, hari tersibuk, dan jam favorit dalam satu kartu |
| **Insight suasana hati** | Kategori yang paling sering membuatmu merasa bagus |
| **Wrapped Boredom** | Ringkasan tahunan yang bisa dibagikan: hal nyata, kategori teratas, peringkat |
| **Pilih mana** | Pilih di antara dua misi saat kamu ragu |
| **Beranda bertahap** | Bagian lanjutan muncul setelah lima kemenangan nyata atau saat diminta, jadi layar pertama tetap fokus |
| **Onboarding fokus** | Tiga langkah yang menyebut manfaat, menanyakan satu preferensi dan menawarkan pengingat, lalu menyerahkan ke misi sungguhan |
| **Renungan setelah aksi** | Satu pertanyaan setelah selesai menanyakan perasaanmu, dengan catatan opsional yang tersimpan di jurnal |
| **Memori preferensi** | Kartu misi menjelaskan kenapa sesuatu cocok, dan misi yang sering dilewati berhenti muncul |
| **Identitas peringkat** | Peringkat saat ini dan XP menuju berikutnya tampil di Beranda |
| **Kartu lanjutkan** | Misi yang masih berjalan antar tab cukup satu ketukan |
| **Pengingat sesuai waktu** | Nudge harian menyesuaikan jam tayangnya, dalam bahasamu |
| **Minggu bisa dibagikan** | Rekap mingguan dibagikan sebagai teks berisi hal nyata, misi, dan XP |
| **Hero khas** | Beranda dipimpin satu aksi orb besar yang aksesibel |
| **Tata letak zona** | Beranda mengelompokkan isi ke baris ringkas yang dibuka satu per satu, jadi semua fitur satu ketukan tanpa dinding kartu |
| **Pengungkapan bertahap** | Layar panjang melipat bagian lanjutannya di balik satu baris yang bisa dibuka |
| **Teks accent terbaca** | Teks berwarna accent brand memakai nada yang memenuhi kontras, sementara fill tetap warna brand |
| **Tata letak tablet** | Konten tetap menjadi kolom yang nyaman dibaca di semua layar lebar |
| **Restorasi tab** | Terbuka kembali di tab yang sama setelah Android memulai ulang aplikasi |
| **Satu jam perubahan hari** | Satu timer menjaga semua layar tetap di tanggal hari ini |
| **Chaos Mode** | Mengabaikan semua filter, membuka misi khusus chaos |
| **Terima / reroll** | Terima misi untuk XP, reroll hingga 3x per hari plus token yang diperoleh |
| **Quick wins** | Persempit hasil ke misi berdurasi 15 menit atau kurang |
| **Hanya favorit** | Batasi roll pada misi yang disematkan, dengan fallback aman bila belum ada |
| **Waktu hari** | Pagi, siang, sore, atau malam membantu menyesuaikan panjang misi |
| **Mission pack** | Empat pack tematik yang mengarahkan roll pada mood atau tujuan |
| **Filter kesulitan** | Persempit roll ke satu sampai lima bintang, dengan fallback aman |
| **Inbox dan deck** | Simpan misi, kelompokkan ke dalam deck, lalu roll satu deck penuh |
| **Token reroll** | Milestone streak memberi reroll tambahan di atas kuota harian |
| **Bonus misi pertama** | Misi aktif pertama tiap hari memberi bonus XP kecil |
| **Tantangan mingguan** | Satu tantangan bergilir per minggu ISO dengan hadiah lebih besar |
| **Bingo** | Kartu kategori mingguan yang ditandai oleh penyelesaianmu |
| **Misi kustom** | Buat misimu sendiri dengan hadiah XP sesukamu |
| **Favorit** | Sematkan misi katalog agar mudah ditemukan lagi |
| **Dislike** | Beri downvote pada misi agar generator berhenti memunculkannya |
| **Bisukan kategori** | Matikan satu kategori penuh saat kamu tidak tertarik |

### Progres dan Hadiah

| Fitur | Deskripsi |
|-------|-----------|
| **Pelacakan hasil** | Katakan apakah kamu benar-benar melakukannya: selesai, sebagian, atau dilewati. Sebagian dibayar 60 persen, dilewati tidak dibayar dan tidak pernah memajukan streak-mu |
| **XP dan level** | Kurva progresif dengan gelar level yang absurd, XP ganda setiap akhir pekan |
| **Streak** | Streak harian plus streak terpanjang, dengan masa tenggang 1 hari, token freeze, dan peringatan saat terancam putus |
| **Bonus milestone** | XP tambahan setiap kali melewati batas 10 level |
| **Quest chain** | 4 alur multi-langkah ("Touch Grass Arc", "Creator Arc", "Reset Arc", "Deep Work Arc") dengan hadiah akhir besar |
| **Achievement** | 35 achievement, berbasis progres dan berbasis kejadian (seperti "Night Owl"), bisa difilter berdasarkan status |
| **Tantangan harian** | Satu tantangan khusus per hari, sama untuk semua orang pada tanggal yang sama, hadiah XP besar |

### Statistik dan Riwayat

| Fitur | Deskripsi |
|-------|-----------|
| **Statistik follow-through** | Persentase misi terlacak yang benar-benar kamu jalankan, ditampilkan sebagai tanda strip sampai data tersedia |
| **Statistik** | Grafik 7 hari dan 30 hari terakhir yang digambar tanpa dependensi, rata-rata XP per hari aktif, hari tersibuk, distribusi per kategori, total reroll dan chaos |
| **Rekap mingguan** | Misi, XP, dan streak terlihat langsung di Home |
| **Insight mingguan** | Apa kata riwayatmu tentang dirimu: dibandingkan minggu lalu, jam produktifmu, kategori yang sering kamu tinggalkan, rata-rata XP. Tidak menampilkan apa pun daripada menebak |
| **Pencarian riwayat** | Filter misi yang selesai berdasarkan judul atau kategori, lalu persempit berdasarkan tanggal (hari ini, 7 hari, 30 hari, semua) dan hasil |
| **Renungan misi** | Tambahkan catatan dan mood pribadi ke misi selesai, ikut tersimpan dalam cadangan |
| **Lakukan lagi** | Buka kembali misi katalog dari Riwayat tanpa langsung memberi XP sebelum diterima lagi |
| **Pencarian cepat** | Cari misi, riwayat, renungan, dan ide tersimpan dari satu sheet di Beranda |
| **Umpan balik kesulitan** | Nilai misi setelah dikerjakan, dan misi yang dinilai terlalu sulit berhenti ditawarkan |
| **Pencarian pencapaian** | Filter grid pencapaian berdasarkan judul atau deskripsi |
| **Celebration bingo** | Menyelesaikan satu garis bingo punya perayaannya sendiri |
| **Penampil jurnal** | Cari dan filter renungan berdasarkan mood atau tag, baca terbaru lebih dulu, ubah atau hapus dengan konfirmasi, sematkan favoritmu, dan lihat misi terkait |
| **Daftar suatu hari** | Kumpulkan hal yang ingin dicoba di Koleksi dan ubah salah satunya menjadi misi buatan |
| **Filter riwayat persisten** | Pencarian, rentang tanggal, hasil, dan urutan bertahan saat pindah tab dan bisa dikosongkan sekali ketuk |
| **Deep link berfilter** | Tautan internal membuka Riwayat dengan filter tanggal, hasil, atau kategori sudah terpasang |
| **Progres penguasaan** | Baris penguasaan kategori menunjukkan progres ke level berikutnya dan membuka riwayat terfilter saat diketuk |
| **Gelar kategori** | Baris penguasaan punya gelar dari Penasaran sampai Ahli |
| **Radar kategori** | Radar enam sumbu menampilkan kategori terkuatmu, dinormalisasi |
| **Hitung mundur bingo** | Kartu bingo menampilkan sisa hari dalam minggu dan progres menuju garis berikutnya |
| **Kalender bulanan** | Lihat hari-hari aktifmu di bulan berjalan |
| **Tab koleksi** | Tab keenam opsional yang mengumpulkan deck, bingo, penguasaan, kalender, dan renungan |
| **Tautan cepat** | Tautan internal tervalidasi berpindah antarbagian tanpa skema URL OS |
| **Transparansi data** | Riwayat menyebutkan berapa entri yang tersimpan dan berapa yang sedang kamu lihat, tanggal menampilkan tahun bila berbeda, dan favorit yatim bisa dibersihkan |

### Data dan Keamanan

| Fitur | Deskripsi |
|-------|-----------|
| **Undo** | Jendela 5 menit untuk memulihkan penyelesaian terakhir |
| **Undo penuh** | Undo 5 menit untuk misi, tantangan harian, langkah chain, dan misi kustom |
| **Cadangkan dan pulihkan** | Ekspor semua data lokal sebagai teks, pratinjau sebelum impor, pulihkan kembali (ramah ganti ponsel, tanpa akun) |
| **Ekspor CSV** | Bagikan riwayat penyelesaian sebagai file CSV |
| **Validasi cadangan** | Pemulihan diperiksa ukuran, kedalaman, dan nilai invalid sebelum diterapkan |
| **Pemulihan sekali parse** | Preview dan pemulihan memakai satu parse cadangan yang tervalidasi |
| **Pemulihan di luar thread UI** | Cadangan besar divalidasi di isolate latar sehingga UI tetap mulus |
| **Penulisan dibatch** | Undo dan pemulihan menyimpan key independen dalam satu putaran bersamaan |
| **Jendela undo** | Pilih jendela undo 5, 15, atau 30 menit |

### Pengingat dan Berbagi

| Fitur | Deskripsi |
|-------|-----------|
| **Pengingat harian** | Satu notifikasi per hari pada waktu pilihanmu, mati secara default |
| **Pengingat streak** | Notifikasi sekali kali saat streak terancam putus, opsional |
| **Jam senyap** | Jendela diam, bahkan melewati tengah malam, untuk pengingat harian |
| **Banner umur cadangan** | Pengingat halus di Beranda saat cadangan terakhir sudah sebulan |
| **Kartu bagikan** | Render misi mana pun menjadi kartu PNG 1080x1080, atau salin sebagai teks |
| **Laporan bulanan** | Bagikan PNG ringkasan misi, XP, streak, dan kategori teratas |
| **Notifikasi diarahkan** | Mengetuk pengingat membuka bagian yang sesuai lewat whitelist internal yang ketat |
| **Kanal terlokalisasi** | Label kanal notifikasi mengikuti bahasa aktif |

### Tampilan dan Nuansa

| Fitur | Deskripsi |
|-------|-----------|
| **Antarmuka Inggris dan Indonesia** | Bahasa Inggris secara default, ganti ke Bahasa Indonesia di Profile |
| **Tema terang dan gelap** | Gelap secara default, mode terang plus 5 warna aksen di Profile |
| **Umpan balik haptic** | Getaran kecil saat mengetuk dan menyelesaikan misi, bisa dimatikan |
| **Kontrol aksesibel** | Setiap tombol ikon punya label pembaca layar dan area sentuh 44x44, serta petunjuk sekali pakai |
| **Skala font sistem** | Mengikuti pengaturan ukuran teks Android dan mengalikannya dengan pilihan di aplikasi |
| **Kontras terukur** | Setiap warna teks, surface, dan accent diperiksa terhadap rasio WCAG lewat test |
| **Celebration berantre** | Momen XP, level up, dan achievement diputar bergantian |
| **Predictive back** | Gestur back Android beranimasi mengikuti sistem |
| **Teks besar teruji** | Beranda, Profil, Statistik, Koleksi, Pencapaian, Riwayat, dan mission sheet diuji pada skala teks 1.0, 1.3, dan 2.0 untuk overflow |
| **Kosakata haptic** | Pulsa berbeda untuk memulai fokus, menyelesaikan misi, dan menerima aksi |
| **Lokalisasi lengkap** | Semua teks mengikuti bahasa yang dipilih, dijaga audit otomatis |
| **Token desain** | Spacing, radius, tipografi, dan nilai permukaan berasal dari satu kit bersama |
| **Kurangi animasi menyeluruh** | Setiap animasi mengikuti pengaturan kurangi animasi di Profile |
| **Kartu bagikan bertema** | PNG yang dibagikan memakai palette tema aktif |
| **Filter bisa dilipat** | Filter riwayat menyatu dalam satu disclosure dengan jumlah filter aktif |
| **Chip undo persisten** | Undo tetap tampil di Beranda dengan hitung mundur sesuai jendela undo |

---

## Persyaratan

| Dependensi | Versi Minimum | Catatan |
|------------|---------------|---------|
| **Flutter** | 3.47 | Channel stable, hanya diperlukan untuk build dari source |
| **JDK** | 17 | Hanya diperlukan untuk build dari source |
| **Android SDK** | API 34+ | Hanya diperlukan untuk build dari source |
| **Ponsel atau emulator Android** | Android 8.0 (API 26) | Diperlukan untuk menjalankan aplikasi |

> [!TIP]
> Kalau kamu hanya ingin bermain, kamu tidak perlu Flutter, JDK, atau Android SDK. Unduh APK dari halaman [Releases](https://github.com/nekonaru/boredom/releases).

### Belum pernah memakai terminal? Mulai dari sini

<details>
<summary><b>Cara membuka terminal di Windows</b></summary>

1. Tekan tombol **Windows**, ketik `PowerShell`, lalu tekan **Enter**
2. Jendela biru akan terbuka. Di situlah kamu mengetik perintah
3. Setiap perintah `flutter ...` atau `git ...` di panduan ini diketik di jendela itu, diikuti **Enter**

</details>

---

## Instalasi

### Opsi A: Unduh APK (paling mudah)

1. Buka halaman [Releases](https://github.com/nekonaru/boredom/releases)
2. Unduh APK yang sesuai dengan perangkatmu (`app-arm64-v8a-release.apk` untuk kebanyakan ponsel modern, `app-armeabi-v7a-release.apk` untuk ponsel 32-bit yang lebih lama)
3. Buka di ponselmu, izinkan instalasi dari sumber tidak dikenal jika diminta

### Opsi B: Build dari source (untuk pengembangan / membaca atau mengubah kode)

#### 1. Ambil kode proyek

<details>
<summary><b>Saya sudah menginstal Git</b></summary>

```bash
git clone https://github.com/nekonaru/boredom.git
cd boredom
```

</details>

<details>
<summary><b>Saya belum punya Git</b></summary>

1. Buka halaman repositori di GitHub
2. Klik tombol hijau **`Code`**, pilih **`Download ZIP`**
3. Ekstrak ZIP ke folder pilihanmu
4. Di terminal, masuk ke folder hasil ekstrak, contohnya:

```bash
cd Downloads/boredom-main
```

</details>

#### 2. Instal dependensi dan verifikasi

```bash
flutter pub get
flutter analyze
flutter test
```

> [!IMPORTANT]
> `flutter analyze` harus melaporkan **No issues found** dan semua tes harus lulus.

Untuk ketiga langkah dalam satu perintah, jalankan `bash scripts/verify.sh`. Skrip ini menjalankan analisis, tes, dan build APK rilis.

#### 3. Build APK

```bash
flutter build apk --release --split-per-abi
```

Hasilnya ada di `build/app/outputs/flutter-apk/` (`app-arm64-v8a-release.apk` dan kawan-kawannya).

---

## Penggunaan

### Pertama kali dibuka

1. Baca janji satu barisnya, lalu lewati tiga langkah singkat: pilih mood dan tentukan apakah kamu mau pengingat harian
2. Di Beranda, ketuk orb dan katakan perasaanmu: lelah, gelisah, atau ingin otak jalan
3. Kerjakan misi pendek yang ditawarkan, lalu konfirmasi. Set filter lengkap muncul setelah beberapa kemenangan, atau langsung lewat Lainnya

### Penggunaan sehari-hari

- **Beranda** menyimpan aksi dan progres hari ini dalam dua zona tenang yang dibuka satu per satu
- Buka **Missions** untuk quest chain, misi kustom, favorit, filter, dan riwayat yang bisa dicari
- Cek **Stats** untuk grafik, bingo, penguasaan, radar, rekor pribadi, dan Wrapped
- Pakai **Collection** untuk deck, pertanyaan harian, kalender, dan daftar impianmu
- Ganti bahasa, atur jam senyap, atau cadangkan datamu dari **Profile**

---

## Bahasa Tampilan

Antarmuka aplikasi (menu, tombol, pesan, dan pengaturan) tersedia dalam **English** (default) dan **Bahasa Indonesia**.

1. Buka **Profile**
2. Di bawah **Language**, pilih **English** atau **Bahasa Indonesia**
3. Pilihanmu diingat antar sesi

---

## Struktur Proyek

```
boredom/
├── lib/
│   ├── main.dart                 # entry point, provider, MaterialApp + locale
│   ├── l10n/
│   │   └── app_strings.dart      # tabel Inggris (sumber utama) + Indonesia
│   ├── models/                   # Mission, UserProgress, CompletedMission, Achievement,
│   │                             # JournalEntry, SavedMission, WishItem, rank, pack
│   ├── providers/                # BoredomProvider (state game), LanguageProvider,
│   │                             # ThemeProvider (tema, aksen, gerak, skala font)
│   ├── screens/                  # Home, History, Stats, Achievements, Profile,
│   │                             # Collection, RootShell, Onboarding
│   ├── services/                 # katalog, generator, penyimpanan, backup + validasi,
│   │                             # pengingat, bingo, penguasaan, insight, jam hari, CSV
│   ├── utils/                    # tema dan palet, format tanggal, haptic
│   └── widgets/                  # kit desain, mission sheet, fokus, jurnal, grafik,
│                                 # section per gelombang, kontrol aksesibel
├── test/                         # suite unit dan widget: file regresi per versi,
│                                 # audit desain (kontras, token, gerak, skala teks)
│                                 # dan penguatan backup
├── assets/
│   └── icon/                     # sumber ikon aplikasi (PNG master + mipmap launcher)
├── android_res_extra/            # ikon launcher + splash yang dimasukkan ke APK oleh CI
├── .github/
│   └── workflows/
│       ├── build-apk.yml         # CI: analyze + build APK saat push dan pull request
│       └── release.yml           # rilis: tes + APK terpisah dilampirkan di setiap tag v*
├── scripts/
│   └── verify.sh                 # satu perintah: analyze, test, build APK rilis
├── pubspec.yaml
├── DESIGN.md                     # sistem desain: palette, tipografi, spasi, komponen, aturan
├── CHANGELOG.md                  # changelog (Inggris)
├── CHANGELOG.id.md               # changelog (Bahasa Indonesia)
├── LICENSE
├── README.md                     # dokumentasi utama (Inggris)
└── README.id.md                  # dokumentasi (Bahasa Indonesia)
```

---

## Pengembangan

### Menambah string baru untuk pengguna

1. Tambahkan pasangan EN/ID ke `lib/l10n/app_strings.dart` (Inggris dulu)
2. Jika itu konten katalog (misi, achievement, tantangan, langkah chain), tambahkan field `titleId`/`descriptionId` di sebelah field Inggrisnya
3. Gunakan lewat `context.str.yourKey` atau `localizedTitle(en: ..., id: ..., code: ...)`
4. Tidak perlu langkah codegen (`flutter gen-l10n` sengaja tidak dipakai, agar build tetap ringan)

---

## Pengujian

Unit test dan widget test mencakup kurva level, generator misi, lokalisasi, dan setiap gelombang fitur yang sudah rilis, plus audit desain untuk kontras, token, gerak, dan skala teks, serta penguatan backup terhadap input berbahaya.

Verifikasi statis sebelum setiap push:

```bash
flutter analyze
flutter test
```

| Pemeriksaan | Syarat |
|-------------|--------|
| `flutter analyze` | Harus melaporkan **No issues found** (nol error, nol warning) |
| `flutter test` | Semua tes harus lulus |

---

## Continuous Integration

| Workflow | Fungsi |
|----------|--------|
| `build-apk.yml` | Analyze dan build APK saat push dan pull request |
| `release.yml` | Tes dan lampirkan APK terpisah di setiap tag `v*` |

Ikon launcher dan splash dari `android_res_extra/` dimasukkan ke APK oleh CI.

Sumber ikon ada di `assets/icon/` (`icon.png` desain full-bleed 1024x1024, `icon_foreground.png` foreground adaptif). PNG master disalin ke `android_res_extra/` (`drawable/ic_launcher_foreground.png` + `launcher/mipmap-*/ic_launcher.png`), yang digambar ke dalam APK oleh workflow CI. `flutter_launcher_icons` bisa regenerate master dari `assets/icon/icon.png` yang sama.

---

## FAQ

<details>
<summary><b>Apakah datamu dikirim ke mana-mana?</b></summary>

Tidak. Semuanya (XP, level, streak, riwayat, achievement, misi kustom, favorit) disimpan secara lokal dengan SharedPreferences. Cadangan bekerja dengan menyalin teks, tidak pernah dengan mengunggah.

</details>

<details>
<summary><b>Saya ganti ponsel. Bagaimana memindahkan progres?</b></summary>

Buka **Profile**, ketuk **Export data**, simpan teks yang tersalin di tempat aman. Di ponsel baru, buka **Profile**, ketuk **Import data**, tempel teksnya.

</details>

<details>
<summary><b>Misi yang sama terus muncul?</b></summary>

Roll melewati misi yang diselesaikan dalam 7 hari terakhir bila ada alternatif. Jika semuanya baru saja diselesaikan, generator kembali ke fallback dengan baik, alih-alih tidak menampilkan apa pun.

</details>

<details>
<summary><b>Bagaimana cara mengganti bahasa?</b></summary>

Profile, bagian **Language**, pilih English atau Bahasa Indonesia. Bahasa Inggris adalah default.

</details>

---

## Penulis

<div align="center">

| [![Nicolas Dwi Dharma](https://github.com/github.png?size=100)](https://github.com/nekonaru) |
|:---:|
| **Nicolas Dwi Dharma** |
| [github.com/nekonaru](https://github.com/nekonaru) |

</div>

---

## Lisensi

Didistribusikan di bawah **Lisensi MIT**. Lihat [`LICENSE`](LICENSE) untuk informasi lebih lanjut.
