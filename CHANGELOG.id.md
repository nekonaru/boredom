# Changelog

## v12.0.0

Redesain visual menyeluruh: field guide menjadi jurnal lapangan editorial, dengan serif display, permukaan kertas berlapis, dock bawah kustom, dan motion yang tetap tenang.

## Fitur baru

- **Font display Fraunces.** Judul besar, judul halaman, angka hero, kartu misi, dan celebration kini memakai serif editorial yang dibundel; teks isi tetap memakai font UI yang ringkas.
- **Dock bawah mengambang.** Navigation bar bawaan diganti satu strip kertas dengan indikator aksen yang bergeser, ikon yang membesar, dan label yang tetap terbaca pada skala teks besar.
- **Hero dek misi.** Orb hero menjadi tumpukan kartu berlapis dengan tekstur titik ala buku lapangan, stempel dadu, dan feedback saat ditekan.

## Peningkatan

- **Palet lebih hangat dan dalam.** Ink, paper, dan raised paper disetel ulang di mode gelap, terang, dan hitam pekat, dan garis rambut diwarnai dari tinta agar tetap terlihat di mode terang.
- **Bahasa bentuk lebih lembut.** Semua radius naik satu tingkat, dari chip sampai sheet, dan kartu terbaca sebagai lembar kertas, bukan kotak abu-abu datar.
- **Satu suara editorial.** Header halaman, label bagian dengan garis aksen, zone, baris, chip, empty state, dan sheet kini memakai tata bahasa visual yang sama.
- **Kartu sekunder lebih datar.** Quest chain, ringkasan mingguan, insight mingguan, tantangan harian, dan grid pencapaian kini memakai baris bergaris rambut dan label editorial, bukan kartu bersarang.
- **Pesan status lebih terbaca.** Snackbar dengan warna semantik memilih label hitam atau putih dari warnanya, jadi pesan sukses hijau tetap terbaca.
- **Kartu share dengan suara baru.** Gambar share misi dan bulanan kini memakai font display, warna teks yang sadar palet di setiap tema, dan tata letak terukur yang tidak bisa tumpang tindih pada judul panjang.
- **Pindah tab lebih mulus.** Setiap tab tetap hidup saat berpindah, jadi posisi scroll bertahan, dan tab yang masuk memudar serta bergeser alih-alih me-remount seluruh stack.
- **Motion yang terasa fisik.** Kurva ease-out kuat, feedback mengecil saat tombol isi ditekan, track XP beranimasi, dan hero yang masuk dengan memudar, semuanya tetap mengikuti pengaturan kurangi gerak.
- **Onboarding didesain ulang.** Kartu ilustrasi berstempel, judul editorial, progres tersegmentasi, dan tombol utama bersama.

## v11.9.0

Emoji dekoratif terakhir di chrome menjadi ikon, dan pembaca layar berhenti mengumumkan dekorasi.

## Peningkatan

- **Quest chain, insight mood, dan Wrapped memakai ikon Material.** Emoji chrome yang tersisa hilang; emoji misi dan pencapaian tetap.
- **Emoji dekoratif disembunyikan dari pembaca layar.** Empty state dan celebration hanya mengumumkan teksnya, bukan ilustrasinya.

## v11.8.0

Pass desain terhadap sistem desain proyek sendiri: chrome memakai ikon sungguhan dan kedalaman dibuat jujur.

## Peningkatan

- **Ikon Material menggantikan emoji chrome.** Kartu metrik Statistik, statistik dan pengaturan Profil, ringkasan mingguan, filter cepat Beranda, dan onboarding kini memakai ikon tipis yang konsisten. Emoji misi, pencapaian, tantangan, dan pack tetap, karena itu konten.
- **Tanpa halo dekoratif.** Orb hero melepas glow tanpa offset, jadi kedalaman datang dari gradiennya saja.
- **Sistem desain tertulis.** `DESIGN.md` kini mencatat palette, skala tipografi, spasi, bentuk, komponen, dan aturan di baliknya, agar pekerjaan berikutnya tetap on brand.

## v11.7.0

Riwayat ikut tata letak tenang dan penjaga lokalisasi jadi lebih ketat.

## Peningkatan

- **Riwayat lebih tenang.** Favorit dan misi buatan kini terlipat ke baris disclosure, jadi layar terbuka pada daftar misi, bukan dinding panjang.
- **Audit lokalisasi lebih ketat.** Test kini juga menangkap panggilan `Text('literal')` langsung, celah yang pernah menyembunyikan satu baris Inggris hardcoded. Codebase lulus tanpa pelanggaran.

## v11.6.0

Grafik yang digambar kini bisa dibaca, dan baris Inggris hardcoded terakhir sudah hilang.

## Peningkatan

- **Grafik terbaca pembaca layar.** Radar kategori dan heatmap aktivitas menampilkan ringkasan teks berisi angka asli, bukan painter yang diam.
- **Ringkasan heatmap terlokalisasi.** Baris "365 hari aktivitas" kini mengikuti bahasa yang dipilih.
- **Disclosure filter mengumumkan status.** Baris filter Riwayat melaporkan terbuka atau tertutup seperti disclosure lain.

## v11.5.0

Aksesibilitas dan empty state mendapat sentuhan akhir.

## Peningkatan

- **Judul bagian adalah heading.** Pembaca layar kini bisa melompat antar bagian alih-alih membaca semuanya berurutan.
- **Haptic tab native.** Berpindah tab memberi klik seleksi singkat saat haptic aktif.
- **Empty state memberi jalan keluar.** Jurnal kosong membuka alur 60 detik, dan grid pencapaian yang terfilter membersihkan pencarian serta filter dengan satu ketuk.
- **Mission sheet masuk matriks skala teks.** Kini diuji pada 1.0, 1.3, dan 2.0 seperti layar utama.

## v11.4.0

Sentuhan akhir kecil di atas desain ulang.

## Peningkatan

- **Status terbuka diumumkan.** Pembaca layar kini mendengar apakah baris disclosure terbuka atau tertutup.
- **Chip undo tidak bisa overflow.** Pada ukuran teks sangat besar, labelnya terpotong dengan elipsis alih-alih merusak pill.
- **Emoji di chrome berkurang.** Header filter, peringatan streak, dan banner cadangan memakai ikon Material, sementara isi misi tetap memakai emoji.
- **Riwayat masuk matriks skala teks.** Lima layar plus Riwayat kini diperiksa pada 1.0, 1.3, dan 2.0.

## v11.3.0

Gelombang desain ulang selesai: layar terakhir ikut tata letak tenang dan semua teks accent terbaca.

## Peningkatan

- **Koleksi ikut zona.** Bingo dan penguasaan kategori kini di bawah satu baris Koleksi lainnya, bukan kartu terpisah.
- **Teks accent yang terbaca.** Teks berwarna accent brand kini memakai nada turunan yang memenuhi kontras 4.5:1 di semua tema, sementara fill, ikon, dan border tetap memakai warna brand asli. Sembilan belas titik teks diperbarui.

## v11.2.0

Gelombang desain ulang ditutup dengan jaring pengaman lebih luas dan bobot mati yang dibuang.

## Peningkatan

- **Matriks skala teks mencakup lima layar.** Beranda, Profil, Statistik, Koleksi, dan Pencapaian kini diuji pada 1.0, 1.3, dan 2.0, dan overflow header pencapaian yang ditemukan sudah diperbaiki.
- **Kode gerak mati dihapus.** Tiga helper animasi yang tidak terpakai dan widget-nya dihapus, menjaga kit tetap ringan.

## v11.1.0

Tata letak tenang menyebar ke seluruh aplikasi.

## Fitur baru

- **Disclosure bersama.** Satu komponen melipat ekor konten yang panjang menjadi satu baris, di tempat, dengan buka-tutup beranimasi.

## Peningkatan

- **Statistik lebih pendek.** Bingo, penguasaan, radar, rekor, insight mood, dan Wrapped kini di bawah satu baris Statistik lainnya, bukan enam kartu bertumpuk.
- **Profil lebih pendek.** Navigasi, kategori yang dibisukan, dan kategori buatan terlipat ke Pengaturan lainnya, sementara cadangan, tentang, dan reset tetap terlihat.

## v11.0.0

Beranda didesain ulang agar tenang: fiturnya sama, kebisingannya jauh berkurang.

## Fitur baru

- **Tata letak zona.** Beranda mengelompokkan isinya ke zona Hari ini dan Progres berisi baris ringkas, dan membuka satu baris saja setiap kali.
- **Baris identitas.** Peringkat, streak, jumlah selesai, dan token dalam satu baris tenang, bukan chip header plus kartu statistik.
- **Komponen zona bersama.** `AppKit.zone` dan `AppKit.row` memberi semua layar permukaan pengelompokan yang sama.

## Peningkatan

- **Kartu yang bersaing berkurang.** Tantangan harian, ritual, weekly challenge, prompt, rekap minggu, rencana, kenangan, dan insight kini berupa baris yang bisa dibuka inline.
- **Hero lebih tenang.** Bayangan orb lebih lembut dan pulse berulang dihapus, jadi gerak terjadi sekali, bukan terus-menerus.
- **Tidak ada yang dihapus.** Semua fitur tetap terjangkau dengan membuka barisnya.

## v10.1.0

Catatan dan daftar impianmu kini benar-benar milikmu.

## Fitur baru

- **Tag jurnal.** Beri label pada renungan dengan hingga lima tag, lihat di kartu, dan cari berdasarkan tag.
- **Renungan disematkan.** Sematkan renungan agar tetap di atas jurnalmu.
- **Daftar suatu hari.** Kumpulkan hal yang ingin dicoba di Koleksi, lalu ubah salah satunya menjadi misi buatan dengan satu ketuk.

## Peningkatan

- **Semua ikut tersimpan.** Tag, sematan, dan daftar impian masuk ke cadangan, dan entri lama tanpa data itu tetap termuat.

## v10.0.0

Menemukan sesuatu dan memberi tahu aplikasi apa yang berhasil jadi lebih mudah.

## Fitur baru

