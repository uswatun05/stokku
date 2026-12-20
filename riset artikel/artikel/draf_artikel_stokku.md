<!--
Draf Awal Artikel Ilmiah StokKu
Penggabungan substansi Panduan Penulisan Proposal Skripsi/TA FT-UIM (2023/2024)
dengan format/struktur Jurnal RESTI (TemplateRESTI2026_rev.docx).
Catatan tata letak untuk konversi ke Word (.docx): kertas A4 (210 x 297 mm), margin 25 mm
di seluruh sisi, 2 kolom (verifikasi jarak kolom pada berkas TemplateRESTI2026_rev.docx),
judul Times New Roman 15 pt tidak tebal (maks. 12 kata, huruf kapital hanya di awal
kalimat dan akronim/nama diri), abstrak TNR 9 pt italic (maks. 250 kata), tabel tanpa
garis vertikal, gambar minimal 300 dpi, daftar pustaka IEEE 8 pt dengan DOI aktif.
Hapus blok komentar ini dan seluruh penanda [PERLU LENGKAPI] serta bagian catatan
redaksional sebelum pengumpulan naskah akhir.
-->

Available online at website: https://jurnal.iaii.or.id/index.php/RESTI

**JURNAL RESTI (Rekayasa Sistem dan Teknologi Informasi)**
Vol. x No. x (2026) xx – xx | e-ISSN: 2580-0760

---

# Evaluasi Fungsional dan Isolasi Multi-Cabang Aplikasi Kasir Berbasis Flutter (StokKu) Menggunakan Pengujian Black-Box

[PERLU LENGKAPI: Uswatun Hasanah 1]^1^, [PERLU LENGKAPI: Nama Penulis 2 (Dosen Pembimbing)]^2\*^

^1^[PERLU LENGKAPI: Program Studi Teknik Informatika, Fakultas Teknik, Universitas Islam Madura, Pamekasan, Indonesia]
^2^[PERLU LENGKAPI: Program Studi Teknik Informatika, Fakultas Teknik, Universitas Islam Madura, Pamekasan, Indonesia]
\*Email korespondensi: [PERLU LENGKAPI: email.korespondensi@uim.ac.id]

---

## Abstrak

*Usaha mikro ritel tradisional seperti warung kelontong 24 jam menghadapi kendala pencatatan stok manual, pemantauan multi-cabang yang tidak terisolasi, serta transaksi barang curah tanpa barcode pabrik yang berisiko memicu kekosongan stok (stockout) maupun kelebihan stok (overstock). Penelitian ini bertujuan merancang dan membangun StokKu, aplikasi Point of Sale (POS) dan pengendalian persediaan multi-cabang berbasis Flutter yang menggabungkan klasifikasi stok Min-Max, peringatan kulakan berlebih, pembagian hak akses berbasis peran, dan pembuatan serta pencetakan label barcode otomatis untuk barang curah. Sistem dikembangkan secara modular mengikuti tahapan System Development Life Cycle (SDLC) dengan penyimpanan lokal permanen berbasis JSON melalui paket shared_preferences sehingga seluruh inventaris, riwayat transaksi, dan log audit tersimpan per cabang secara luring (offline-first). Pembacaan barcode memanfaatkan kamera perangkat melalui mobile_scanner dengan jeda anti-duplikasi 1.200 ms, sedangkan barang curah memperoleh kode unik Code 128 berformat CRH-XXXX yang dapat dicetak ke label termal berukuran 58 mm × 42 mm melalui paket pdf dan printing. Hasil verifikasi awal menggunakan analisis statis dart analyze menunjukkan 0 error dan 0 warning (dengan 47 catatan info gaya penulisan dan deprecasi ringan), sedangkan pengujian otomatis flutter test mencatat kelulusan 7 dari 7 kasus uji (100%) yang mencakup serialisasi model, persistensi penyimpanan lokal, isolasi data antar cabang, agregasi analitik dashboard, dan alur login berbasis peran. Dengan demikian, prototipe StokKu telah terverifikasi secara fungsional pada tingkat kode serta siap dilanjutkan ke tahap simulasi Min-Max lapangan, pengujian pindai barcode fisik, dan evaluasi kebergunaan pengguna.*

**Kata kunci:** Point of Sale; Min-Max; multi-cabang; barcode Code 128; Flutter; penyimpanan lokal

> **[PERLU LENGKAPI — Abstract Bahasa Inggris]:** Jurnal RESTI mewajibkan naskah akhir (termasuk judul, abstrak, dan kata kunci) sesuai kebijakan bahasa jurnal; siapkan versi *Abstract* bahasa Inggris maksimal 250 kata beserta *Keywords* dipisahkan tanda titik koma (`;`) apabila naskah akan disubmit ke Jurnal RESTI.

---

## 1. Pendahuluan

### 1.1 Latar Belakang, Permasalahan, dan Tujuan Penelitian

Usaha mikro, kecil, dan menengah (UMKM) pada sektor ritel kelontong tradisional, khususnya fenomena warung kelontong 24 jam seperti Warung Madura, memegang peranan penting dalam memenuhi kebutuhan harian masyarakat secara cepat dan terjangkau [1]. Di tengah persaingan ritel modern dan tantangan ekonomi digital, keberlangsungan usaha ini sangat bergantung pada efisiensi operasional, ketepatan pencatatan transaksi, serta kemampuan menjaga ketersediaan barang tanpa menumpuk modal kerja [1], [2]. Namun, praktik pengelolaan inventaris pada banyak toko kelontong masih dilakukan secara manual menggunakan buku catatan atau perkiraan intuitif [2], [3]. Pendekatan manual tersebut kerap menimbulkan ketidakcocokan antara catatan dan stok fisik, keterlambatan identifikasi barang yang hampir habis (*stockout*), serta pembelian ulang berlebih (*overstock*) yang membebani ruang penyimpanan dan arus kas.

Permasalahan operasional menjadi semakin kompleks apabila pemilik usaha mengelola lebih dari satu gerai atau cabang sekaligus karena pencatatan yang tidak terpisah antar outlet menyulitkan evaluasi omzet, produk terlaris, dan kebutuhan kulakan masing-masing cabang [9]. Selain itu, pembagian tanggung jawab antara pemilik usaha (Admin) dan penjaga toko (Karyawan) membutuhkan mekanisme pembatasan hak akses agar karyawan dapat fokus melayani transaksi kasir dan pembaruan stok di cabangnya sendiri tanpa mengubah cabang operasional atau mengakses fungsi perencanaan kulakan dan audit manajerial [10]. Kendala khas lain pada warung kelontong adalah keberadaan komoditas curah tanpa kode batang (*barcode*) bawaan pabrik, seperti beras timbang, telur curah, bawang, cabai, dan minyak goreng curah, yang memperlambat transaksi kasir apabila tidak memiliki identitas terstandar yang dapat dipindai sebagaimana barang kemasan.

Berdasarkan latar belakang tersebut, rumusan masalah pada penelitian ini mencakup bagaimana merancang dan membangun aplikasi POS multi-cabang berbasis mobile untuk membantu pencatatan transaksi serta isolasi stok antar cabang, bagaimana menerapkan pengendalian batas persediaan Min-Max beserta peringatan dini *overstock* saat perencanaan kulakan, bagaimana menerapkan pembagian hak akses berbasis peran antara Admin dan Karyawan per cabang, serta bagaimana menyediakan mekanisme identitas *barcode* otomatis dan cetak label termal untuk menangani barang curah tanpa ketergantungan pada kamera deteksi objek kecerdasan buatan. Ruang lingkup dan batasan masalah penelitian ini meliputi pengembangan aplikasi berbasis Flutter untuk perangkat mobile berorientasi potret yang bekerja secara luring (*offline-first*) menggunakan penyimpanan lokal `shared_preferences` berformat JSON tanpa peladen *cloud*, pengelolaan tiga cabang uji (`Toko Pusat`, `Cabang 1`, dan `Cabang 2`), autentikasi akun *dummy* untuk keperluan prototipe, penggunaan ambang batas minimum dan maksimum yang ditentukan secara statis pada tiap produk tanpa perhitungan otomatis *lead time* maupun *safety stock* dinamis, serta penggunaan *barcode* Code 128 otomatis untuk barang curah menggantikan pendekatan visi komputer (*computer vision*).

Tujuan penelitian ini adalah menghasilkan aplikasi StokKu berbasis Flutter yang mengintegrasikan terminal kasir pemindai *barcode*, manajemen inventaris dan cetak label *barcode* termal barang curah, perencanaan kulakan dengan peringatan *overstock* berbasis batas Min-Max, log audit mutasi stok, analitik penjualan pada *dashboard* ringkasan per cabang, serta kontrol akses berbasis peran dengan isolasi data antar outlet. Manfaat teoritis penelitian ini adalah memberikan rujukan implementasi arsitektur POS *offline-first* multi-cabang dengan klasifikasi ambang Min-Max dan jembatan *barcode* Code 128 pada perangkat mobile, sedangkan manfaat praktisnya adalah menyediakan solusi aplikasi ringan yang dapat membantu pemilik UMKM kelontong dan karyawan meminimalkan kesalahan pencatatan, mencegah *stockout* maupun *overstock*, serta mempercepat transaksi kasir barang kemasan maupun curah.