- **Pencarian global.** Satu kotak kini mencari misi, riwayat, renungan, dan ide tersimpan, dengan tiap kelompok hasil berlabel dan bisa diketuk.
- **Pencarian pencapaian.** Filter grid pencapaian berdasarkan judul atau deskripsi.
- **Umpan balik kesulitan.** Nilai misi sebagai terlalu mudah, pas, atau terlalu sulit, dan nilai itu ikut tersimpan. Misi yang kamu nilai terlalu sulit berhenti ditawarkan sampai kamu menilainya lebih baik.
- **Celebration garis bingo.** Menyelesaikan satu garis bingo kini punya perayaannya sendiri.

## v9.2.0

Aplikasi kini terbukti tetap rapi di ukuran teks terbesar yang didukung Android, dan aksi singkat terasa pas di tangan.

## Peningkatan

- **Matriks skala teks.** Test otomatis merender Beranda dan Profil pada 1.0, 1.3, dan 2.0 dan gagal bila ada overflow, dan orb hero kini membatasi teks dekoratifnya alih-alih rusak.
- **Kosakata haptic.** Memulai atau menjeda timer fokus memberi ketukan, sedangkan menyelesaikan misi atau sesi fokus memberi pulsa yang lebih kuat, semuanya mengikuti pengaturan haptic.

## v9.1.0

Aplikasi kini berperilaku seperti aplikasi Android yang dipulihkan dengan baik: satu jam, satu tata letak, dan state yang bertahan dari kematian proses.

## Fitur baru

- **Restorasi tab.** Setelah Android mematikan proses, aplikasi terbuka kembali di tab terakhirmu.

## Peningkatan

- **Satu jam perubahan hari.** Satu timer tengah malam dan satu pengamat resume melayani Beranda, Riwayat, dan Statistik, jadi tidak ada layar yang menampilkan data kemarin.
- **Lebar tablet di semua layar.** Riwayat, Statistik, Profil, Koleksi, dan Pencapaian kini memakai kolom terpusat yang nyaman dibaca seperti Beranda.

## v9.0.0

Bahasa visual kini diukur, bukan hanya dipilih, dan celebration berbaris rapi alih-alih menumpuk.

## Fitur baru

- **Audit kontras.** Test menghitung rasio WCAG untuk setiap warna teks, surface, dan accent, lalu palette diperbaiki di titik yang gagal.
- **Teks accent yang terbaca.** Teks berwarna accent kini memakai nada turunan yang mencapai 4.5:1, dan label tombol memilih yang lebih kuat antara hitam atau putih.
- **Accent tema terang lebih pekat.** Di atas putih, warna brand digelapkan secukupnya agar tetap terlihat sebagai grafis.
- **Antrean celebration.** Momen XP, level up, dan achievement diputar bergantian, bukan menumpuk dua kartu dan dua konfeti.

## Peningkatan

- **Orb hidup.** Hero bernapas pelan dan menekan saat disentuh, keduanya berhenti saat reduce motion.
- **Splash senada.** Latar peluncuran Android memakai latar aplikasi, tanpa kilasan warna saat dibuka.

## v8.4.0

Audit membuat aplikasi berperilaku lebih native seperti aplikasi Android dan memastikan setiap penulisan aman.

## Peningkatan

- **Ukuran font sistem dihormati.** Skala teks Android kini dikalikan dengan pilihan di aplikasi, bukan menggantikannya, dengan batas agar tata letak tetap aman.
- **Predictive back aktif.** Gestur back Android beranimasi mengikuti sistem, di manifest debug maupun rilis.
- **Setiap aksi ditunggu.** Menyelesaikan onboarding, menghapus misi buatan, meninggalkan chain, mereset progres, dan mengubah skala font kini menuntaskan penulisan sebelum UI berpindah.
- **Mode fokus lengkap.** Kini menampilkan checklist langkah yang sama dengan mission sheet, jadi langkah bisa dicentang saat fokus.
- **Pertanyaan harian di Koleksi.** Prompt renungan bisa diakses dari Beranda dan tab Koleksi.
- **Rebuild lebih hemat.** Journal sheet hanya berlangganan ke jurnal dan state coachmark yang benar-benar dirender.

## v8.3.0

Kategorimu mendapat kepribadian dan bentuk yang benar-benar terlihat.

## Fitur baru

- **Gelar kategori.** Baris penguasaan kini menampilkan gelar di samping level, dari Penasaran sampai Ahli, dalam dua bahasa.
- **Radar kategori.** Radar enam sumbu di Statistik menampilkan kategori terkuatmu yang dinormalisasi satu sama lain.

## v8.2.0

Pengingat jadi lebih tenang dan datamu punya jaring pengaman yang terlihat.

## Fitur baru

- **Jam senyap.** Atur jendela, bahkan yang melewati tengah malam, saat pengingat diam, dan jadwal langsung menyesuaikan saat diubah.
- **Banner umur cadangan.** Beranda mengingatkan dengan halus saat cadangan terakhir sudah sebulan, dengan pintasan ke Profil.

## Peningkatan

- **Jam senyap ikut dicadangkan.** Jendelanya tersimpan bersama pengaturanmu, jadi ponsel baru tetap tenang.

## v8.1.0

Catatanmu mulai memberi balik: kenangan, pertanyaan harian, rekor, dan Wrapped yang bisa dibagikan.

## Fitur baru

- **Hari ini di masa lalu.** Penyelesaian dari tanggal yang sama seminggu, sebulan, atau setahun lalu muncul lagi di Beranda.
- **Pertanyaan harian.** Satu prompt renungan bilingual per hari, dijawab satu baris dan tersimpan di jurnal.
- **Rekor pribadi.** Streak terpanjang, hari tersibuk, dan jam favorit dalam satu kartu Statistik.
- **Insight suasana hati.** Kategori yang paling sering membuatmu merasa bagus, dari jurnalmu sendiri.
- **Wrapped Boredom.** Ringkasan tahunan singkat berisi hal nyata, kategori teratas, dan peringkat, bisa dibagikan sebagai teks.

## v8.0.0

Mengerjakan misi mendapat fokus yang layak, dan memilih misi jadi lebih mudah.

## Fitur baru

- **Mode fokus.** Timer layar penuh untuk misi aktif dengan cincin progres, mulai, jeda, dan lanjutkan, serta penyelesaian satu ketuk.
- **Kartu muncul.** Kartu misi muncul dengan skala dan fade singkat, tidak lagi mendadak.
- **Swipe pintas.** Geser kanan untuk menerima dan kiri untuk ganti ide di mission sheet, tombol tetap tersedia.
- **Rencana sesi.** Antrekan hingga tiga misi pendek untuk satu jam ke depan di deck Plan, lalu jalankan satu per satu.
- **Pilih mana.** Dua misi berdampingan saat kamu ragu, dan yang kamu pilih langsung dimulai.

## v7.3.0

Gelombang desain ulang ditutup dengan hero khas dan tata letak yang tetap rapi di tablet.

## Fitur baru

- **Orb khas.** Beranda dipimpin satu aksi bulat besar, bukan kartu lain, dan tersedia sebagai tombol yang aksesibel.
- **Tata letak tablet.** Konten tetap menjadi kolom yang nyaman dibaca di layar lebar, tidak melar sampai tepi.

## v7.2.0

Aplikasi kini mengingat siapa kamu dan memberi alasan untuk kembali.

## Fitur baru

- **Identitas peringkat di Beranda.** Peringkat saat ini dan XP menuju berikutnya terlihat tanpa membuka Profile.
- **Kartu lanjutkan.** Misi yang masih berjalan antar tab cukup satu ketukan, tidak hilang.
- **Pengingat sesuai waktu.** Nudge harian menyesuaikan jam tayangnya: pagi, siang, sore, atau malam, dalam bahasamu.
- **Minggu bisa dibagikan.** Rekap mingguan bisa dibagikan sebagai teks berisi hal nyata, misi, dan XP.

## v7.1.0

Aplikasi mulai menunjukkan apa yang benar-benar berhasil untukmu, dan menanyakan satu hal jujur setelah setiap kemenangan.

## Fitur baru

- **Renungan setelah aksi.** Setelah menyelesaikan misi pendek, satu pertanyaan menanyakan perasaanmu, dengan catatan satu baris opsional yang tersimpan di jurnal.
- **Memori preferensi.** Kartu misi menjelaskan kenapa sesuatu cocok, berdasarkan kategori yang benar-benar kamu selesaikan, dan diam sampai ada bukti jujur.
- **Generator lebih pintar.** Misi yang dua kali atau lebih kamu lewati berhenti ditawarkan, diturunkan dari riwayat tanpa state baru.
- **Ringkasan mingguan berbasis hasil.** Rekap mingguan kini menyebut berapa hal nyata yang kamu lakukan minggu ini, bukan hanya XP dan streak.

## v7.0.0

Menit pertama dibangun ulang di sekitar satu kemenangan nyata, bukan tur fitur.

## Fitur baru

- **Alur 60 detik.** Ketuk hero, pilih perasaanmu, dapatkan satu misi pendek, mulai timer bila mau, lalu konfirmasi dengan satu ketukan.
- **Beranda bertahap.** Pengguna baru melihat hero dan statistik hari ini. Pack, deck, bingo, ritual, dan insight muncul setelah lima kemenangan nyata atau saat mengetuk Lainnya.
- **Onboarding fokus.** Tiga langkah yang menyebut manfaat, menanyakan satu preferensi nyata, menawarkan pengingat, lalu menyerahkan ke misi sungguhan.

## Peningkatan

- **Tanpa tekanan streak untuk pengguna baru.** Peringatan streak terancam disembunyikan sampai aplikasi punya riwayat.
- **Celebration lebih aman.** Overlay konfeti membaca pengaturan gerak dan tema tanpa melanggar assertion debug.

## v6.3.0

Aplikasi kini berperilaku seperti warga Android yang baik: notifikasi membuka tempat yang tepat, dan bilah sistem mengikuti tema.

## Fitur baru

- **Tap notifikasi diarahkan.** Mengetuk pengingat harian membuka Beranda dan pengingat streak membuka Misi, lewat whitelist internal yang ketat tanpa skema URL OS.
- **Kanal notifikasi terlokalisasi.** Label kanal mengikuti bahasa aktif dan pengingat pindah ke kanal yang benar saat bahasa diganti.
- **Panduan izin yang jelas.** Saat Android memblokir notifikasi, aplikasi menjelaskan di mana mengizinkannya alih-alih gagal diam.

## Peningkatan

- **Level Android dipatok.** CI menetapkan minimum Android 8.0 (API 26) dan target API 34 secara eksplisit, sesuai janji README.
- **Pengingat streak ikut saklar.** Mematikan pengingat juga menghapus nudge streak sekali jalan, dan ganti bahasa menjadwalkannya ulang alih-alih meninggalkannya di bahasa lama.
- **Cadangan dimatikan.** Manifest Android menonaktifkan backup cloud dan ADB untuk state permainan lokal.
- **Bilah sistem bertema.** Ikon status bar dan navigation bar mengikuti tema terang, gelap, dan benar-benar hitam.

## v6.2.0

Pemulihan besar tidak lagi membuat UI tersendat, penulisan storage dibatch, dan startup hanya memuat sekali.

## Peningkatan

- **Parsing cadangan di luar UI thread.** Import memvalidasi payload di isolate latar, jadi cadangan besar tidak lagi menjatuhkan frame.
- **Penulisan storage dibatch.** Undo dan import menulis key independen dalam satu putaran bersamaan, bukan banyak berurutan.
- **Satu load saat startup.** Panggilan `init()` bersamaan bergabung ke satu load, dan restore saat startup menunggu load selesai agar tidak tertimpa.
- **Penulisan jurnal aman saat startup.** Menulis atau menghapus renungan saat aplikasi masih memuat tidak bisa hilang lagi.
- **Audit konfigurasi.** Test kini memastikan action CI tetap ter-pin, receiver tetap non-exported, permission tetap minimal, dan build rilis tetap di-obfuscate.

## v6.1.0

Alurnya lebih rapi: filter bisa dilipat, undo tetap terlihat, dan aplikasi langsung tampil dalam bahasa serta tema yang benar di frame pertama.

## Fitur baru

- **Filter riwayat bisa dilipat.** Chip tanggal, hasil, dan urutan menyatu dalam satu disclosure dengan badge filter aktif dan tombol hapus.
- **Chip undo persisten.** Setelah menyelesaikan misi, chip undo dengan hitung mundur langsung tetap tampil di Beranda selama jendela undo mengizinkan.
- **Lebih banyak petunjuk sekali pakai.** Coachmark kini menjelaskan chip undo dan penampil renungan selain mission pack.
- **Startup atomik.** Bahasa, tema, dan progres dimuat sebelum frame pertama, tanpa kilasan tampilan atau bahasa default.

## Peningkatan

- **Sheet konsisten.** Mission sheet memakai grabber, radius, dan safe area yang sama dengan semua modal lain.

## v6.0.0

Aplikasi mendapat bahasa desain yang seragam dan satu sistem animasi yang mengikuti pengaturan kurangi animasi di semua tempat.

## Fitur baru

- **Token desain bersama.** Spacing, radius, tipografi, dan nilai permukaan berasal dari satu kit dan diperiksa audit otomatis.
- **Kurangi animasi menyeluruh.** Celebration, langkah, pulse, dan animasi masuk mengikuti pengaturan di Profile.
- **Kartu bagikan bertema.** PNG yang dibagikan kini memakai palette aktif, bukan warna tetap.
- **Tipografi konsisten.** Tema menerapkan skala token pada judul, teks isi, dan keterangan.

## v5.8.0

Startup lebih ringan, cadangan diparse sekali, dan action CI di-pin.

## Peningkatan

- **Layar dibuat saat dibuka.** Tab dibuat saat pertama dikunjungi lalu disimpan, sehingga startup tidak membangun keenam layar sekaligus.
- **Parsing cadangan sekali jalan.** Preview dan pemulihan memakai satu parse tervalidasi, cadangan lama tetap diterima.
- **Action CI di-pin.** Setiap GitHub Action di-pin ke commit SHA.
- **Verifikasi satu perintah.** `bash scripts/verify.sh` menjalankan analisis, tes, dan build APK rilis.

## v5.7.0

Renungan, riwayat, dan koleksi diperdalam tanpa menambah layar baru.

## Fitur baru

- **Renungan bisa diubah.** Cari dan filter renungan berdasarkan mood, ubah catatan, hapus dengan konfirmasi, dan lihat judul misi terkait.
- **Filter riwayat persisten.** Pencarian, rentang tanggal, hasil, dan urutan kini bertahan saat pindah tab dan bisa dikosongkan sekali ketuk.
- **Deep link berfilter.** Tautan internal bisa membuka Riwayat dengan filter tanggal, hasil, atau kategori sudah terpasang.
- **Progres penguasaan.** Baris penguasaan kategori menampilkan progres ke level berikutnya dan membuka riwayat terfilter saat diketuk.
- **Hitung mundur bingo.** Kartu bingo menampilkan sisa hari dalam minggu dan progres menuju garis berikutnya.

## v5.6.0

Setiap layar yang sudah ada kini mengikuti bahasa pilihan dan semua tombol ikon bisa dijangkau.

## Peningkatan

- **Lokalisasi lengkap.** Layar gagal baca data, coachmark, defaults Profile, pin pencapaian, dan petunjuk kategori kini mengikuti bahasa aktif.
- **Tombol ikon aksesibel.** Semua tombol ikon tersisa kini punya label pembaca layar dan area sentuh minimal 44x44.
- **Audit lokalisasi.** Test gagal bila teks Inggris multi kata muncul lagi di slot UI di luar tabel string.
- **Judul pencapaian berbeda.** Pencapaian reroll 50 dan 100 tidak lagi memakai judul yang sama.

## v5.5.0

Gelombang ditutup dengan tab koleksi opsional dan tautan internal antarbagian.

## Fitur baru

- **Tab koleksi opsional.** Aktifkan tab keenam yang mengumpulkan deck, kalender aktivitas, bingo, penguasaan kategori, dan renungan.
- **Deep link internal.** Tautan cepat di Profile berpindah antarbagian lewat router dalam aplikasi yang tervalidasi, tanpa skema URL OS.

## v5.4.0

Cadangan mendapat validasi ketat, undo mendapat pengaturan, dan aplikasi mendapat petunjuk sekali pakai serta aksesibilitas yang lebih baik.

## Fitur baru

- **Cadangan versi 3 dengan validasi.** Pemulihan diperiksa untuk ukuran, kedalaman, bentuk, dan nilai mustahil sebelum diterapkan. Cadangan versi 1 dan 2 tetap bisa dipulihkan.
- **Pengaturan jendela undo.** Pilih jendela undo 5, 15, atau 30 menit di Profile; tetap tersimpan setelah restart dan ikut dalam cadangan.
- **Coachmark sekali pakai.** Petunjuk singkat menjelaskan mission pack saat filter pertama kali terlihat. Petunjuk yang ditutup tidak muncul lagi.
- **Tombol ikon aksesibel.** Aksi di header kini punya label pembaca layar yang jelas dan area sentuh minimal 44x44.

## v5.3.0

Boredom mengubah rutinitas menjadi ritual, dengan tantangan mingguan, bingo, dan tampilan renungan yang lebih lengkap.

## Fitur baru

- **Bonus misi pertama.** Misi aktif pertama tiap hari kalender memberi bonus XP kecil.
- **Tantangan mingguan.** Salah satu dari tiga tantangan bergilir per minggu ISO, masing-masing terkait kategori dengan hadiah lebih besar.
- **Bingo Boredom.** Kartu kategori 3x3 untuk minggu ini, ditandai oleh penyelesaianmu, dengan delapan baris yang mungkin.
- **Penampil jurnal.** Baca semua renungan di satu tempat, terbaru lebih dulu, lengkap dengan label mood.
- **Penguasaan kategori.** Lihat level penguasaan untuk kategori yang paling sering kamu mainkan di Stats.
- **Kalender aktivitas bulanan.** Grid tujuh kolom per hari untuk bulan berjalan di Stats.
- **Filter achievement.** Tampilkan semua, yang terbuka, atau yang terkunci.
- **Ekspor CSV.** Bagikan riwayat penyelesaian sebagai file CSV lewat sheet berbagi yang sudah ada.
- **Pratinjau impor.** Konfirmasi isi cadangan sebelum mengganti data saat ini.

## Perbaikan bug

- **Ekspor CSV tidak lagi mengevaluasi formula.** Field yang diawali `=`, `+`, `-`, atau `@` diberi awalan apostrop sebelum diekspor.

## v5.2.0

Boredom mendapat mission pack, deck, ekonomi reroll yang lebih dalam, dan cadangan yang lebih lengkap.

## Fitur baru

- **Mission pack.** Empat pack tematik dengan 12 misi baru mengarahkan roll pada mood atau tujuan tertentu.
- **Tiga kategori baru.** Misi micro, commute, dan bedtime dengan sembilan entri baru serta teks Bahasa Indonesia lengkap.
- **Filter kesulitan.** Persempit roll ke bintang satu sampai lima, dengan fallback aman bila tidak ada yang cocok.
- **Mission deck.** Kelompokkan misi tersimpan ke dalam deck, ubah nama atau pindahkan, lalu roll satu deck penuh.
- **Token reroll.** Milestone streak memberi reroll tambahan di atas tiga harian, maksimal lima token.
- **Catatan mood.** Mood yang dipilih sebelum roll kini ikut tersimpan bersama penyelesaian dan tampil di sheet misi.
- **Haptic berbeda.** Menerima misi kini terasa berbeda dari ketukan biasa.

## Peningkatan

- **Cadangan lebih lengkap.** Pengaturan haptic, status onboarding, dan preferensi default kini ikut tercadangkan.
- **Celah lokalisasi diperbaiki.** String yang sebelumnya jatuh ke Bahasa Inggris kini diterjemahkan, dan string insight yang rusak diperbaiki.
- **Roll kategori mengikuti aturan yang sama.** Roll dari insight kini mematuhi musim, chaos, riwayat terbaru, dan dislike.

## v5.1.0

Lebih banyak cara mengatur misi, mengingat rasanya, dan membagikan progresmu.

## Fitur baru