### 1.2 Kajian Teori dan Penelitian Terdahulu

Sistem *Point of Sale* (POS) merupakan perangkat lunak transaksi penjualan yang merekam pergerakan barang keluar, menghitung total tagihan, dan memutakhirkan sisa persediaan secara langsung [3], [4], [5]. Sejumlah penelitian terdahulu telah mengembangkan aplikasi POS berbasis Android untuk mempercepat layanan transaksi pada UMKM ritel dan kuliner, seperti penelitian Wirawan [3] untuk toko kelontong, Pratama dan Somya [4] pada kedai ritel, Pradipta dan Widiono [5] pada kafe, serta Yudistira et al. [6] yang mengevaluasi rekapan harian operasional UMKM kuliner. Integrasi pemindaian *barcode* pada aplikasi POS Android terbukti mampu mempercepat proses identifikasi produk dan mengurangi kesalahan input manual sebagaimana ditunjukkan oleh Mulyani dan Najiyah [7] serta Fitz dan Mawardi [8]. Meski demikian, penelitian-penelitian tersebut umumnya berfokus pada barang kemasan yang telah memiliki kode batang pabrik dan belum memfasilitasi pembuatan serta pencetakan label *barcode* internal untuk komoditas curah secara langsung dari aplikasi.

Pada aspek pengelolaan usaha berskala cabang dan keamanan operasional, Naufal et al. [9] mengembangkan sistem informasi POS multi-outlet berbasis web menggunakan kerangka kerja Laravel, sedangkan Wega dan Susanti [2] menerapkan sistem penjualan dan stok berbasis web khusus untuk Warung Madura 24 jam. Sementara itu, Pratama et al. [10] mengintegrasikan *Role-Based Access Control* (RBAC) dengan metode *First In First Out* (FIFO) pada aplikasi POS Android untuk membatasi akses transaksi dan inventori sesuai peran pengguna. Pada ranah pengendalian persediaan, metode Min-Max banyak dimanfaatkan untuk menyeimbangkan risiko *stockout* dan *overstock* melalui penetapan batas stok minimum dan maksimum, sebagaimana dikaji oleh Rachmawati dan Lentari [11], Wicaksono et al. [12], serta Prawiro et al. [13] yang mengimplementasikan metode Min-Max bersama *safety stock* dan *lead time* pada aplikasi pengelolaan stok Kedai Ruang Tamu. Lebih lanjut, Dhiaulhaq et al. [14] mengembangkan aplikasi POS Android dengan notifikasi stok minimum menggunakan Firebase Cloud Messaging. Perbandingan posisi penelitian terdahulu terhadap StokKu dirangkum pada Tabel 1.

**Tabel 1.** Perbandingan Penelitian Terdahulu dengan Aplikasi StokKu *(catatan ekspor Word: hilangkan garis vertikal)*

| Peneliti (Tahun) | Platform & Cakupan | Metode Pengendalian / Fitur Utama | Multi-Cabang & RBAC | Penanganan Barang Curah |
| :--- | :--- | :--- | :--- | :--- |
| Wirawan (2020) [3] | Android, toko kelontong | Transaksi POS & pencatatan dasar | Tidak dibahas | Tidak dibahas |
| Mulyani & Najiyah (2022) [7] | Android, ritel | Pemindaian *barcode* penjualan | Tidak dibahas | Barcode pabrik saja |
| Naufal et al. (2022) [9] | Web (Laravel), koperasi | POS multi-outlet berbasis server | Multi-outlet | Tidak dibahas |
| Fitz & Mawardi (2023) [8] | Android, ritel olahraga | Implementasi *barcode* pada POS | Tidak dibahas | Barcode pabrik saja |
| Wega & Susanti (2024) [2] | Web (Laravel), Warung Madura | Penjualan dan stok 24 jam | Gerai tunggal | Tidak dibahas |
| Wicaksono et al. (2024) [12] | Sistem inventaris UMKM | Pengendalian persediaan Min-Max | Gerai tunggal | Tidak dibahas |
| Prawiro et al. (2025) [13] | Web/aplikasi kedai | Min-Max, *safety stock*, *lead time*, laporan PDF | Karyawan & *owner* | Bahan baku resep |
| Pratama et al. (2026) [10] | Android, UMKM bengkel | RBAC dan FIFO untuk transaksi/stok | RBAC | Tidak dibahas |
| Dhiaulhaq et al. (2026) [14] | Android + Firebase | POS dan notifikasi stok minimum | Gerai tunggal | Tidak dibahas |
| **StokKu (Penelitian ini)** | **Flutter (mobile), UMKM/Warung** | **POS *offline-first*, batas Min-Max & peringatan *overstock*, dashboard 7 hari, log audit** | **3 cabang terisolasi & RBAC Admin/Karyawan** | **Auto-generate `CRH-XXXX` Code 128 + cetak label termal 58×42 mm** |

Kontribusi utama penelitian ini dibandingkan kajian terdahulu terletak pada penyatuan lima kemampuan operasional ke dalam satu aplikasi mobile *offline-first* ringan berbasis Flutter, yaitu pemindaian *barcode* kasir terintegrasi kamera dan input manual, penanganan barang curah melalui pembangkitan kode otomatis Code 128 dan pencetakan label termal PDF, isolasi data inventaris serta transaksi penjualan lintas cabang menggunakan `tokoId`, pembatasan antarmuka dan cabang berdasarkan peran pengguna (*Admin* dan *Karyawan* per cabang), serta intervensi peringatan *overstock* berbasis batas Min-Max secara langsung pada saat perencanaan kulakan.

---

## 2. Metode Penelitian

### 2.1 Waktu, Tempat, dan Tahapan Penelitian

Penelitian ini dilaksanakan pada [PERLU LENGKAPI: rentang waktu penelitian, misalnya bulan–tahun awal hingga bulan–tahun akhir] dengan objek studi dan lokasi uji coba pada [PERLU LENGKAPI: nama/jumlah UMKM Warung Madura atau toko kelontong di lokasi penelitian, mis. Kabupaten Pamekasan]. Penentuan lokasi mempertimbangkan karakteristik operasional toko kelontong yang melayani transaksi barang kemasan dan curah secara bersamaan serta kebutuhan pemilik usaha untuk mengawasi lebih dari satu titik penjualan.

Secara metodologis, penelitian ini mengadaptasi kerangka tiga tahap *System Development Life Cycle* (SDLC) sebagaimana digunakan pada artikel acuan Prawiro et al. [13], yaitu tahap desain penelitian, tahap pengembangan perangkat lunak, dan tahap evaluasi. Tahap desain penelitian mencakup identifikasi masalah pengelolaan stok manual, studi literatur, serta perumusan spesifikasi fungsional aplikasi. Tahap pengembangan perangkat lunak meliputi perancangan arsitektur data dan antarmuka modular Flutter, implementasi kode untuk seluruh layanan dan layar, serta penyusunan pengujian otomatis tingkat unit dan *widget*. Tahap evaluasi mencakup verifikasi kualitas kode statis, eksekusi pengujian otomatis, serta perencanaan pengujian lapangan lanjutan berupa *black-box testing*, simulasi Min-Max manual, uji cetak-pindai *barcode*, dan survei *System Usability Scale* (SUS). Alur tahapan penelitian disajikan pada Gambar 1.

```mermaid
flowchart LR
    T1["Tahap 1: Desain Penelitian\n(Identifikasi Masalah,\nStudi Literatur, Spesifikasi)"] --> T2["Tahap 2: Pengembangan Perangkat Lunak\n(Arsitektur Flutter, Model Data,\nImplementasi Fitur, Uji Otomatis)"]
    T2 --> T3["Tahap 3: Evaluasi\n(Analisis Statis, Uji Unit/Widget,\n[PERLU LENGKAPI: Black-box,\nSimulasi Min-Max & SUS])"]
```

**Gambar 1.** Tahapan penelitian berbasis adaptasi SDLC *(catatan: ekspor menjadi citra ≥ 300 dpi saat penyusunan akhir .docx)*

### 2.2 Alat, Bahan, dan Arsitektur Perangkat Lunak

Perangkat lunak pengembangan yang digunakan pada lingkungan lokal terverifikasi menggunakan Flutter versi `3.29.3` (*channel stable*) dan Dart SDK versi `3.7.2` dengan *DevTools* `2.42.3`. Spesifikasi perangkat keras komputer pengembangan dan perangkat *smartphone* Android fisik serta printer termal Bluetooth 58 mm untuk uji cetak label lapangan masih perlu dicantumkan pada naskah akhir [PERLU LENGKAPI: rincian prosesor/RAM laptop, tipe *smartphone* dan versi Android, serta merek/model printer termal 58 mm]. Seluruh pustaka pihak ketiga yang benar-benar terpasang dan digunakan pada berkas `pubspec.yaml` disajikan pada Tabel 2.