- **Renungan misi.** Tambahkan catatan singkat dan mood ke misi selesai dari Riwayat. Catatan bersifat pribadi dan ikut tersimpan lewat backup dan restore.
- **Waktu hari.** Pilih pagi, siang, sore, atau malam untuk menyesuaikan panjang misi dengan jammu.
- **Hanya favorit.** Batasi roll pada misi yang kamu simpan, dengan fallback aman bila belum ada.
- **Lakukan lagi.** Buka kembali misi katalog dari Riwayat tanpa langsung memberi XP sebelum kamu terima lagi.
- **Pencarian cepat.** Cari misi dan riwayat dari satu sheet di Beranda, lalu langsung roll hasilnya.
- **Kartu laporan bulanan.** Bagikan PNG ringkasan misi, XP, streak, dan kategori teratas.
- **Cincin follow-through.** Indikator lingkaran menggantikan kartu persentase polos di Stats.
- **Boss battle chain.** Rantai misi kini menampilkan sisa HP yang turun animasi tiap langkah.
- **Aksi insight.** Insight kategori yang paling sering ditinggalkan punya tombol untuk langsung roll satu misi dari kategori itu.
- **Pengingat streak.** Saat pengingat aktif dan streak terancam, notifikasi sekali kali mengingatkanmu menjaganya.

## v5.0.0

Boredom mendapat fondasi baru: empat mode tema, pengalaman pertama yang lebih tenang, dan animasi yang menghormati perangkatmu.

## Fitur baru

- **Empat mode tema.** Pilih sistem, terang, gelap, atau hitam AMOLED. Pilihan lama otomatis dimigrasikan.
- **Ukuran teks.** Skala kecil, normal, dan besar berlaku di seluruh aplikasi dan tersimpan antar peluncuran.
- **Onboarding interaktif.** Lima langkah singkat membiarkanmu memilih mood, me-roll misi asli, menerima contoh, dan mengaktifkan pengingat harian.
- **Urutan riwayat.** Urutkan misi selesai berdasarkan terbaru, terlama, atau XP terbesar.
- **Empty state beraksi.** Riwayat yang kosong kini menawarkan tombol untuk langsung me-roll misi.
- **Peringkat Boredom.** Lima tingkat kosmetik dari perunggu hingga mitik, dihitung dari total XP dan ditampilkan di Profile.
- **Heatmap setahun.** Grid aktivitas 365 hari di Stats yang menunjukkan konsistensimu saat disentuh.
- **Perayaan naik level.** Menembus level kini punya momen confetti tersendiri dengan gelar absurd yang baru.
- **Sematkan achievement.** Pasang hingga tiga achievement agar mudah dilihat, dan tetap tersimpan lewat backup dan restore.

## Peningkatan

- **Token desain bersama.** Tipografi, spasi, radius, dan durasi animasi kini ada di satu tempat agar layar tetap konsisten.
- **Animasi lebih halus.** Perpindahan tab mengikuti arah, XP dan grafik masuk dengan animasi, serta chip dan skeleton memakai satu bahasa animasi.
- **Pengaturan kurangi animasi.** Aplikasi mengikuti pengaturan sistem dan memungkinkanmu memaksa animasi lebih lembut di Profile.
- **Kartu bagikan bilingual.** Kartu yang dihasilkan memakai bahasa aktif, bukan selalu Inggris.
- **Dokumentasi jujur.** Angka README kini cocok dengan 64 misi dan 35 achievement yang sebenarnya ada di kode.

## Perbaikan bug

- **Achievement yang dilewati tidak bocor.** Menyelesaikan tantangan harian kini membersihkan daftar achievement sementara, seperti Home dan History.
- **Pemetaan kategori misi kustom.** Misi kustom yang kategorinya cocok dengan kategori bawaan kini masuk ke kategori itu di statistik.
- **Animasi tidak crash saat ketuk.** Pembacaan reduced motion tidak lagi berlangganan dari handler tombol.

## v4.4.0

Langkah misi akhirnya merespons setiap ketukan, dan setiap kemenangan kini hadir dengan perayaan confetti.

## Fitur baru

- **Perayaan confetti saat sukses.** Menyelesaikan misi kini meledakkan overlay confetti berisi XP yang didapat, achievement yang baru terbuka, dan tombol Undo, menggantikan snackbar polos sebelumnya.
- **Animasi unlock achievement.** Membuka achievement baru menampilkan kartu perayaan animasinya sendiri, bukan sekadar snackbar teks.

## Peningkatan

- **Checkbox langkah misi lebih jelas.** Kotak langkah kini terbaca sebagai checkbox sungguhan: kotak membulat kosong yang terisi hijau dengan centang pop, dan seluruh baris bisa diketuk dengan riak.
- **Animasi langkah lebih halus.** Isi checkbox, teks dicoret, progress bar, dan counter `x / 3 langkah` kini beranimasi dengan kurva lebih lembut sehingga checklist tidak lagi terasa kaku.
- **Umpan balik semua-langkah-tuntas.** Menyelesaikan langkah terakhir membuat kartu menyala hijau dan banner "Semua langkah selesai!" masuk, serta tombol finish berubah label secara langsung.

## Perbaikan bug

- **Checkbox langkah misi tidak bisa diketuk.** Checklist membaca state provider tanpa subscribe, jadi menekan kotak tidak menghasilkan perubahan apa pun; kini ia rebuild di setiap ketukan dan tombol finish berubah begitu semua langkah tuntas.

## v4.3.0

Misi sekarang interaktif, dengan langkah-langkah nyata di dalam sheet, dan layar inti lebih tenang serta konsisten.

## Fitur baru

- **Langkah misi interaktif.** Setiap misi sekarang punya tiga sublangkah konkret yang sesuai dengan isi misi; progress ditampilkan sebagai checklist hidup di dalam mission sheet sehingga menyelesaikan tugas tidak pernah terasa seperti tebak-tebakan.
- **Indikator progress misi.** Sheet menampilkan progress bar animasi dan counter `x / 3 langkah`, serta berubah menjadi tombol hijau "SELESAIKAN MISI" begitu semua langkah tuntas.
- **Onboarding diperbarui.** Setiap halaman sekarang menggunakan halo radial berwarna akses di belakang maskot dan indikator progress yang melebar secara animasi, bukan tiga titik statis.
- **Kartu hero Profile.** Level, XpBar, jumlah misi, streak, total XP, dan reroll harian sekarang ada di satu kartu hero yang terkompactasi, dengan token beku di kartu berikutnya.

## Peningkatan

- **Home lebih bersih.** Empat baris filter dan dua toggle digabung menjadi satu kartu "Mission filters" yang bisa dibuka dan ditutup, sehingga tombol utama tidak lagi tenggelam oleh kontrol yang banyak.
- **Stats lebih sunyi.** Bagian duplikat "XP per category" dihapus; tone permukaan gelap digantikan warna yang sedikit lebih terang sehingga kartu terbaca sebagai lapisan terpisah.
- **Border kartu default.** Semua kartu di seluruh aplikasi sekarang membawa border tipis secara default, sehingga kartu terlihat berbeda pada tema gelap maupun terang tanpa kode tambahan per layar.
- **Release notes dan changelog digenerate otomatis** dari file ini dan twin Indonesiannya, dalam format bilingual yang identik, sehingga setiap rilis historis tetap sinkron.

## Perbaikan bug

- **Layar hitam setelah accept misi.** Sheet dulu memanggil `pop()` saat submit sementara build() juga menjadwalkan pop, sehingga sheet tertutup dua kali dan pemain terlempar keluar dari route stack; sekarang sheet menutup dirinya sendiri tepat satu kali.

## v4.2.2

Ikon peluncur baru dari tangan kreator proyek ini hadir bersama pipeline ikon yang terdokumentasi sepenuhnya.

### Ditambahkan

- **Desain ikon baru.** Latar gelap dengan spiral gradasi warna toska ke oranye dan bintang, identitas visual baru aplikasi ini.
- **Pipeline ikon launcher adaptif.** Adaptive background dan foreground sekarang dikomit sebagai PNG di `android_res_extra/` dan disalin oleh workflow CI, sehingga desain baru ikut di setiap build CI (termasuk ikon untuk API di bawah 26).

#
## v4.2.1

Branding default Flutter digantikan dengan dadu gradien ungu, pola pip, dan huruf B Boredom.

### Ditambahkan

- **Desain ikon baru.** Latar gradien ungu dengan white die, sudut melengkung, pola pip "5", dan lettermark huruf "B" Boredom.
- **Pipeline ikon launcher.** Menambahkan `flutter_launcher_icons` dengan PNG master dan generasi adaptive icon untuk Android; sumber vector di `android_res_extra/` diperbarui agar sesuai artwork baru.

#
## v4.2.0

Sepuluh misi Daily Wellness baru berhambatan rendah dan tampilan Beranda yang lebih tenang.

## Fitur baru

- **Misi Harian Kesehatan (Daily Wellness).** 10 misi baru dengan gaya
  rendah (nafas dalam, syukur, cek air, rencana besok, telepon keluarga,
  buruan hijau, baca satu halaman, duduk taman, siram tanaman) yang
  sebenarnya bisa dilakukan siapa saja.
- **Transisi tab lebih smooth.** Animasi cross-fade saat berpindah
  antara Beranda, Riwayat, Statistik, Pencapaian, dan Profil.
- **Pulse pada tombol utama.** Tombol "Misi Bosan" / "Acak Bebasnya"
  berkedip pelan agar pengguna baru melihatnya.

## UI Disederhanakan

- **Beranda dibersihkan.** Streak, token beku, dan misi minggu ini
  sekarang berbagi satu kartu statistik ringkas daripada empat blok
  terpisah. Weekly Insights dipindah ke bawah supaya tidak merempet
  tindakan utama.

## Optimisasi

- **Pengambilan katalog misi O(1).** `missionById()` sekarang pakai
  cached Map bukan scan linear, jadi riwayat dan inbox lebih cepat
  render seiring data bertambah.
- **Tulisan lokal bersamaan.** Penyimpanan progres, riwayat, tantangan
  harian, dan rantai quest sekarang berjalan paralel di mana
  independen.
- **Pembersih timer.** Timer tengah malam dan pulse di Beranda
  dibatalkan saat dispose (mengatasi pending-timer pada test).

## Perbaikan bug

- **Waktu pengingat di Profil** tidak lagi menampilkan spasi aneh
  antara jam dan menit (`07:30`, bukan `07: 30`).
- **Tile misi buatan** tidak lagi punya tombol edit duplikat.
- **Weekly Insights** tidak lagi mem-watch seluruh provider, jadi
  perubahan tema atau filter tidak membangun ulang seluruh halaman
  Beranda.

## v4.1.0

Filter misi favoritmu sekarang bisa disimpan sebagai preferensi persisten di Profile.

## Fitur baru

- **Default pilihan di Profil.** Pilih suasana, anggaran waktu, lokasi,
  dan tingkat energi biasamu dari bagian baru di Profil. Otomatis
  diterapkan pada roll pertama setiap sesi baru.

## Optimisasi

- **Default tersimpan lintas restart.** Filter pilihanmu disimpan ke
  penyimpanan lokal, sehingga bertahan saat aplikasi di-restart dan
  perangkat di-reboot.

## v4.0.0

Roll pertama setiap sesi sekarang menghormati preferensi tersimpan milikmu.

## Fitur baru

- **Default pribadi.** Preferensi suasana, waktu, lokasi, dan energimu
  disimpan dan diterapkan pada roll pertama setiap sesi baru, sehingga
  misi pertama sudah terasa milikmu.
- **Ulangi intro.** Pemain lama bisa menonton ulang perkenalan dari
  Profil tanpa ditandai belum pernah melihat, jadi menutup aplikasi di
  tengah pengulangan tidak mengembalikan gerbang startup.
- **Tiga achievement baru.** Capai level 100 (Beyond Boredom), roll 25
  misi Chaos Mode (Chaos Master), dan reroll 100 kali secara total
  (Serial Reroller).

## Optimisasi

- **Roll pertama memakai selera kamu.** Generator dimulai dari default
  pilihanmu alih-alih nilai hard-coded, mengurangi reroll yang sia-sia
  pada misi pertama hari itu.

## v3.4.0

Pelacakan progres visual mendarat di Stats dengan kalender streak dan XP per kategori.

## Fitur baru

- **Kalender streak.** Grid 5 minggu di tab Statistik menunjukkan hari
  mana yang aktif, dengan hari ini dihighlight. Tanpa package chart
  tambahan.
- **XP per kategori.** Bar horizontal di Statistik menunjukkan berapa
  banyak XP yang diperoleh per kategori, sehingga kamu bisa sekilas
  melihat ke mana usahamu pergi.
- **Ringkasan mingguan di Profil.** Jumlah misi, XP, dan streak untuk 7
  hari terakhir, tepat di bawah bar levelmu.

## Optimisasi

- **Lookup hari aktif di-cache.** Kalender dan grafik sekarang berasal
  dari satu getter `activeDaysLast35` alih-alih memfilter ulang
  riwayat per widget.

## Perbaikan bug

- **Layar Statistik tidak lagi rebuild seluruh daftar** pada setiap
  notifikasi provider (kartu metrik memakai `context.select` pada field
  yang tepat).

## v3.3.0

Misi kustom mendapatkan kontrol siklus hidup penuh: edit, arsipkan, dan kategori kustom.

## Fitur baru

- **Ubah misi buatan sendiri.** Ketuk ikon edit pada misi buatanmu untuk
  mengubah judul, deskripsi, dan hadiah XP tanpa menghapus dan membuat
  ulang.
- **Arsipkan misi buatan.** Soft-delete misi buatan alih-alih
  menghapusnya permanen - misi yang diarsipkan disembunyikan dari daftar
  utama tapi tetap tersimpan agar riwayatnya tetap bermakna. Batalkan
  arsip kapan saja.
- **Kategori buatan pengguna.** Buat kategorimu sendiri (dengan emoji)
  dan categorikan misi buatan ke dalamnya. Kelola kategori dari Profil.
- **Bagian arsip** di Riwayat menampilkan misi buatan yang diarsipkan
  secara terpisah, dengan tombol unarchive.

## Optimisasi

- **Penyimpanan misi buatan bersifat aditif.** Field `category` dan
  `archived` baru default ke kosong/false, jadi simpanan lama terbaca
  tanpa migrasi.

## Perbaikan bug

- **Penghitung misi buatan tidak lagi drifting** saat edit atau arsip
  (keduanya sekarang langsung persist).

## v3.2.0

Token beku streak sekarang terlihat di Beranda dan riwayat bisa diurutkan berdasarkan tanggal atau XP.

### Ditambahkan
- **Token beku ditampilkan di Beranda.** Jumlah token beku sekarang
  ditampilkan di layar Beranda sehingga kamu selalu tahu berapa banyak
  pelindung streak yang tersisa.
- **Urutan riwayat dapat diubah.** Riwayat sekarang dapat diurutkan
  terbaru-dulu, terlama-dulu, atau berdasarkan XP tertinggi - tekan chip
  urutan di atas daftar.

### Diperbaiki
- **Undo setelah menyimpan ke inbox tidak lagi merusak penghitung.**
  Menyimpan misi ke inbox kini mengambil snapshot undo, sehingga undo
  memulihkan daftar inbox dan penghitung missionsSaved secara bersamaan.

### Ditingkatkan
- **UI urutan riwayat.** Chip urutan di atas daftar riwayat memudahkan
  menemukan entri lama atau penyelesaian dengan XP tertinggi.

## v3.1.0

Tantangan harian mendapatkan pilihan hasil yang jujur terhadap streak dan empat achievement baru.

## Fitur baru

- **Pilihan hasil tantangan harian.** Tantangan harian kini menawarkan
  "Selesai", "Dikerjakan sebagian", dan "Tidak dikerjakan" di samping
  tombol terima, sama seperti sheet misi. Tantangan harian yang
  dilewati tidak lagi memajukan streak atau memberikan XP, kejujuran
  dihargai, bukan dihukum.
- **Empat achievement baru.** Capai level 100 (Beyond Boredom), jaga
  streak 60 hari (Iron Streak), roll 10 misi Chaos Mode (Chaos
  Connoisseur), dan reroll 50 kali secara total (Serial Reroller).

## Optimisasi

- **Milestone XP dihitung pada XP yang benar-benar diterima.** Tantangan
  harian dan langkah quest chain kini menghitung bonus milestone
  terhadap XP yang benar-benar Anda terima (double akhir pekan +
  penskalaan sebagian), sehingga Anda tidak lagi menerima bonus level
  hampa saat misi parsial di akhir pekan tidak benar-benar mencapai
  level tersebut.

## Perbaikan bug

- **Milestone XP tantangan harian dibayar pada nilai penuh.** Bonus
  milestone dihitung terhadap nilai XP penuh yang difold di akhir pekan
  meski hasil parsial hanya membayar 60%, jadi Anda bisa mengumpulkan
  bonus level tanpa sebenarnya mencapai level tersebut dalam total XP.
- **Milestone XP langkah quest chain dibayar pada nilai penuh.** Perbaiki
  yang sama seperti tantangan harian: bonus milestone kini dihitung
  terhadap XP yang benar-benar diterima.

## v3.0.2

Polish UI dan optimasi setelah review v3.0.0-v3.0.1. Format penyimpanan tidak berubah, jadi semua cadangan tetap kompatibel.

### Ditingkatkan
- **Design system bersama.** `AppKit` di `lib/widgets/kit.dart`
  mengkonsolidasikan spasi, radius, kartu, tombol, dan kartu metrik
  yang sebelumnya dicopy-paste antar layar. Tidak ada lagi angka ajaib
  yang berserak.
- **Home lebih rapi.** Tombol utama "Misi Bosan" dan "Acak
  Sebebasnya" sekarang lebar penuh dengan warna yang membedakan.
  Toggle Quick Wins dan Mode Chaos berbentuk bar yang konsisten.
- **Mission Sheet lebih bersih.** Header tombol 4x, judul dan deskripsi
  di tengah, serta grid hasil yang terbaca di layar kecil dan teks besar.
- **Stats & Achievements pakai kartu metrik yang sama**, dan
  Achievements sekarang pakai `SliverGrid` yang lebih efisien daripada
  `GridView(shrinkWrap: true)`.
- **History lookup O(1).** Resolusi judul dan kategori riwayat
  sebelumnya memindai katalog (55 entri) per baris per build, sekarang
  pakai `Map` langsung.
- **Weekly Insights refresh saat hari berganti** melalui
  `context.watch` provider, bukan hanya saat ada penyelesaian baru.
- **Tidak ada spasi kosong mati** di bawah Home untuk pemain baru (spasi
  dipindah ke dalam WeeklyInsights).

### Diperbaiki
- **Toast "+0 XP" untuk misi yang dilewati**, sekarang bilang dengan
  jujur bahwa tidak ada XP dan streak tidak berubah.
- **Ketuk ganda pada quest chain membayar dua kali**, langkah sekarang
  diklaim sebelum proses async, dengan guard in-flight.
- **Timer tengah malam tidak lagi menumpuk** setiap kali aplikasi
  dibuka kembali (tidak ada lagi N timer hidup setelah N resume).
- **ID tantangan harian dari cadangan divalidasi**, ID yang tidak ada
  dalam katalog build ini dibuang alih-alih diam-diam menimpa arc lain.
- **Riwayat di memori sekarang ikut mematuhi batas 1000 entri** seperti
  penyimpanan, jadi laporan "menampilkan N dari M" tidak lagi melanggar.
- **Filter riwayat dipindah ke modul murni** (`history_filter.dart`)
  dengan 16 test, sebelumnya method privat di widget yang mustahil
  diuji.

### Optimasi
- **Analyze bersih, 0 warning/error.** Semua perbaikan tipe dan
  parameter dari review ulang v3.0.0 diterapkan.
- **174 test hijau** (termasuk 16 test baru history filter).

## v3.0.1

Self-review terhadap semua yang dikirim antara v2.5.0 dan v3.0.0; murni mencari cacat yang terbawa.

### Diperbaiki
- **Melaporkan misi sebagai "tidak dikerjakan" menghukum dua kali.**
  Kamu tidak dapat XP dan streak tidak bertambah, lalu pengundi
  memperlakukannya sebagai penyelesaian terbaru dan menyembunyikan misi
  itu selama tujuh hari. Menjawab jujur kini hanya harga yang hilang.
- **Misi yang dilewati memunculkan toast hijau "+0 XP"** lengkap dengan
  tombol undo, bertolak belakang dengan jawaban yang baru kamu pilih.
  Sekarang toast-nya terang-tiba mengatakan tidak ada yang diberikan,
  beserta alasannya.
- **Melewati misi buatan melaporkan XP dasarnya sebagai hasil**, persis
  kebalikan dari yang tercatat.
- **Penyelesaian sebagian bisa membayar bonus level hantu.** Batasnya
  dihitung dari nilai misi penuh padahal hanya 60 persen yang dibayar,
  jadi di akhir pekan misi bernilai tinggi bisa mengambil bonus level
  20 lalu tetap berhenti di bawah level 20. Batasnya kini dihitung dari
  jumlah yang benar-benar diberikan.