**Tabel 2.** Daftar Pustaka (*Dependencies*) Aktif pada Aplikasi StokKu *(catatan ekspor Word: hilangkan garis vertikal)*

| Nama Paket | Versi pada `pubspec.yaml` | Peran dalam Arsitektur StokKu |
| :--- | :--- | :--- |
| `flutter` | SDK (`3.29.3`) | Kerangka kerja antarmuka mobile lintas platform dan *stateful widget* |
| `mobile_scanner` | `^5.2.3` | Pembacaan *barcode* langsung melalui kamera perangkat pada `KasirScreen` |
| `shared_preferences` | `^2.2.2` | Penyimpanan lokal permanen (*key-value*) berbasis serialisasi JSON |
| `barcode_widget` | `^2.0.4` | Render visual *barcode* simbologi Code 128 pada dialog pratinjau label |
| `pdf` | `^3.10.8` | Pembentukan dokumen PDF label termal berukuran 58 mm × 42 mm |
| `printing` | `^5.13.1` | Pemanggilan dialog cetak bawaan sistem operasi melalui `Printing.layoutPdf` |
| `audioplayers` | `^6.0.0` | Pemutaran nada sintesis PCM WAV secara *in-memory* pada `AudioService` |
| `intl` | `^0.19.0` | Pemformatan mata uang Rupiah (`id_ID`) dan tanggal/waktu cetak label |
| `lucide_icons` | `^0.256.0` | Ikonografi antarmuka pada seluruh layar dan navigasi |
| `flutter_test` | SDK | Kerangka pengujian unit dan pengujian *widget* otomatis |
| `flutter_lints` | `^3.0.0` | Aturan analisis statis kode Dart/Flutter pada `dart analyze` |