- **Ketuk dua kali "selesaikan langkah" di quest chain membayar dua
  kali.** Langkah baru ditandai selesai beberapa await kemudian, jadi
  ketukan kedua lolos dan menulis baris riwayat ganda. Langkah kini
  diklaim sebelum await apa pun, seperti menerima misi sejak dulu.
- **Setiap kali aplikasi dibuka kembali, timer tengah malam menumpuk.**
  Tiap resume memasang rantai baru tanpa membatalkan yang lama, jadi
  setelah N kali buka-tutup ada N timer aktif dan N penulisan tengah
  malam yang sia-sia.

### Ditingkatkan
- **Riwayat di memori sekarang mengikuti batas yang sama dengan
  penyimpanan.** Keduanya sebelumnya berbeda: penyimpanan memangkas
  sampai batas, memori tumbuh terus, sehingga layar Riwayat melaporkan
  total yang tidak benar-benar ada di perangkat dan angka hasil
  menurun setelah restart.
- **Insight diperbarui saat hari berganti**, tidak menampilkan
  perbandingan kemarin sampai ada penyelesaian berikutnya.
- **"Jam terbaik" kini mengabaikan upaya yang dilewati**, sama dengan
  semua angka lain di layar itu.
- **Label filter riwayat sudah type-check.** Sempat dicocokkan lewat
  `toString()` dengan cabang `default:`, jadi mengganti nama enum akan
  diam-diam mengganti semua label chip tanpa error build.
- **Sheet hasil misi buatan tidak lagi terpotong** di layar pendek atau
  ukuran teks besar.
- **Pemain baru tidak lagi mendapat ruang kosong** di Beranda.
- **Penyaringan riwayat dipindah ke modul murni yang bisa diuji.**
  Sempat jadi method privat di dalam widget, sehingga mustahil diuji.

## v3.0.0

Retensi dan kejujuran. Aplikasi sekarang memberi tahu apa yang
katakan riwayatmu tentangmu, dan berhenti menampilkan angka basi saat
hari berganti sementara kamu masih memegang HP.

### Ditambahkan
- **Insight mingguan di Beranda.** Pengamatan dari riwayatmu: apakah
  kamu mengerjakan lebih banyak atau lebih sedikit dari minggu lalu, jam
  saat kamu benar-benar menyelesaikan sesuatu, kategori yang paling sering
  kamu tinggalkan, dan rata-rata XP per misi minggu ini.
- **Insight menolak menebak.** Tidak ada kartu sama sekali di bawah lima
  penyelesaian, tidak ada "jam terbaik" kecuali puncaknya mencakup
  seperempat datamu, tidak ada persentase mingguan kalau tidak ada
  minggu sebelumnya untuk dibandingkan, dan tidak ada "pelarian" untuk
  satu-satunya kegagalan yang terisolasi. Semua kasus itu sebelumnya akan
  menghasilkan angka yang yakin padahal tidak berdasar.
- **Ulangi intro dari Profil.** Pemain lama bisa menonton ulang
  perkenalan tanpa ditandai belum pernah melihat, jadi menutup aplikasi
  di tengah pengulangan tidak mengembalikan gerbang startup.
- **Aksen bernama untuk pembaca layar.** Lima lingkaran warna
  sebelumnya lima tombol tanpa nama dan tanpa status aktif.

### Ditingkatkan
- **Beranda sekarang berganti hari sendiri.** Membiarkan aplikasi
  terbuka melewati tengah malam membuat peringatan streak, jatah
  reroll, dan tantangan harian kemarin tetap tampil sampai kamu
  memindahkan aplikasi lalu membukanya lagi.
- **Perhitungan insight adalah fungsi murni** atas daftar riwayat dengan
  jam yang di-inject, jadi bisa diuji tanpa provider, pohon widget, atau
  timer palsu.

### Diperbaiki
- **Quest chain yang sudah tidak ada di build ini tidak lagi diam-diam
  diganti dengan yang lain.** Id chain yang tidak dikenal dulu jatuh ke
  arc pertama, diam-diam mengubah "Arc Kreator" yang sedang kamu
  kerjakan jadi "Arc Keluar Rumah". Id yang tidak dikenal sekarang
  mengembalikan null, dan yang tersimpan dibuang saat impor.
- **Langkah chain dari arc yang hilang selesai dengan aman** tanpa
  membayar hadiah arc yang salah.

## v2.8.0

Data yang bisa dipercaya. Setiap angka yang ditampilkan aplikasi kini
menyatakan apa yang sebenarnya diukur, dan memulihkan cadangan tidak
lagi membuang sebagian pengaturanmu.

### Ditambahkan
- **Saring riwayat berdasarkan tanggal.** Hari ini, 7 hari, 30 hari,
  atau semua waktu.
- **Saring riwayat berdasarkan hasil.** Selesai, sebagian, dilewati,
  atau entri dari sebelum pelacakan hasil ada, yang diberi label "Tanpa
  nilai" alih-alih diam-diam dihitung sebagai keberhasilan.
- **Daftar riwayat menyebutkan angkanya sendiri**, menampilkan berapa
  banyak entri yang tersimpan dan berapa yang sedang kamu lihat, dan
  mengatakannya terus terang begitu batasnya tercapai.
- **Bersihkan favorit yang menunjuk misi yang hilang.** Sempat
  menghilang dari daftar tapi tetap tersimpan di data, tanpa cara melihat
  atau menghapusnya.

### Ditingkatkan
- **Cadangan sekarang ikut menyimpan pengaturan pengingat.** Memulihkan
  di HP baru dulu kembali dengan pengingat mati dan jam pilihanmu
  dibuang. Cadangan sebelum versi ini tidak punya bagian pengingat dan
  tetap membersihkan jadwal, supaya pemulihan versi lama tidak
  meninggalkan notifikasi yang tidak terlihat.
- **Jam pengingat dari cadangan dikunci** ke jam dan menit yang nyata,
  bukan dipercaya buta.
- **Riwayat menyimpan 1000 entri, bukan 200.** Batasnya jadi konstanta
  bernama, bukan angka yang tertanam di dua tempat.

### Diperbaiki
- **Tanggal riwayat sekarang menampilkan tahun** kalau bukan tahun
  berjalan, supaya penyelesaian tahun lalu tidak terbaca sebagai hari
  ini.
- **"Rata-rata XP / Hari" jadi "XP / Hari Aktif".** Pembaginya dari
  awal selalu hari kamu aktif, bukan hari kalender, jadi label lama
  menggambarkan angka yang memang tidak pernah dihitung aplikasi.

## v2.7.0

Pelacakan hasil misi. Sampai sekarang setiap penyelesaian terlihat
sama: aplikasi tidak bisa tahu apakah kamu benar-benar mengerjakan atau
cuma menekan tombol, jadi streak mengukur tekanan tombol, bukan
aktivitas. Format penyimpanan bersifat aditif, jadi riwayat lama tetap
terbaca.

### Ditambahkan
- **Bilang apakah kamu benar-benar mengerjakannya.** Sheet misi kini
  menampilkan "Selesai", "Dikerjakan sebagian", dan "Tidak dikerjakan"
  di sebelah tombol terima yang sudah ada. Satu baris tambahan, tanpa
  ketukan ekstra, dan tanpa dialog lanjutan yang bisa ditutup dan
  membuat penyelesaian hilang.
- **Misi yang dilewati menguras streak kamu.** Tetap ditulis ke
  riwayat supaya upanya terlihat, tapi tidak memberi XP dan tidak
  menambah streak. Berpura-pura hadir tidak lagi menjaga streak tetap
  hidup.
- **Poin parsial.** Misi yang dikerjakan sebagian membayar 60 persen XP
  dan tetap terhitung sebagai hari aktif.
- **Statistik tuntas** di tab Statistik, menampilkan porsi penyelesaian
  yang benar-benar kamu kerjakan. Tampilkan tanda hubung, bukan 0
  persen, sampai ada data, supaya ketiadaan data tidak terlihat seperti
  gagal.
- **Lencana hasil di Riwayat**, supaya kamu bisa sekilas melihat yang
  benar-benar selesai dan yang ditinggalkan.
- **Empat achievement baru**, termasuk satu untuk misi yang dilaporkan
  jujur tidak dikerjakan.
- **Misi buatan menanyakan hal yang sama** sebelum membayar.

### Ditingkatkan
- **Upaya yang dilewati dikeluarkan dari "misi selesai".** Grafik
  mingguan dan 30 hari, rata-rata hari aktif, hari tersibuk, dan
  ringkasan di Beranda semuanya hanya menghitung aktivitas nyata,
  supaya tetap konsisten dengan total di atasnya.
- **Baris yang disimpan sebelum fitur ini tetap terhitung sebagai
  aktivitas**, persis seperti sebelumnya, dan dikeluarkan dari angka
  tingkat tuntas alih-alih diam-diam dihitung sebagai keberhasilan.

## v2.6.0

Audit seluruh aplikasi: 20 temuan, sebagian besar membuat angka di
layar salah, bukan cuma tidak rapi. Format penyimpanan tidak berubah,
jadi semua simpanan dan cadangan lama tetap terbaca.

### Ditambahkan
- **Bahasa Indonesia sekarang lengkap.** Chip suasana, lokasi, dan
  energi, tombol utama "Misi Bosan" dan "Acak Sebebasnya", judul
  section Mood dan Mode Chaos, 10 label kategori, judul level, serta isi
  notifikasi pengingat semuanya diterjemahkan. Pengingat adalah kasus
  terburuk: satu-satunya tampilan yang sampai ke user setelah aplikasi
  ditutup, dan tidak ada cara mengubahnya ke Bahasa Indonesia.
- **Dialog dari sistem ikut bahasa aplikasi.** Time picker, date picker,
  dan toolbar pilihan teks terkunci ke Inggris, sehingga aplikasi
  Bahasa Indonesia menampilkan tombol Indonesia di sekeliling picker
  berbahasa Inggris.

### Ditingkatkan
- **Setiap penyelesaian sekarang terhitung sebagai satu hari.**
  Menyelesaikan tantangan harian atau quest chain memberi XP tapi tidak
  menulis riwayat, tidak menambah streak, dan tidak memperbarui
  statistik. Hari yang benar kamu habiskan terlihat kosong di grafik
  mingguan, angka rata-rata XP, statistik hari tersibuk, dan streak.