Arsitektur aplikasi StokKu disusun secara berlapis dan modular di dalam direktori `lib/` agar pemisahan antara representasi data, persistensi penyimpanan, umpan balik audio, dan antarmuka pengguna tetap terjaga. Lapisan *models* terdiri atas `ItemModel`, `CartItemModel`, `TransactionModel` (beserta `TransactionItemModel`, `DailySalesSummary`, dan `TopProductSummary`), dan `ActivityLogModel`. Lapisan *services* menerapkan pola *singleton* melalui `StorageService` (pengelolaan JSON permanen, isolasi `tokoId`, analitik penjualan, serta *ValueNotifier* `activeTokoNotifier` dan `dataRevisionNotifier` untuk sinkronisasi lintas tab secara reaktif) dan `AudioService` (pembangkitan gelombang sinus PCM WAV *in-memory* dengan inisialisasi malas/*lazy* agar aman pada lingkungan tanpa perangkat audio). Lapisan antarmuka mencakup enam layar (`LoginScreen`, `DashboardScreen`, `KasirScreen`, `StokScreen`, `KulakanScreen`, dan `LogScreen`), satu kerangka navigasi utama berbasis peran (`MainNavigationScreen`), serta satu komponen kartu produk (`ItemCard`). Struktur hubungan antarkomponen diperlihatkan pada Gambar 2.

```mermaid
flowchart TD
    UI["Lapisan Antarmuka (lib/screens & lib/widgets)\nLoginScreen | MainNavigationScreen | DashboardScreen\nKasirScreen | StokScreen (+ ItemCard) | KulakanScreen | LogScreen"]
    SVC1["StorageService (Singleton)\nactiveTokoNotifier & dataRevisionNotifier\nCRUD Multi-Cabang | Analitik 7 Hari & Top 5"]
    SVC2["AudioService (Singleton, Lazy Init)\nSintesis PCM WAV (success, warning, scan, error)"]
    MDL["Lapisan Model (lib/models)\nItemModel | CartItemModel | TransactionModel | ActivityLogModel"]
    HW1["SharedPreferences\n(Disk Lokal JSON)"]
    HW2["MobileScanner\n(Kamera Barcode)"]
    HW3["pdf + printing + barcode_widget\n(Label Termal Code 128 58×42 mm)"]

    UI --> SVC1
    UI --> SVC2
    UI --> HW2
    UI --> HW3
    SVC1 --> MDL
    SVC1 --> HW1
```

**Gambar 2.** Arsitektur berlapis aplikasi StokKu *(catatan: ekspor menjadi citra ≥ 300 dpi saat penyusunan akhir .docx)*

### 2.3 Pengumpulan Data dan Skema Dataset Inventaris

Metode pengumpulan data yang direncanakan untuk memvalidasi penerapan pada objek penelitian nyata meliputi observasi operasional toko kelontong, wawancara terstruktur dengan pemilik dan karyawan terkait daftar barang kemasan maupun curah serta kebiasaan kulakan, dan studi dokumentasi catatan penjualan harian [PERLU LENGKAPI: rincian hasil observasi, transkrip/ringkasan wawancara, serta periode data penjualan riil dari UMKM mitra].

Untuk pengembangan dan pengujian fungsional sistem saat ini, kode sumber StokKu menyediakan dataset inisial `ItemModel.defaultInventory` sebanyak 20 SKU yang terbagi pada tiga cabang uji (`Toko Pusat`, `Cabang 1`, dan `Cabang 2`) agar setiap cabang memiliki kondisi status stok lengkap (*aman*, *menipis*, dan *overstock*) serta komposisi barang kemasan dan curah. Sebagai catatan kompatibilitas data lama pada kode sumber, properti `ItemModel.isCurah` memeriksa nilai `type == 'computer_vision' || type == 'curah'`; sebagian item bawaan masih menyimpan string `'computer_vision'`, namun aplikasi saat ini tidak lagi menyertakan modul visi komputer maupun deteksi objek AI, melainkan memperlakukan seluruh item curah tersebut melalui sistem pembangkitan dan pemindaian *barcode* Code 128 otomatis. Distribusi dataset awal tersebut dirangkum pada Tabel 3.

**Tabel 3.** Distribusi Dataset Awal `ItemModel.defaultInventory` per Cabang *(catatan ekspor Word: hilangkan garis vertikal)*

| Nama Cabang (`tokoId`) | Total SKU | Kemasan (`barcode`) | Curah (`isCurah`) | Status Aman | Status Menipis | Status Overstock |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| Toko Pusat | 11 | 5 | 6 | 5 | 5 | 1 |
| Cabang 1 | 5 | 3 | 2 | 2 | 2 | 1 |
| Cabang 2 | 4 | 3 | 1 | 1 | 2 | 1 |
| **Total** | **20** | **11** | **9** | **8** | **9** | **3** |

### 2.4 Rancangan Logika Sistem, Persamaan Min-Max, dan Pseudocode

Secara teoretis pada literatur pengendalian persediaan seperti Prawiro et al. [13], metode Min-Max klasik menetapkan nilai minimum dan maksimum berdasarkan rata-rata permintaan per periode ($T$), *lead time* ($C$), dan *safety stock* ($R$). Pada implementasi StokKu saat ini, nilai ambang batas minimum ($S_{\min}$) dan maksimum ($S_{\max}$) disimpan secara langsung sebagai atribut `minStock` dan `maxStock` pada setiap objek `ItemModel` yang dikonfigurasi pengguna per SKU dan per cabang. Klasifikasi status stok pada `ItemModel.status` didefinisikan oleh Persamaan (1).

$$\text{status}(S) = \begin{cases} \text{Overstock}, & \text{jika } S \ge S_{\max} \\ \text{Stok Menipis}, & \text{jika } S \le S_{\min} \\ \text{Stok Aman}, & \text{jika } S_{\min} < S < S_{\max} \end{cases} \qquad (1)$$

Pada Persamaan (1), variabel $S$ menyatakan sisa stok terkini (`stock`), variabel $S_{\max}$ menyatakan batas kapasitas maksimum (`maxStock`), dan variabel $S_{\min}$ menyatakan batas persediaan minimum (`minStock`). Urutan evaluasi kode memeriksa kondisi $S \ge S_{\max}$ terlebih dahulu sebelum memeriksa kondisi $S \le S_{\min}$, sehingga apabila terjadi konfigurasi anomali $S_{\min} \ge S_{\max}$ dengan $S \ge S_{\max}$, barang tetap diklasifikasikan sebagai *overstock*.

Selanjutnya, fitur *Smart Restock Alert* pada layar `KulakanScreen` mengevaluasi rencana penambahan jumlah kulakan baru ($Q_{\text{kulak}}$) sebelum memperbarui stok lokal. Peringatan intervensi *overstock* berupa dialog modal berwarna merah disertai bunyi peringatan dipicu apabila kondisi pada Persamaan (2) bernilai benar.

$$P_{\text{alert}} = (S \ge S_{\max}) \;\lor\; \bigl(S + Q_{\text{kulak}} > 1,1 \times S_{\max}\bigr) \qquad (2)$$

Pada Persamaan (2), $P_{\text{alert}}$ merupakan indikator boolean pemunculan peringatan *overstock*, sedangkan koefisien $1,1$ merepresentasikan toleransi sebesar 10% di atas batas kapasitas maksimum $S_{\max}$ yang diimplementasikan di kode sumber. Apabila kondisi $P_{\text{alert}}$ bernilai benar, pengguna tetap diberi kendali melalui tombol tunda kulakan maupun tombol paksa kulakan apabila terjadi kebutuhan mendesak. Untuk visualisasi kapasitas rak pada komponen `ItemCard`, rasio keterisian stok $K$ dihitung menurut Persamaan (3) dengan penjepitan (*clamping*) pada rentang 0 sampai 1 (dibulatkan ke persentase 0%–100%).

$$K = \operatorname{clamp}\left(\frac{S}{S_{\max}},\, 0,\, 1\right), \quad S_{\max} > 0 \qquad (3)$$

Untuk menggantikan daftar kode program sesuai panduan Jurnal RESTI, mekanisme utama pembangkitan *barcode* barang curah dan pemrosesan transaksi kasir multi-cabang disajikan dalam bentuk pseudocode. Algoritma 1 menunjukkan prosedur pembangkitan kode unik barang curah berformat `CRH-XXXX` pada layar `StokScreen` (maksimum 50 percobaan lokal terhadap daftar cabang aktif; layanan `StorageService.generateCurahBarcode` juga menyediakan pembangkit serupa dengan batas 100 percobaan). Apabila barang kemasan disimpan tanpa *barcode* manual, sistem otomatis memanggil `generateDefaultBarcode` berformat `PKG-XXXX` agar tidak terjadi benturan validasi kode duplikat.

```text
Algoritma 1: Pembangkitan Kode Barcode Unik Barang Curah (CRH-XXXX)
Masukan  : Daftar inventaris aktif D, jumlah batas percobaan N = 50
Keluaran : String kode unik barcode bertipe Code 128

1. Inisialisasi percobaan ← 0
2. Ulangi:
   a. percobaan ← percobaan + 1
   b. angka ← bilangan acak bulat dalam rentang [1000, 9999]
   c. kode ← gabungkan("CRH-", angka)
   d. duplikat ← terdapat item i dalam D dengan upper(trim(i.barcode)) = kode
   Sampai (tidak duplikat) atau (percobaan >= N)
3. Kembalikan kode
```

Algoritma 2 merangkum alur penyelesaian transaksi pada `KasirScreen` yang menjamin pemotongan stok, penyimpanan riwayat `TransactionModel`, pencatatan log audit, dan sinkronisasi lintas tab berada dalam ruang lingkup `activeTokoId` yang sama.

```text
Algoritma 2: Checkout Kasir dan Penyimpanan Transaksi Multi-Cabang
Masukan  : Keranjang K, cabang aktif T = StorageService.activeTokoId
Keluaran : Stok cabang T terpotong, transaksi dan log tersimpan permanen

1. Jika K kosong, bunyikan peringatan dan tampilkan pesan kesalahan, selesai
2. Tampilkan lembar konfirmasi checkout; jika dibatalkan, selesai
3. Ambil cuplikan item terjual I dari K, hitung totalBayar = Σ(i.harga × i.qty)
4. Untuk setiap item c dalam K:
   a. Cari barang b dengan b.id = c.item.id dan b.tokoId = T
   b. Set b.stock ← maks(0, b.stock - c.qty)
   c. Simpan seluruh inventaris ke SharedPreferences dalam format JSON
   d. Sisipkan entri log "Kasir Checkout" (maks. 100 entri) ke SharedPreferences
   e. Naikkan nilai dataRevisionNotifier
5. Bentuk objek transaksi X(id, tokoId=T, tanggal=sekarang, items=I, totalHarga=totalBayar)
6. Sisipkan X ke indeks 0 daftar transaksi dan simpan JSON ke SharedPreferences
7. Naikkan nilai dataRevisionNotifier agar Dashboard, Stok, Kulakan, dan Log diperbarui
8. Kosongkan K, perbarui katalog lokal, bunyikan nada sukses, tampilkan dialog lunas
```

Pembagian hak akses (*role-based access control*) dan pemetaan akun cabang pada `LoginScreen` serta `MainNavigationScreen` dirangkum pada Tabel 4, sedangkan skema kunci penyimpanan lokal permanen pada `StorageService` disajikan pada Tabel 5.

**Tabel 4.** Skema Hak Akses Berbasis Peran dan Pemetaan Cabang pada StokKu *(catatan ekspor Word: hilangkan garis vertikal)*

| Username / Password (*Dummy*) | Peran | Penetapan `activeTokoId` | Menu `BottomNavigationBar` | Akses Ganti Cabang di AppBar |
| :--- | :--- | :--- | :--- | :--- |
| `admin` / `admin123` | Admin | Dipilih melalui dialog (`Toko Pusat`, `Cabang 1`, atau `Cabang 2`) | 5 tab (`Dashboard`, `Kasir`, `Stok`, `Kulakan`, `Log`) | Aktif (modal pilihan cabang) |
| `karyawan` / `karyawan123` | Karyawan | Otomatis `Toko Pusat` | 2 tab (`Kasir`, `Stok`) | Terkunci (`onTap: null`, ikon gembok) |
| `karyawan1` / `karyawan123` | Karyawan | Otomatis `Cabang 1` | 2 tab (`Kasir`, `Stok`) | Terkunci (`onTap: null`, ikon gembok) |
| `karyawan2` / `karyawan123` | Karyawan | Otomatis `Cabang 2` | 2 tab (`Kasir`, `Stok`) | Terkunci (`onTap: null`, ikon gembok) |

**Tabel 5.** Skema Kunci Penyimpanan Permanen `SharedPreferences` pada `StorageService` *(catatan ekspor Word: hilangkan garis vertikal)*

| Kunci Penyimpanan | Tipe / Format Data | Isi Utama dan Perilaku |
| :--- | :--- | :--- |
| `smartstock_inventory` | `String` (JSON array) | Daftar `ItemModel` seluruh cabang; terisi `defaultInventory` pada inisialisasi pertama |
| `smartstock_transactions` | `String` (JSON array) | Daftar `TransactionModel` seluruh cabang, diurutkan terbaru ke terlama |
| `smartstock_logs` | `String` (JSON array) | Daftar `ActivityLogModel` riwayat aktivitas, dibatasi maksimum 100 entri terbaru |
| `smartstock_active_toko` | `String` | Nilai cabang aktif terakhir (`Toko Pusat`, `Cabang 1`, atau `Cabang 2`) |
| `smartstock_audio_muted` | `bool` | Preferensi bisu/aktif efek suara `AudioService` (default `false`) |

### 2.5 Rancangan Pengujian dan Evaluasi

Strategi verifikasi perangkat lunak pada tahap saat ini terdiri atas dua lapis pengujian otomatis. Lapisan pertama adalah analisis kode statis menggunakan `dart analyze` untuk mendeteksi kesalahan sintaks, kesalahan tipe data, peringatan potensi *bug*, serta pelanggaran aturan `flutter_lints`. Lapisan kedua adalah pengujian otomatis menggunakan `flutter test` yang memverifikasi serialisasi model `ItemModel` dan `TransactionModel`, persistensi `saveItems()`/`loadItems()` pada `SharedPreferences`, isolasi pencarian `getItemById()`/`getItemByBarcode()` lintas cabang, kalkulasi analitik *dashboard* 7 hari dan 5 produk terlaris, render antarmuka `DashboardScreen`, serta tampilan dan dialog pemilihan cabang pada `LoginScreen`.

Untuk memenuhi validasi empiris yang komprehensif pada tahap penelitian selanjutnya, direncanakan tiga skema evaluasi tambahan [PERLU LENGKAPI]. Pertama, *black-box testing* fungsional menyeluruh pada perangkat Android fisik mengacu pada pendekatan Prawiro et al. [13]. Kedua, simulasi perbandingan perhitungan Min-Max manual dan pengujian cetak-pindai label *barcode* termal Code 128 ukuran 58 mm × 42 mm pada variasi jarak serta pencahayaan. Ketiga, evaluasi kebergunaan menggunakan instrumen *System Usability Scale* (SUS) terhadap responden pemilik dan karyawan UMKM mengacu pada Bangor et al. [15], [16] serta Lewis [17].

---

## 3. Hasil dan Pembahasan

### 3.1 Implementasi Modul Aplikasi StokKu

Seluruh modul inti aplikasi StokKu telah selesai diimplementasikan di dalam direktori `lib/` dengan total 14 berkas sumber Dart dan 1 berkas pengujian di `test/widget_test.dart` sebagaimana dirinci pada Tabel 6. Antarmuka aplikasi menerapkan tema gelap seragam dengan warna latar `#020617` (*slate-950*), permukaan kartu `#0F172A` (*slate-900*), elemen sekunder `#1E293B` (*slate-800*), serta aksen hijau *emerald* (`#10B981`), biru langit (`#38BDF8`), kuning *amber* (`#F59E0B`), dan merah peringatan (`#EF4444`). Seluruh perubahan data di satu tab (misalnya *checkout* pada `KasirScreen` atau *restock* pada `KulakanScreen`) langsung memicu `dataRevisionNotifier` sehingga layar lain di dalam `IndexedStack` tersinkronisasi tanpa memerlukan muat ulang manual.

**Tabel 6.** Ringkasan Modul dan Ukuran Kode Sumber StokKu *(catatan ekspor Word: hilangkan garis vertikal)*

| Berkas | Baris Kode | Tanggung Jawab Fungsional Utama |
| :--- | :---: | :--- |
| `lib/main.dart` | 567 | Inisialisasi layanan, tema gelap, `MainNavigationScreen`, RBAC tab & kunci cabang AppBar |
| `lib/models/item_model.dart` | 515 | Model SKU multi-cabang (`tokoId`), logika status Min-Max, 20 SKU *defaultInventory* |
| `lib/models/transaction_model.dart` | 147 | Model transaksi, item terjual, ringkasan harian 7 hari, ringkasan produk terlaris |
| `lib/models/cart_item_model.dart` | 28 | Model baris keranjang kasir dan kalkulasi subtotal |
| `lib/models/activity_log_model.dart` | 38 | Model catatan audit aktivitas beserta jenis kategori |
| `lib/services/storage_service.dart` | 657 | Persistensi JSON `SharedPreferences`, isolasi cabang, generator kode, analitik *dashboard* |
| `lib/services/audio_service.dart` | 201 | Sintesis nada PCM WAV (`success`, `error`, `scan`, `warning`) dengan inisialisasi *lazy* |
| `lib/widgets/item_card.dart` | 321 | Kartu item stok dengan bar kapasitas, tombol cepat `-1`/`+1`/`+5`, edit, hapus, cetak |
| `lib/screens/login_screen.dart` | 688 | Form login, pintasan 4 akun uji, efek loading 600 ms, dialog pilih cabang untuk Admin |
| `lib/screens/dashboard_screen.dart` | 931 | Grid 2×2 metrik hari ini, grafik batang 7 hari interaktif, peringkat Top 5 terlaris |
| `lib/screens/kasir_screen.dart` | 1.189 | Kamera `mobile_scanner` (*debounce* 1.200 ms, senter, ganti kamera), input manual, keranjang |
| `lib/screens/stok_screen.dart` | 1.416 | Pencarian/filter kategori, form dinamis kemasan vs curah, pratinjau & cetak PDF 58×42 mm |
| `lib/screens/kulakan_screen.dart` | 785 | Daftar Wajib Kulak, formulir rencana kulakan, modal merah peringatan *overstock* |
| `lib/screens/log_screen.dart` | 553 | Riwayat log terbaru di atas, filter (`all`, `penjualan`, `kulakan`, `overstock`), bersihkan log |
| `test/widget_test.dart` | 339 | 7 kasus pengujian unit dan *widget* otomatis |

Pada layar `LoginScreen`, autentikasi memeriksa kombinasi kredensial untuk Admin maupun tiga akun Karyawan cabang. Apabila Admin berhasil masuk, sistem tidak langsung membuka layar utama melainkan menampilkan dialog pemilihan cabang (`Toko Pusat`, `Cabang 1`, atau `Cabang 2`) dan langsung mengarahkan Admin ke tab `Dashboard` dengan akses penuh lima tab. Sebaliknya, akun Karyawan langsung diarahkan ke tab `Kasir` pada cabang yang terikat permanen pada akunnya dengan hanya dua tab (`Kasir` dan `Stok`) serta kontrol ganti cabang yang dikunci di AppBar. Pada `DashboardScreen`, empat kartu ringkasan menampilkan omzet hari ini dalam format Rupiah, jumlah transaksi hari ini, total unit produk terjual hari ini, dan jumlah SKU stok menipis pada cabang aktif; di bawahnya terdapat grafik batang 7 hari terakhir yang dibangun murni dengan `AnimatedContainer` bawaan Flutter (mendukung ketuk batang untuk melihat detail nominal dan jumlah transaksi per hari, serta tombol opsional `Simulasi` bila total omzet 7 hari bernilai nol) dan daftar 5 produk terlaris lengkap dengan bar proporsi penjualan.

Pada `KasirScreen`, pemindai kamera `mobile_scanner` dilengkapi tombol buka/tutup kamera, sakelar lampu senter, pengalihan kamera depan/belakang, garis animasi pemindai, jeda *debounce* 1.200 ms untuk menghindari pemindaian ganda, input manual *barcode*, serta daftar tombol cepat katalog cabang aktif. Pada `StokScreen`, mode `Barang Curah` secara otomatis mengisi kolom *barcode* dengan kode `CRH-XXXX` bersifat baca-saja (*read-only*) disertai tombol acak ulang, dan langsung menampilkan modal pratinjau `BarcodeWidget` Code 128 serta tombol cetak PDF termal 58 mm × 42 mm setelah barang disimpan. Pada `AudioService`, empat nada PCM WAV disintesis secara internal (nada `success` 880→1.760 Hz berdurasi 120 ms, `warning` 440→330 Hz berdurasi 200 ms, `scan` 1.200 Hz berdurasi 80 ms, dan `error` 220→150 Hz berdurasi 250 ms); pada antarmuka saat ini, panggilan aktif memanfaatkan `playSuccess()` dan `playWarning()`, sedangkan `playScan()` dan `playError()` telah tersedia untuk perluasan umpan balik selanjutnya. Tangkapan layar implementasi antarmuka aplikasi perlu ditambahkan pada Gambar 3 sampai Gambar 6 [PERLU LENGKAPI: sisipkan tangkapan layar beresolusi tinggi minimal 300 dpi dari perangkat/emulator].

> **[PERLU LENGKAPI — Gambar 3]:** Tangkapan layar halaman `LoginScreen` dan dialog *Pilih Cabang Operasional* untuk Admin.  
> **Gambar 3.** Antarmuka autentikasi dan pemilihan cabang operasional StokKu.

> **[PERLU LENGKAPI — Gambar 4]:** Tangkapan layar `DashboardScreen` yang menampilkan grid 2×2, grafik batang 7 hari, dan daftar Top 5 produk terlaris untuk cabang aktif (sertakan perbandingan antara dua cabang berbeda bila memungkinkan).  
> **Gambar 4.** Antarmuka *Dashboard* ringkasan penjualan multi-cabang.

> **[PERLU LENGKAPI — Gambar 5]:** Tangkapan layar `KasirScreen` (area kamera pemindai *barcode*, input manual, dan keranjang belanja) serta `StokScreen` (modal *Tambah Barang Curah* dan pratinjau label termal Code 128).  
> **Gambar 5.** Antarmuka terminal kasir *barcode* dan pencetakan label *barcode* barang curah.

> **[PERLU LENGKAPI — Gambar 6]:** Tangkapan layar `KulakanScreen` (daftar *Wajib Kulak* dan modal merah peringatan *overstock*) serta `LogScreen` (riwayat audit dengan filter aktivitas).  
> **Gambar 6.** Antarmuka perencanaan kulakan *Smart Restock Alert* dan log audit aktivitas.

### 3.2 Hasil Pengujian Statis dan Pengujian Otomatis

Verifikasi kualitas kode dilakukan menggunakan `dart analyze` pada seluruh proyek dan `flutter test` terhadap 7 kasus uji pada `test/widget_test.dart`. Hasil analisis statis menunjukkan **0 error** dan **0 warning** (kode keluar `0`), yang memastikan seluruh modul dapat dikompilasi secara aman sesuai aturan *null safety* Dart `3.7.2`. Terdapat **47 catatan `info`** yang seluruhnya merupakan saran refaktorisasi non-kritis pada empat berkas antarmuka lama (`kulakan_screen.dart` 27 info, `log_screen.dart` 11 info, `item_card.dart` 5 info, dan `stok_screen.dart` 4 info), sementara berkas yang dibangun atau direvisi terbaru (`main.dart`, `transaction_model.dart`, `storage_service.dart`, `audio_service.dart`, `dashboard_screen.dart`, `kasir_screen.dart`, `login_screen.dart`, dan `widget_test.dart`) bebas dari pesan `info`. Rincian kategori temuan analisis statis disajikan pada Tabel 7.

**Tabel 7.** Ringkasan Hasil Analisis Statis `dart analyze` *(catatan ekspor Word: hilangkan garis vertikal)*

| Tingkat Keparahan / Aturan | Jumlah | Berkas Terkait | Keterangan |
| :--- | :---: | :--- | :--- |
| `error` (kesalahan kompilasi/tipe) | 0 | — | Tidak ada kesalahan kompilasi |
| `warning` (peringatan statis) | 0 | — | Tidak ada peringatan logika statis |
| `info` — `deprecated_member_use` | 27 | `kulakan_screen.dart`, `log_screen.dart`, `item_card.dart` | Pemakaian `.withOpacity()` yang disarankan diganti `.withValues()` |
| `info` — `prefer_const_constructors` | 13 | `kulakan_screen.dart`, `log_screen.dart` | Optimasi penambahan kata kunci `const` pada *constructor* |
| `info` — `use_build_context_synchronously` | 4 | `stok_screen.dart` | Saran penjagaan `context.mounted` lintas jeda asinkron |
| `info` — `prefer_const_literals_to_create_immutables` | 3 | `kulakan_screen.dart` | Optimasi *literal* `const` pada daftar *widget* |
| **Total Catatan `info`** | **47** | **4 berkas** | **Seluruhnya non-fatal (`exit code 0`)** |

Pengujian otomatis melalui perintah `flutter test` menghasilkan **7 dari 7 kasus uji lulus (100%)** dalam waktu eksekusi 3 detik (`00:03 +7: All tests passed!`), sebagaimana dirinci pada Tabel 8. Selama proses verifikasi otomatis tersebut, ditemukan pula dua perbaikan teknis penting yang langsung meningkatkan keandalan sistem. Pertama, fungsi `getItemById()` dan `getItemByBarcode()` pada `StorageService` sebelumnya memiliki mekanisme *fallback* lintas cabang ketika kode tidak ditemukan pada cabang aktif; penghapusan *fallback* tersebut memastikan pemindaian dan pengurangan stok oleh karyawan `Cabang 1` atau `Cabang 2` tidak pernah membocorkan atau memotong inventaris milik cabang lain. Kedua, inisialisasi objek `AudioPlayer` pada `AudioService` diubah menjadi *lazy initialization* di dalam blok `try/catch` sehingga instansiasi layanan tidak lagi memicu `MissingPluginException` pada lingkungan tanpa kanal platform audio (seperti VM pengujian unit).

**Tabel 8.** Hasil Pengujian Otomatis `flutter test` (`test/widget_test.dart`) *(catatan ekspor Word: hilangkan garis vertikal)*

| No | Nama Kasus Uji | Aspek yang Diverifikasi | Status |
| :---: | :--- | :--- | :---: |
| 1 | `ItemModel default inventory test` | Ketersediaan dataset awal pada `Toko Pusat`, `Cabang 1`, dan `Cabang 2` | Lulus (*Passed*) |
| 2 | `ItemModel tokoId serialization test` | Akurasi serialisasi `toJson()` dan deserialisasi `fromJson()` untuk `tokoId` | Lulus (*Passed*) |
| 3 | `StorageService saveItems and loadItems persistence test` | Persistensi JSON `SharedPreferences`, penyaringan cabang, dan pemuatan ulang | Lulus (*Passed*) |
| 4 | `TransactionModel serialization & StorageService multi-branch analytics test` | Persistensi transaksi, omzet hari ini, grafik 7 hari, dan agregasi Top 5 per cabang | Lulus (*Passed*) |
| 5 | `DashboardScreen renders summary cards, 7-day chart, and top products` | Kemunculan 4 kartu metrik, judul grafik 7 hari, daftar Top 5, dan nama produk terjual | Lulus (*Passed*) |
| 6 | `Karyawan per cabang isolation & Admin Dashboard cross-branch sync test` | Isolasi pencarian `CRH-8496`/`BRG-011` serta sinkronisasi transaksi `karyawan1` dan `karyawan2` ke *dashboard* Admin | Lulus (*Passed*) |
| 7 | `LoginScreen displays all 4 branch accounts & opens Admin branch dialog` | Kemunculan 4 pintasan akun cabang dan pembukaan dialog *Pilih Cabang Operasional* | Lulus (*Passed*) |

### 3.3 Pembahasan Perbandingan dan Kebutuhan Data Uji Lanjutan

Jika dibandingkan dengan penelitian acuan Prawiro et al. [13] yang telah menampilkan simulasi numerik perhitungan permintaan rata-rata, *safety stock*, nilai Min, dan nilai Max serta 12 skenario *black-box testing*, hasil pengujian StokKu saat ini baru memverifikasi ketepatan logika pada tingkat unit, integrasi layanan lokal, dan render *widget*. Oleh sebab itu, agar hasil pembahasan dapat sejajar dengan standar jurnal terindeks, diperlukan data pengujian empiris tambahan. Pertama, rancangan perbandingan simulasi Min-Max pada StokKu terhadap perhitungan manual yang mencakup skenario barang berstatus *aman*, *menipis*, tepat pada batas $S_{\max}$, dan *restock* yang melewati ambang $1,1 \times S_{\max}$ masih perlu dilengkapi pada Tabel 9 [PERLU LENGKAPI]. Kedua, pengujian *black-box* langsung pada perangkat Android fisik serta uji pemindaian label *barcode* termal Code 128 berukuran 58 mm × 42 mm yang telah dicetak (pada kondisi cahaya terang/redup dan jarak pindai berbeda) masih perlu dilengkapi pada Tabel 10 [PERLU LENGKAPI]. Ketiga, evaluasi kebergunaan menggunakan kuesioner 10 butir *System Usability Scale* (SUS) beserta analisis skor adjektiva berdasarkan Bangor et al. [15], [16] dan Lewis [17] juga masih perlu dilaksanakan [PERLU LENGKAPI: jumlah responden, tabel skor SUS tiap responden, rata-rata skor SUS, dan interpretasi kategori].

**Tabel 9.** Rencana Pengujian Simulasi Ambang Min-Max dan *Smart Restock Alert* *(catatan ekspor Word: hilangkan garis vertikal)*

| Skenario / SKU Uji | $S$ Awal | $S_{\min}$ / $S_{\max}$ | $Q_{\text{kulak}}$ | Hasil Manual ($S + Q_{\text{kulak}}$ vs $1,1 \times S_{\max}$) | Hasil Aplikasi StokKu | Kesesuaian |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| [PERLU LENGKAPI: mis. Indomie Goreng (`BRG-001`)] | 36 | 10 / 40 | 10 | 46 > 44 (*Alert* aktif) | [PERLU LENGKAPI] | [PERLU LENGKAPI] |
| [PERLU LENGKAPI: mis. Minyak Bimoli (`BRG-004`)] | 3 | 5 / 20 | 10 | 13 ≤ 22 (Aman) | [PERLU LENGKAPI] | [PERLU LENGKAPI] |
| [PERLU LENGKAPI: mis. Rokok Sampoerna (`BRG-005`)] | 22 | 5 / 20 | 5 | $S \ge S_{\max}$ (*Alert* aktif) | [PERLU LENGKAPI] | [PERLU LENGKAPI] |
| [PERLU LENGKAPI: mis. Telur Curah (`BRG-006`)] | 14,5 | 3 / 15 | 2 | 16,5 ≤ 16,5 (cek batas) | [PERLU LENGKAPI] | [PERLU LENGKAPI] |

**Tabel 10.** Rencana Pengujian *Black-Box* Perangkat Fisik dan Cetak-Pindai Barcode *(catatan ekspor Word: hilangkan garis vertikal)*

| No | Skenario Uji | Masukan / Kondisi Uji | Hasil yang Diharapkan | Hasil Aktual & Status |
| :---: | :--- | :--- | :--- | :---: |
| 1 | Login Admin & Karyawan per cabang | 4 akun valid dan 1 kombinasi salah | Dialog pilih cabang untuk Admin; cabang terkunci untuk Karyawan; SnackBar merah jika salah | [PERLU LENGKAPI] |
| 2 | Cetak label termal PDF barang curah | Tambah barang curah baru, tekan cetak | PDF ukuran 58×42 mm dengan *barcode* Code 128 tercetak jelas | [PERLU LENGKAPI] |
| 3 | Pindai label *barcode* curah di kasir | Variasi jarak ([PERLU LENGKAPI: cm]) dan cahaya (terang/redup) | Tingkat keberhasilan pindai & waktu respons rata-rata tercatat | [PERLU LENGKAPI] |
| 4 | Persistensi data pasca aplikasi ditutup | Tutup paksa (*kill app*), lalu buka ulang | Data barang, transaksi, dan omzet *dashboard* tetap utuh | [PERLU LENGKAPI] |
| 5 | Pembatasan akses & isolasi cabang | Login `karyawan1` lalu cek *dashboard* Admin `Cabang 1`/`Cabang 2` | Tidak ada kebocoran data dan tab tersembunyi tidak dapat diakses | [PERLU LENGKAPI] |

### 3.4 Keterbatasan Penelitian dan Pengembangan Selanjutnya

Secara objektif, prototipe StokKu saat ini masih memiliki sejumlah keterbatasan teknis yang memengaruhi kesiapan produksi dan generalisasi hasil. Pertama, mekanisme autentikasi masih menggunakan kredensial statis (*hardcoded*) di sisi klien tanpa enkripsi kata sandi (*hashing*), token sesi, maupun manajemen akun pengguna dinamis. Kedua, karena seluruh penyimpanan mengandalkan `shared_preferences` lokal berformat JSON pada satu perangkat, data antara *smartphone* `karyawan1` dan *smartphone* `admin` yang terpisah secara fisik belum tersinkronisasi melalui jaringan atau *cloud*; isolasi dan sinkronisasi multi-cabang saat ini terbukti berjalan pada satu instalasi perangkat yang sama. Ketiga, parameter `minStock` dan `maxStock` masih dimasukkan secara manual tanpa penghitungan otomatis berbasis *lead time*, *safety stock*, maupun tren riwayat penjualan harian sebagaimana formula klasik Prawiro et al. [13]. Keempat, kapasitas riwayat `ActivityLogModel` dibatasi maksimum 100 entri untuk menghemat memori lokal, sehingga belum cocok untuk kebutuhan audit jangka panjang multi-tahun. Kelima, masih terdapat 47 catatan `info` lint non-kritis (terutama metode `.withOpacity()` yang telah berstatus *deprecated* dan empat peringatan `BuildContext` lintas celah asinkron pada `stok_screen.dart`).

Pengembangan selanjutnya diarahkan pada integrasi layanan *backend* API dan basis data terpusat dengan sinkronisasi *offline-first* (misalnya antrean sinkronisasi lokal ke peladen *cloud*) sehingga multi-cabang dapat beroperasi pada perangkat fisik berbeda secara *real-time*. Selain itu, diperlukan penguatan keamanan autentikasi menggunakan penyimpanan kredensial terenkripsi, penghitungan otomatis parameter Min-Max dan *safety stock* yang memanfaatkan akumulasi riwayat `TransactionModel`, pembersihan 47 catatan `info` lint beserta migrasi penuh penyimpanan transaksi besar ke basis data relasional lokal (seperti SQLite), penambahan opsi ekspor laporan PDF/CSV penjualan, serta pelaksanaan evaluasi lapangan *black-box*, uji baca *barcode* fisik, dan kuesioner SUS bersama pelaku UMKM.

---

## 4. Kesimpulan

Penelitian ini telah menghasilkan prototipe aplikasi *Point of Sale* (POS) dan pengendalian persediaan multi-cabang bernama StokKu berbasis Flutter yang berjalan secara luring (*offline-first*) untuk menjawab permasalahan pencatatan manual, pemantauan multi-outlet, dan identifikasi barang curah pada UMKM kelontong. Arsitektur sistem memadukan layanan penyimpanan permanen berformat JSON menggunakan `shared_preferences` yang terisolasi berdasarkan atribut `tokoId` (`Toko Pusat`, `Cabang 1`, dan `Cabang 2`), pemindaian *barcode* kamera melalui `mobile_scanner` dengan mekanisme anti-duplikasi 1.200 ms, pembangkitan otomatis kode unik Code 128 berformat `CRH-XXXX` beserta pencetakan label termal PDF berukuran 58 mm × 42 mm untuk barang curah, penerapan kontrol akses berbasis peran antara Admin (lima tab termasuk *Dashboard*, *Kulakan*, dan *Log* dengan hak pergantian cabang) dan Karyawan per cabang (dua tab terkunci pada cabang masing-masing), serta klasifikasi status Min-Max dan peringatan dini *overstock* saat perencanaan kulakan apabila stok berjalan ditambah jumlah kulakan melebihi 110% kapasitas maksimum. Hasil verifikasi kualitas kode menggunakan `dart analyze` membuktikan tidak adanya kesalahan kompilasi maupun peringatan statis (0 error, 0 warning, 47 catatan `info` non-kritis pada empat berkas antarmuka lama), sedangkan pengujian otomatis `flutter test` mencapai kelulusan 7 dari 7 kasus uji (100%) yang memvalidasi serialisasi model, persistensi lokal, isolasi pencarian dan transaksi antar cabang, agregasi *dashboard* tujuh hari serta lima produk terlaris, dan alur login berbasis peran. Secara teoretis dan praktis, penelitian ini menunjukkan bahwa penggabungan pencetakan *barcode* otomatis Code 128 dengan penyimpanan *offline-first* multi-cabang dapat menjadi alternatif sederhana dan ringan bagi digitalisasi stok barang curah tanpa memerlukan infrastruktur *cloud* maupun deteksi objek kecerdasan buatan. Sebagai tindak lanjut menuju kesiapan operasional penuh, penelitian selanjutnya perlu melengkapi simulasi kuantitatif Min-Max, pengujian *black-box* dan uji baca *barcode* termal pada perangkat Android fisik, evaluasi kebergunaan *System Usability Scale* (SUS), serta migrasi menuju sinkronisasi *backend cloud* dan autentikasi aman.

---

## Ucapan Terima Kasih (*Acknowledgments*)

[PERLU LENGKAPI: Ucapan terima kasih kepada dosen pembimbing, Program Studi Teknik Informatika, Fakultas Teknik Universitas Islam Madura (FT-UIM) Pamekasan, serta pemilik dan karyawan UMKM yang menjadi mitra observasi/pengujian penelitian.]

---

## Pernyataan Wajib (*Declarations*)

**Pernyataan Penggunaan AI (*AI Usage Statement*):** Penulis menggunakan asisten AI dalam penyusunan draf awal naskah ini untuk membantu penataan struktur artikel, sintesis informasi dari kode sumber, dan penyuntingan bahasa; seluruh konten ilmiah, verifikasi data pengujian, analisis akhir, dan kesimpulan menjadi tanggung jawab penuh penulis. [PERLU LENGKAPI: sesuaikan redaksi akhir dan cantumkan nama alat bantu yang disetujui penulis sebelum submit.]

**Kontribusi Penulis (*Author Contributions*):** [PERLU LENGKAPI: uraikan kontribusi spesifik setiap penulis menggunakan peran standar, contoh: "A.B.: konseptualisasi, metodologi, implementasi perangkat lunak, penulisan – draf awal; C.D.: supervisi, analisis formal, penulisan – tinjauan dan penyuntingan."]

**Pernyataan Pendanaan (*Funding Statement*):** [PERLU LENGKAPI: sebutkan sumber pendanaan beserta nomor hibah jika ada, atau nyatakan "Penelitian ini tidak menerima pendanaan eksternal."]

**Pernyataan Konflik Kepentingan (*Conflict of Interest Statement*):** Penulis menyatakan tidak ada konflik kepentingan finansial, profesional, maupun pribadi yang dapat memengaruhi hasil penelitian ini.

**Kelaikan Etik (*Ethical Clearance*):** [PERLU LENGKAPI: jika penelitian melibatkan wawancara atau survei responden SUS, cantumkan nomor referensi kelaikan etik atau pernyataan kepatuhan etika penelitian sesuai ketentuan Jurnal RESTI; hapus subbagian ini jika tidak berlaku.]

**Ketersediaan Data dan Kode (*Data and Code Availability*):** [PERLU LENGKAPI: cantumkan tautan repositori kode sumber aplikasi StokKu dan dataset uji apabila dipublikasikan secara terbuka untuk mendukung reproduksibilitas penelitian.]

---

## Daftar Pustaka

> **[PERLU LENGKAPI — Catatan Audit Referensi Jurnal RESTI]:** `TemplateRESTI2026_rev.docx` mensyaratkan **minimal 25 referensi primer dari jurnal bereputasi (5 tahun terakhir) dengan tautan DOI aktif**. Berkas `daftar_pustaka_pos_yolo.ris` saat ini berisi 22 entri: **17 entri relevan** tercantum di bawah ini, sedangkan **5 entri terkait YOLO** (`Hidayatullah et al., 2025`; `Hussain, 2023`; `Sugiarto et al., 2026`; `Terven et al., 2023`; `Varghese & Sambath, 2024`) **sengaja tidak disitasi** karena fitur AI *Computer Vision*/YOLO tidak ada pada aplikasi StokKu saat ini. Dengan demikian, masih perlu: (1) menambahkan minimal **8 referensi jurnal bereputasi tambahan ber-DOI** (5 tahun terakhir, misalnya mengenai Flutter, *offline-first storage*, *barcode* Code 128, *thermal printing*, RBAC, dan *multi-outlet POS*); (2) melengkapi **DOI** untuk referensi `[3]`, `[4]`, `[7]`, `[9]`, `[13]`, dan `[16]`; (3) melengkapi sufiks **DOI lengkap** untuk `[6]` dan `[10]` (saat ini hanya prefiks `10.36085`); serta (4) memverifikasi kesesuaian volume/DOI pada `[1]` (`Vol. 21` vs `v20i1` pada DOI).

[1] Sukidin, F. U. Abshor, H. M. Ani, A. Kusumawati, and A. Widiastuti, "Etos Kerja dan Strategi Survival Warung Madura di Tengah Tantangan Ekonomi Digital," *Jurnal Economia*, vol. 21, no. 3, pp. 417–431, 2025, doi: https://doi.org/10.21831/economia.v20i1.78872. `[PERLU LENGKAPI: verifikasi volume 21 vs v20i1 pada tautan DOI]`

[2] W. Wega and Susanti, "Implementasi Pengembangan Sistem Informasi Penjualan dan Stok Pada Warung Madura 24 Jam Berbasis Web dengan Laravel," *Innovative: Journal of Social Science Research*, vol. 4, no. 3, 2024, doi: https://doi.org/10.31004/innovative.v4i3.11678. `[PERLU LENGKAPI: nomor halaman]`

[3] A. A. Wirawan, "Pembangunan Aplikasi Point of Sale Berbasis Android untuk Toko Kelontong," *Jurnal Teknologi Informasi*, vol. 8, no. 3, pp. 45–52, 2020. `[PERLU LENGKAPI: DOI; terbit > 5 tahun, pertimbangkan diganti/dilengkapi pustaka 2021–2026]`

[4] R. Y. Pratama and R. Somya, "Perancangan Aplikasi Point of Sales (POS) Berbasis Android (Studi Kasus: Warkop Vape Salatiga)," *Jurnal Teknik Informatika dan Sistem Informasi (JuTISI)*, vol. 8, no. 4, pp. 1923–1938, 2021. `[PERLU LENGKAPI: DOI]`

[5] R. Pradipta and S. Widiono, "Perancangan Aplikasi Point of Sales Berbasis Android pada Komedi Cafe," *Djtechno: Jurnal Teknologi Informasi*, vol. 5, no. 3, pp. 535–546, 2024, doi: https://doi.org/10.46576/djtechno.v5i3.5108.

[6] M. S. Yudistira, T. Bustomi, and M. Z. Rohman, "Evaluasi Sistem Informasi Manajemen Operasional UMKM Kuliner pada Point of Sale Android dengan Alur Rekapan Harian dan Integrasi Pemesanan Berbasis Order Grouping," *JSAI: Journal Scientific and Applied Informatics*, vol. 9, no. 2, pp. 256–267, 2026, doi: https://doi.org/10.36085. `[PERLU LENGKAPI: sufiks DOI artikel lengkap]`

[7] N. S. Mulyani and I. Najiyah, "Rancang Bangun Aplikasi Penjualan Menggunakan Barcode Scanner Berbasis Android," *Jurnal Responsif: Riset Sains dan Informatika*, vol. 4, no. 1, pp. 49–55, 2022. `[PERLU LENGKAPI: DOI]`

[8] F. Fitz and V. C. Mawardi, "The Implementation of Barcode in Android Point of Sales Application at PT. Berca Retail Sportindo," *International Journal of Application on Sciences, Technology and Engineering (IJASTE)*, vol. 1, no. 3, pp. 900–911, 2023, doi: https://doi.org/10.24912/ijaste.v1.i3.900-911.

[9] A. R. Naufal, D. A. Nawangnugraeni, and A. T. Suseno, "Rancang Bangun Sistem Informasi Point of Sale Multi Outlet dengan Menggunakan Framework Laravel di Koperasi ITSNU Pekalongan," *Jurnal Teknik Informasi dan Komputer (Tekinkom)*, vol. 5, no. 2, p. 280, 2022. `[PERLU LENGKAPI: rentang halaman & DOI]`

[10] L. P. Pratama, D. Nurcahyono, and M. F. Andrijasa, "Integrasi Role-Based Access Control dan First In First Out pada Sistem Point of Sales Berbasis Android untuk Optimalisasi Pengelolaan Transaksi dan Inventori UMKM Bengkel," *JSAI: Journal Scientific and Applied Informatics*, vol. 9, no. 2, pp. 221–228, 2026, doi: https://doi.org/10.36085. `[PERLU LENGKAPI: sufiks DOI artikel lengkap]`

[11] N. L. Rachmawati and M. Lentari, "Penerapan Metode Min-Max untuk Minimasi Stockout dan Overstock Persediaan Bahan Baku," *Jurnal INTECH Teknik Industri Universitas Serang Raya*, vol. 8, no. 2, pp. 143–148, 2022, doi: https://doi.org/10.30656/intech.v8i2.4735.

[12] A. B. Wicaksono, A. P. Wardhanie, and P. Sudarmaningtyas, "Implementasi Metode MinMax untuk Mengendalikan Persediaan Produk pada Perusahaan Pakaian Anak (Product Inventory at UMKM Babyje Probolinggo)," *Jurnal Teknik Informatika dan Sistem Informasi (JuTISI)*, vol. 10, no. 1, pp. 1–12, 2024, doi: https://doi.org/10.28932/jutisi.v10i1.6493.

[13] I. H. Prawiro, V. Nurcahyawati, and A. Sukmaaji, "Aplikasi Pengendalian Stok Barang pada Kedai Ruang Tamu Menggunakan Min-Max," *JATI (Jurnal Mahasiswa Teknik Informatika)*, vol. 9, no. 3, pp. 5283–5290, 2025. `[PERLU LENGKAPI: DOI jika tersedia]`

[14] F. F. Dhiaulhaq, R. Mayasari, and S. Defiyanti, "Pengembangan Aplikasi Point of Sale Berbasis Android dengan Notifikasi Stok Minimum Menggunakan Firebase Cloud Messaging," *JITET (Jurnal Informatika dan Teknik Elektro Terapan)*, vol. 14, no. 3, pp. 2110–2118, 2026, doi: https://doi.org/10.23960/jitet.v14i3.10488.

[15] A. Bangor, P. T. Kortum, and J. T. Miller, "An Empirical Evaluation of the System Usability Scale," *International Journal of Human–Computer Interaction*, vol. 24, no. 6, pp. 574–594, 2008, doi: https://doi.org/10.1080/10447310802205776.

[16] A. Bangor, P. Kortum, and J. Miller, "Determining What Individual SUS Scores Mean: Adding an Adjective Rating Scale," *Journal of Usability Studies*, vol. 4, no. 3, pp. 114–123, 2009. `[PERLU LENGKAPI: DOI jika tersedia]`

[17] J. R. Lewis, "The System Usability Scale: Past, Present, and Future," *International Journal of Human–Computer Interaction*, vol. 34, no. 7, pp. 577–590, 2018, doi: https://doi.org/10.1080/10447318.2018.1455307.

---

## Catatan Redaksional untuk Penyelesaian Naskah *(Hapus Sebelum Submit)*

Bagian ini hanya berfungsi sebagai daftar periksa internal agar draf memenuhi seluruh persyaratan baik **Panduan Penulisan Proposal Skripsi/TA FT-UIM (2023/2024)** maupun **`TemplateRESTI2026_rev.docx`**.

| Item | Status / Tindakan `[PERLU LENGKAPI]` |
| :--- | :--- |
| Identitas penulis, afiliasi, & email korespondensi | Isi nama penulis tanpa gelar, NPM/prodi (untuk versi proposal FT-UIM), dan email korespondensi |
| Bahasa & abstrak Inggris | Verifikasi apakah target *submission* RESTI mensyaratkan teks penuh bahasa Inggris; siapkan *Abstract* & *Keywords* Inggris |
| Waktu, tempat, & pengumpulan data lapangan | Isi rentang waktu penelitian, lokasi UMKM mitra, serta ringkasan observasi/wawancara |
| Perangkat uji & printer termal | Isi spesifikasi laptop pengembangan, *smartphone* Android uji, dan model printer termal 58 mm |
| Jadwal penelitian (*bar chart*) | Khusus versi Proposal TA FT-UIM, tambahkan Bab IV Jadwal Penelitian (persiapan, perancangan, uji coba, evaluasi) |
| Tangkapan layar aplikasi (Gambar 3–6) | Ambil *screenshot* aktual ≥ 300 dpi dan ekspor diagram Mermaid Gambar 1 & Gambar 2 menjadi gambar ≥ 300 dpi |
| Tabel 9 (simulasi Min-Max) | Isi hasil eksekusi aktual aplikasi dan bandingkan dengan perhitungan manual seperti pada Prawiro et al. [13] |
| Tabel 10 (*black-box* & uji *barcode* fisik) | Uji cetak label Code 128 58×42 mm, variasi jarak/pencahayaan pindai, dan *kill app* persistensi |
| Evaluasi kebergunaan (SUS) | Jika dilakukan bersama pengguna UMKM, lengkapi data kuesioner SUS dan analisis kategori adjektiva [15]–[17] |
| Deklarasi wajib RESTI | Lengkapi *Author Contributions*, *Funding*, *Ethical Clearance* (bila berlaku), *Data and Code Availability*, dan finalisasi *AI Usage Statement* |
| Daftar pustaka ≥ 25 jurnal primer ber-DOI | Tambahkan minimal 8 jurnal bereputasi 5 tahun terakhir ber-DOI dan lengkapi/verifikasi DOI pada `[1]`, `[3]`, `[4]`, `[6]`, `[7]`, `[9]`, `[10]`, `[13]`, `[16]` |
| Target panjang naskah RESTI | Pastikan versi Word dua kolom berada pada rentang 6–10 halaman artikel penelitian termasuk daftar pustaka |
| Perapian 47 catatan `info` lint *(opsional)* | Refaktor `.withOpacity()` → `.withValues()`, tambahkan `const`, dan periksa penjagaan `context.mounted` di `stok_screen.dart` |