- **Bar progres achievement langsung diperbarui.** Layar itu hanya
  melacak 2 dari 8 metrik yang ditampilkan, jadi reroll atau simpan ke
  inbox mengubah angka tanpa mengubah nilai terpilih: perbandingan
  hasilnya sama, tidak ada rebuild, dan batarnya tetap beku sampai
  kebetulan kamu menyelesaikan misi.
- **Grafik 30 hari jadi terbaca.** Jarak tetap 8px antarbatang memakan
  sebagian besar kanvas di 30 batang, menyisakan lebar di bawah 2px,
  dan menjadi negatif di layar sempit. Jaraknya kini menyesuaikan
  jumlah batang.
- **Pencarian judul level tidak lagi bergantung pada urutan insert map.**

### Diperbaiki
- **Rincian statistik sekarang jumlahnya pas.** Misi chaos dibuang dari
  grafik kategori padahal Mode Chaos bisa memunculkannya dan sudah
  dihitung, sehingga batang tidak cocok dengan total "misi
  selesai" di atasnya.
- **Pulihkan cadangan tidak lagi meninggalkan tantangan harian
  kemarin** di penyimpanan kalau payload-nya tidak membawa satu pun.
- **Membuka dialog impor dua kali tidak lagi bisa menutup aplikasi.**
  Dialog ditutup lewat navigator layarnya sendiri, jadi pop kedua bisa
  mencabut route satu-satunya aplikasi.
- **Input misi buatan yang tidak valid kini menampilkan pesannya.**
  Dialog tetap terbuka di belakang pesan, jadi menekan Save terlihat
  seperti tidak terjadi apa-apa.
- **Reroll disimpan sebelum misi baru diundi**, jadi aplikasi yang
  langsung mati setelah reroll tidak mengembalikan jatah gratis.
- **Dislike menerbitkan koleksi baru** seperti favorit, supaya kedua
  toggle tidak berbeda cara.
- **Saat aplikasi dibuka tidak lagi berebut dengan pilihan bahasa atau
  tema**; keduanya dibaca ulang dari penyimpanan setiap rebuild.

## v2.5.0

Menutup empat masalah lama yang masih tersisa dari audit sebelumnya.
Format penyimpanan tidak berubah, jadi semua simpanan dan cadangan lama
tetap terbaca.

### Ditambahkan
- **Riwayat sekarang mengikuti bahasa aktif.** Entri dulu menampilkan
  judul dan kategori versi Inggris yang dibekukan saat misi diselesaikan,
  jadi pengguna Bahasa Indonesia mendapat daftar berbahasa Inggris. Judul
  dan kategori kini diambil dari katalog sesuai bahasa aktif.
- **Pencarian riwayat sesuai dengan yang tampil.** Sempat mencari teks
  Inggris yang tersimpan, sehingga mencari kata berbahasa Indonesia tidak
  menemukan apa pun yang terlihat di layar.

### Ditingkatkan
- **Misi buatan kini muncul di rincian statistik.** Sempat selalu
  terhitung di total dan terekam per kategori, tapi barisnya disembunyikan,
  sehingga jumlah batangnya tidak sama dengan angka "misi selesai" di atas
  sana.
- **Grafik aktivitas mewarnai ulang saat tema atau aksen diganti.**
  Sempat hanya membandingkan jumlah batangnya, sehingga mengganti terang/
  gelap atau aksen menyisakan warna lama di layar. Daftar juga dibandingkan
  berdasarkan identitas, sehingga data yang identik tetap dianggap berubah.

### Diperbaiki
- **Kartu berbagi menampilkan XP akhir pekan yang terlalu kecil.** Misi
  terbuka sebelum misi diterima, jadi kartu menampilkan nilai dasar:
  separuh dari yang sebenarnya bernilai di akhir pekan.

## v2.4.3

Audit ketiga, difokuskan pada sistem undo dan penghitung inbox.

### Diperbaiki
- **Undo bisa membuat penghitung misi tersimpan rusak secara
  permanen.** Snapshot progress membawa `missionsSaved`, tetapi daftar
  inbox tidak ikut tersimpan. Simpan misi setelah menyelesaikan satu,
  lalu undo, dan penghitungnya mundur sementara daftarnya tetap berisi.
  Setiap penghapusan berikutnya memperbesar selisihnya, dan achievement
  berbasis jumlah simpanan bisa berhenti muncul. Keduanya kini berjalan
  bersama.
- **Achievement jumlah simpanan terbuka tanpa pemberitahuan.** Sempat
  tersimpan tapi tidak pernah ditampilkan ke pengguna, berbeda dengan
  semua achievement lain.
- **Percobaan ulang saat startup gagal bisa menghitung pembukaan
  aplikasi lebih dari sekali**, cukup untuk membuka achievement streak 7
  hari tanpa bantuan apa pun. Pembukaan kini dihitung paling banyak satu
  kali per hari.
- **Undo bisa meninggalkan quest chain di penyimpanan** padahal aplikasi
  sudah membuangnya dari memori. Nilai kosong kini ikut ditulis.

## v2.4.2

Audit kedua, difokuskan pada perbaikan di v2.4.1 sendiri. Format
penyimpanan tetap aditif, jadi semua simpanan dan cadangan lama tetap
terbaca.

### Diperbaiki
- **Pengingat harian hanya berbunyi sekali.** `zonedSchedule` dipakai
  tanpa `matchDateTimeComponents`, yang membuatnya sekali jalan. Kini
  dijadwalkan dengan `DateTimeComponents.time`, jadi benar-benar
  berulang setiap hari seperti yang dijanjikan pengaturan.
- **Bonus milestone tidak pernah berlaku untuk tantangan harian dan
  quest chain.** Dua pemanggilan itu mengirim nilai dasar 0, sehingga
  perbandingan level sebelum dan sesudah selalu sama.
- **"Mulai kerjakan" di Kotak Masuk bisa menimpa misi yang masih
  menunggu diterima.** Pemulihan kini ditolak dan entri inbox
  dipertahankan, jadi tidak ada yang hilang.
- **Saat aplikasi dibuka bisa macet di spinner tanpa akhir** jika data
  lokal tidak terbaca. Kini ada layar error dengan tombol coba lagi.
- **Ekspor cadangan menghasilkan JSON tidak valid** ketika misi buatan
  memuat tab atau carriage return, karena hanya backslash, kutip, dan
  newline yang di-escape.
- **Impor cadangan bisa dihancurkan oleh input tempelan.** Ukuran dan
  kedalaman nesting kini dibatasi, serta escape unicode dan angka rusak
  ditolak alih-alih melempar keluar dari parser.

## v2.4.1

Rilis perbaikan bug dari audit kode menyeluruh terhadap v2.4.0. Tidak ada
perubahan format, jadi semua simpanan dan cadangan lama tetap terbaca.

### Diperbaiki
- **Misi yang selesai bisa tidak muncul di tab Misi.** Riwayat dimutasi
  in-place, sedangkan `context.select` membandingkan dengan
  `DeepCollectionEquality` yang menganggap mutasi in-place sebagai
  "tidak berubah", jadi layarnya tidak pernah rebuild. Kini riwayat
  membuat list baru. Akar masalah yang sama diperbaiki untuk Favorit dan
  Kategori yang dimatikan, yang tombolnya sebelumnya tampak mati.
- **Riwayat bisa kehilangan entri terbaru.** `saveHistory` menulis list
  in-memory (terbaru dulu) dengan urutan salah dan memotong ujung yang
  keliru, sehingga setelah undo di batas 200 entri setiap penyelesaian
  berikutnya diam-diam menghapus entri sebelumnya. Kini urutan
  dibalik ke oldest-first dan memotong yang tertua.
- **Impor cadangan tidak pernah menyimpan riwayat**, jadi XP yang
  dipulihkan tidak cocok dengan daftar riwayat setelah aplikasi dibuka
  lagi. Impor kini juga atomik: entri rusak tidak mengubah data kamu.
- **"Mulai kerjakan" di Kotak Masuk membuat misi hilang.** Misi yang
  dipulihkan disimpan di slot yang selalu ditimpa roll berikutnya. Sheet
  kini langsung dibuka untuk misi tersebut.
- **Urungkan setelah menyelesaikan Quest Chain merusak chain.** XP
  dikembalikan tetapi chain-nya hilang. Urungkan kini mengembalikan
  chain dan state tantangan harian juga.
- **Bonus XP milestone berulang di setiap penyelesaian** selama level
  berada di kelipatan sepuluh, memberi ratusan XP gratis di level 20.
  Bonus kini hanya dibayar saat batas benar-benar terlewati.
- **Pencapaian level menampilkan total XP** ("4500/10") bukan level.
- **XP ganda akhir pekan dilaporkan dengan nilai dasar** di toast
  tantangan harian dan misi buatan.
- **Mematikan semua kategori diam-diam mematikan fitur mute.** Mematikan
  kategori terakhir kini ditolak dengan penjelasan.
- **Chaos Mode mengabaikan kategori yang dimatikan**, bertentangan dengan
  pengaturannya.
- **Reset Progress meninggalkan pengingat harian aktif**, sehingga
  notifikasi muncul lagi setelah aplikasi dibuka.
- Reset dan impor cadangan kini membersihkan sisa state toast "+XP" dan
  membatasi jumlah langkah chain terhadap katalog saat ini.
- Peringatan streak terancam kini juga mencakup kasus 3 hari dengan token
  beku, dan tantangan harian berganti hari saat aplikasi dibuka kembali
  setelah tengah malam, bukan lagi menampilkan tantangan kemarin.
- Kegagalan berbagi kini fallback ke berbagi teks, bukan diam saja.
- Mission sheet kini bisa di-scroll dengan batas tinggi, sehingga konten
  panjang dan ukuran teks besar tidak lagi meluber.
- Menghapus kode mati: `inboxRestored`, `sharedCopied`, `weekdaysShort`,
  `shareBtn`.

## v2.4.0

Rilis fitur aditif. Simpanan dan cadangan lama tetap terbaca, dan ini
versi pertama yang meminta izin notifikasi (opt-in, mati secara
default, diminta hanya saat kamu menyalakan pengingat).

### Ditambahkan
- Notifikasi pengingat harian pada waktu pilihanmu, dengan toggle dan
  pemilih waktu di Profil. Izin hanya diminta saat dinyalakan.
- Share card: misi apa pun dirender jadi PNG 1080x1080 (emoji, judul,
  deskripsi, XP, level) memakai dart:ui lalu dikirim ke menu berbagi
  sistem.
- Kotak masuk (Inbox): simpan misi untuk nanti lewat tombol bookmark,
  lalu mulai kerjakan saat siap. Maksimal 50 entri dan ikut dalam
  cadangan.
- Toggle misi kilat: membatasi roll ke misi 15 menit atau kurang.
- Tidak tertarik: matikan satu kategori penuh dari mission sheet, atau
  kelola kategori yang dimatikan di Profil.
- Strip ringkasan mingguan di Beranda: jumlah misi, XP, dan streak
  saat ini.
- Bonus XP milestone saat penyelesaian melewati setiap level kelipatan 10.
- Urungkan kini mencakup tantangan harian, langkah quest chain, dan
  misi buatanmu, bukan hanya misi hasil roll.
- 4 pencapaian baru untuk token beku yang didapat dan misi yang
  disimpan, plus progress bar untuk setiap pencapaian yang dilacak.
- Progress bar pencapaian di bawah grid.

### Ditingkatkan
- CI dinaikkan ke Flutter 3.47.7 agar plugin notifikasi dan share
  terbaru bisa dipakai.

## v2.3.0

Rilis kedalaman game tanpa breaking change: simpanan dan cadangan lama
tetap terbaca, karena semua tambahan bersifat aditif.

### Ditambahkan
- Token beku streak: satu token menutup gap 2 hari, dan setiap streak
  7 hari dapat satu (maks 3 disimpan). Token tampil di Profil.
- XP ganda akhir pekan untuk semua perolehan XP, dengan tag 2x di
  mission sheet.
- 4 misi musiman yang hanya keluar di bulannya, plus 12 misi reguler
  dan quest chain Deep Work Arc yang baru.
- Generator v2: pilihan dibobot ke kategori yang paling jarang
  dimainkan, sehingga variasi tumbuh seiring main.

## v2.2.0

Rilis personalisasi dan insight. Murni Dart, tanpa plugin atau izin
baru.

### Ditambahkan
- Tema terang plus 5 warna aksen, diganti di Profil bagian Tampilan.
  Setiap layar kini membaca palet semantik, bukan warna gelap yang
  di-hardcode.
- Haptic feedback saat ketuk dan selesai, dengan toggle di Profil.
- Statistik bulanan: grafik 30 hari terakhir, rata-rata XP per hari
  aktif, dan hari tersibuk.
- Tombol dislike di mission sheet: misi yang di-dislike berhenti keluar
  dari generator, dan dislike ikut dalam cadangan.

### Ditingkatkan
- Pill info, chip, dan batang grafik kini mengikuti tema aktif,
  bukan mengasumsikan latar gelap.

## v2.1.0

Rilis build dan kesan pertama. APK lebih kecil, branding sendiri, dan
sambutan yang layak untuk user baru.

### Ditambahkan
- Onboarding 3 halaman yang tampil sekali saat pertama buka (bisa
  dilewati), dalam English dan Bahasa Indonesia.
- Icon launcher custom (gambar dadu) dan latar splash gelap,
  menggantikan branding default Flutter. Murni vektor, tanpa dependency
  baru.

### Ditingkatkan
- Build rilis kini obfuscated dengan debug info terpisah, dan slice
  x86_64 yang tak terpakai dibuang, sehingga unduhan lebih kecil.
- Pembacaan data saat startup jalan bersamaan, bukan satu per satu.

## v2.0.2

Memperbaiki bug CI yang sudah ada sejak lama: step pencari APK menyalin
`app-release.apk` ke dirinya sendiri sehingga build gagal padahal
`flutter analyze`, `flutter test`, dan build APK sendiri semuanya lolos.
Tidak ada perubahan di aplikasi.

## v2.0.1

Hotfix untuk temuan CI (`flutter analyze`): path import yang salah di
`lib/l10n/app_strings.dart`, `throw` `FormatException` yang tidak
konstan, variabel lokal tak terpakai di `exportBackup`, dan dua `const`
yang kurang di test. Tidak ada perubahan perilaku.

## v2.0.0

Rilis polish: visibilitas progres dan keamanan streak, tetap tanpa
plugin native dan tanpa izin baru.

### Ditambahkan
- Grafik aktivitas mingguan di tab Statistik, digambar dengan
  CustomPainter tanpa dependency (tanpa package chart, tanpa bobot APK
  tambahan).
- Hari toleransi streak: streak kini selamat dari satu hari yang
  terlewat dan baru reset setelah dua hari. Banner peringatan muncul di
  Beranda saat streak terancam.
- Bagikan: salin misi apa pun sebagai teks dari mission sheet dan tempel
  di mana saja.
- Rilis GitHub per-tag dengan APK split-per-ABI
  (`.github/workflows/release.yml`), sehingga tiap versi otomatis punya
  artefak yang bisa diinstal.

### Ditingkatkan
- README ditulis ulang memakai template Swara, dalam English
  (`README.md`) dan Bahasa Indonesia (`README.id.md`).

## v1.3.0

Rilis fitur, dibangun di atas fondasi v1.2.0. Tidak ada penambahan
plugin native, jadi APK tetap ringan dan tidak perlu izin baru.

### Ditambahkan
- Misi buatan sendiri: buat misimu dengan judul, deskripsi, dan hadiah
  XP (5 sampai 200), selesaikan untuk XP seperti misi katalog, hapus
  kapan saja. Tersimpan lokal, ikut dalam cadangan.
- Favorit: ketuk hati di mission sheet untuk menyematkan misi katalog
  ke bagian Favorit di tab Misi.
- Pencarian riwayat: saring misi yang selesai berdasarkan judul atau
  kategori.
- Urungkan: menyelesaikan misi kini menawarkan aksi Urungkan 5 menit
  yang mengembalikan XP, streak, dan riwayat.
- Cadangan: ekspor semua data lokal sebagai teks (disalin ke clipboard)
  dan impor kembali untuk pulihkan, berguna sebelum ganti HP. Tetap
  sepenuhnya lokal, tanpa akun atau server.

### Ditingkatkan
- Roll misi melewati misi yang diselesaikan 7 hari terakhir selama masih
  ada alternatif, supaya tidak terasa berulang. Fallback dengan anggun
  saat semuanya baru saja diselesaikan.

## v1.2.0

Rilis fondasi: English sebagai default dengan opsi Indonesia, plus
optimisasi bobot dan rebuild. Tidak ada perubahan format data
tersimpan, jadi progres yang sudah ada di HP tetap terbaca setelah
update.

### Ditambahkan
- UI English sebagai default dengan switch Bahasa Indonesia di Profil
  (`lib/l10n/app_strings.dart`, `lib/providers/language_provider.dart`).
  Pola yang sama seperti Swara: English sebagai acuan, pilihan yang
  diingat, tabel tulis-tangan alih-alih codegen supaya APK tetap kecil.
- Setiap katalog (misi, pencapaian, tantangan harian, quest chain) kini
  membawa teks Inggris plus terjemahan Indonesia dengan fallback ke
  Inggris, sehingga tidak ada yang tampil kosong.
- Unit test: kurva level (`test/user_progress_test.dart`), fallback dan
  filter generator misi (`test/mission_service_test.dart`), cakupan
  string dan kewarasan katalog (`test/localization_test.dart`).

### Ditingkatkan
- Menghapus dependency `intl` (dipakai tepat satu kali). Label tanggal
  kini memakai `lib/utils/date_format.dart`, formatter 30 baris yang
  sadar locale.
- Menghapus dependency `cupertino_icons` yang tidak terpakai.
- `StorageService` memakai cache instance SharedPreferences alih-alih
  memintanya di setiap baca dan tulis.
- Layar kini rebuild selektif (`context.select` untuk baca,
  `context.read` untuk aksi) sehingga mengetuk satu chip tidak
  me-rebuild seluruh halaman.
- Daftar riwayat memakai lazy sliver builder, tetap murah walau 200
  entri.
- Semua komentar kode kini English agar selaras dengan repo lain.

### Diperbaiki
- Label budget waktu yang masih Indonesia dalam mode English
  ("1 jam", "2 jam+").

## v1.1.0

Audit menyeluruh terhadap codebase (models, providers, services,
screens, widgets). Hasilnya: arsitektur sudah solid, dengan satu bug
fungsional nyata plus beberapa item polish.

### Diperbaiki
- **Bug: XP bar menampilkan angka negatif untuk user baru.** Kurva level
  (`UserProgress.xpNeededForLevel`) punya off-by-one: level 1 dianggap
  butuh 50 XP untuk "dicapai", padahal user baru langsung start di
  level 1 dengan 0 XP. Sebelum total XP melewati 50 (yaitu sebelum
  menyelesaikan misi pertama, karena XP misi terkecil di katalog cuma
  15), XP bar menampilkan angka seperti "-50/100 XP". Terlihat di layar
  pertama yang dibuka semua user baru. Diperbaiki dengan menggeser basis
  kurva supaya level 1 mulai dari 0 XP.
- Tombol **REROLL** sekarang benar-benar ter-disable (bukan cuma
  nongolin snackbar) begitu jatah reroll harian habis.
- `flutter_lints` sudah ada di `pubspec.yaml` sejak awal tapi belum
  pernah aktif karena `analysis_options.yaml` belum ada. Ditambahkan.

### Ditingkatkan
- Achievement yang sudah unlock sekarang tampil duluan di grid
  Achievements (diurut dari yang paling baru di-unlock).
- Riwayat misi di tab Missions sekarang pakai `ListView.builder`
  (lazy-build), bukan `ListView` biasa, lebih ringan kalau riwayat
  sudah ratusan entri.
- Haptic feedback ringan pas ACCEPT dan COMPLETE misi serta pas reroll.
- Footer versi app plus link repo di tab Profile.

### Ditambahkan
- `LICENSE` (MIT).
- `analysis_options.yaml`.
- Roadmap lanjutan di README.

Tidak ada perubahan format data tersimpan, jadi progres yang sudah ada
di HP tetap terbaca normal setelah update.

## v1.0.0

Rilis awal.

### Ditambahkan
- Rilis publik pertama Boredom.

