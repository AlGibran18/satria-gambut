<p align="right"><a href="README.md">English</a> | <strong>Bahasa Indonesia</strong></p>

<p align="center">
  <img src="assets/textures/satria_gambut_logo.jpg" alt="Logo Satria Gambut" width="200" />
</p>

<h1 align="center">Satria Gambut</h1>

<p align="center">Game edukasi 3D tentang memadamkan kebakaran lahan gambut, dari api yang terlihat sampai bara yang tersembunyi.</p>

<p align="center">
  <img src="https://img.shields.io/badge/Engine-Godot%204.7.2-478CBF?style=flat-square&logo=godotengine&logoColor=white" alt="Godot 4.7.2" />
  <img src="https://img.shields.io/badge/Language-GDScript-355570?style=flat-square" alt="GDScript" />
  <img src="https://img.shields.io/badge/Renderer-Forward%2B-558B2F?style=flat-square" alt="Forward+" />
  <img src="https://img.shields.io/badge/Platform-Windows-0078D6?style=flat-square" alt="Windows" />
  <img src="https://img.shields.io/badge/Mode-Offline-2E7D32?style=flat-square" alt="Offline" />
</p>

<p align="center">
  <a href="https://github.com/AlGibran18/satria-gambut/releases/latest"><img src="https://img.shields.io/github/v/release/AlGibran18/satria-gambut?style=for-the-badge&amp;label=Unduh%20untuk%20Windows&amp;color=2E7D32" alt="Unduh Satria Gambut untuk Windows" height="42" /></a>
  <br />
  <sub>Gratis, tanpa instalasi. Ekstrak ZIP lalu jalankan <code>SatriaGambut.exe</code>.</sub>
</p>

<p align="center">
  <img src="docs/images/gameplay-third-person.webp" alt="Petugas pemadam berhelm kuning terlihat dari belakang menghadap pepohonan yang terbakar, dengan minimap, pengukur air, dan ikon alat di layar" width="100%" />
  <br />
  <sub>Tampilan orang ketiga saat api menyebar. Adegan ini serta tampilan FPS dan thermal di bawah diatur dengan skrip.</sub>
</p>

## Tentang game

Kebakaran gambut sulit dipadamkan karena bara bisa terus menyala di bawah tanah setelah api permukaan hilang. Di Satria Gambut, pemain membaca peta risiko, menempatkan sumur air, lalu masuk ke hutan untuk memadamkan api permukaan, mencari bara tersembunyi, dan melindungi pos pengamatan.

Game ini adalah proyek akhir mata kuliah Komputer Grafis yang dikerjakan oleh empat orang.

## Fitur unggulan

- **Model api dua lapis:** api permukaan dan bara bawah tanah menyebar dengan aturan berbeda di grid 16 × 16.
- **Alat dengan fungsi berbeda:** sekat api menahan penyebaran, semprotan air memadamkan api, dan tombak gambut menyuntikkan air ke bara.
- **Perencanaan risiko:** peta Peat Fire Vulnerability Index (PFVI) membantu pemain menempatkan sumur yang jumlahnya terbatas.
- **Regu dan bantuan udara:** arahkan petugas AI dari peta operasi dan panggil helikopter sekali per misi.
- **Cuaca yang berubah:** angin, hujan, dan panas berubah selama misi dan memengaruhi penyebaran api.
- **Analitik misi:** lihat grafik jalannya misi dan ekspor datanya sebagai CSV dan JSON.

## Tangkapan layar

| | |
| :---: | :---: |
| <img src="docs/images/water-spray-first-person.webp" alt="Tampilan orang pertama saat selang menyemprot petak tanah, dengan data kelembapan dan muka air" /><br />**Tampilan FPS:** menyemprot petak yang terbakar | <img src="docs/images/thermal-peat-injection.webp" alt="Tampilan thermal berwarna oranye saat tombak gambut menyuntikkan air ke petak dengan bara bawah tanah" /><br />**Thermal:** menyuntikkan air ke bara tersembunyi |
| <img src="docs/images/helicopter-water-drop.webp" alt="Helikopter merah menjatuhkan air di atas hutan berasap dengan api di antara pepohonan" /><br />**Helikopter:** penyiraman air, diambil dengan kamera dokumentasi terpisah | <img src="docs/images/pfvi-planning-map.webp" alt="Layar perencanaan dengan petak risiko kuning, oranye, dan merah serta dua sumur" /><br />**Perencanaan PFVI:** peta risiko dan penempatan sumur |
| <img src="docs/images/operations-map.webp" alt="Peta operasi dengan petak terbakar, dua sumur, pos pengamatan, dan area sasaran" /><br />**Peta operasi:** memilih sasaran regu atau helikopter | <img src="docs/images/mission-analytics.webp" alt="Grafik garis hotspot aktif dan air terpakai selama misi, dengan tombol ekspor" /><br />**Analitik misi:** data grafik berasal dari demo dengan skrip |

## Cara kerja simulasi api

Dunia game adalah cellular automata berupa grid 256 petak gambut, masing-masing 3 m × 3 m. Setiap petak menyimpan muka air tanah, kelembapan, suhu, hujan, kedalaman gambut, api permukaan, dan bara bawah tanah. Grid diperbarui setiap 2,4 detik, dan api bisa pindah ke empat petak di sebelahnya.

```mermaid
flowchart TD
    A[Tick baru: sumur melembapkan petak sekitar] --> B{Ada api permukaan atau bara di petak ini?}
    B -- Api permukaan --> C[Petak makin kering]
    C --> D{Cukup kuat untuk menyebar?}
    D -- Ya --> E{Petak tetangga lembap?}
    E -- Ya --> F[Tetangga mengering]
    E -- Tidak --> G[Peluang terbakar dari angin, PFVI, hujan, dan kekuatan api]
    B -- Bara --> H[Tanah makin kering]
    H --> I[Peluang api muncul lagi jika tanah kering dan api permukaan sudah padam]
    H --> J[Peluang bara merambat ke tetangga yang kering dan berisiko tinggi]
    F --> K[Terapkan api dan bara baru dalam jumlah terbatas]
    G --> K
    I --> K
    J --> K
    K --> L[Periksa kondisi menang dan kalah]
```

Satu petak bisa memiliki api permukaan dan bara sekaligus, jadi kedua cabang bisa berjalan dalam satu tick. Sekat api dan petak sumur menahan kedua jenis penyebaran.

**Api permukaan dan bara.** Semprotan air memadamkan api permukaan, tetapi bara tetap ada. Jika tanah cukup kering, bara bisa menyalakan permukaan lagi. Api baru juga bisa menimbulkan bara jika gambut dalam atau risikonya tinggi. Tombak gambut adalah alat pemain untuk memadamkan bara.

**Cuaca.** Petak yang searah angin lebih mudah terbakar, dan angin kencang memperkuat efeknya. Hujan menurunkan peluang penyebaran. Setiap 40 detik permainan, game memilih perubahan angin, hujan, atau gelombang panas, lalu memperbarui risiko semua petak.

**PFVI.** Game menggabungkan empat nilai menjadi satu skor. Bobot berikut adalah bobot yang dipakai di game ini.

| Faktor | Poin maksimum |
| :--- | ---: |
| Kelembapan tanah rendah | 110 |
| Muka air tanah dalam | 90 |
| Suhu tinggi | 60 |
| Curah hujan rendah | 40 |

**Menang dan kalah.** Pemain menang jika tidak ada lagi api atau bara. Misi gagal jika pos pengamatan terbakar, atau jika lebih dari setengah lahan sedang terbakar atau sudah hangus.

Kodenya ada di [`grid_simulator.gd`](simulation/model/grid_simulator.gd), [`peat_cell_data.gd`](simulation/model/peat_cell_data.gd), dan [`pfvi_calculator.gd`](simulation/model/pfvi_calculator.gd). Perubahan cuaca ada di [`mission_director.gd`](simulation/mission_director.gd).

## Arsitektur

Aturan simulasi dipisahkan dari tampilan 3D. Saat sebuah petak berubah, simulator mengirim sinyal lewat `EventBus`, lalu tampilan dan antarmuka menanggapinya.

```text
satria-gambut/
├── core/              # Event bus, status game, audio
├── simulation/
│   ├── model/         # Grid api, petak gambut, PFVI
│   ├── view/          # Terrain, vegetasi, shader
│   ├── player/        # Gerak, kamera, avatar, alat
│   └── npc/           # Regu pemadam AI
├── environment/       # Properti, audio lingkungan, efek api dan cuaca
├── tools/             # Jenis dan pemilihan alat
├── ui/                # Menu, perencanaan, HUD, jeda, evaluasi
├── scenes/            # Scene utama yang menghubungkan sistem
├── tests/             # Smoke test headless dan skrip pratinjau UI
├── assets/            # Model, tekstur, font, suara
└── docs/              # Gambar README dan arsip catatan
```

## Memulai

### Mainkan game

Unduh ZIP dari [rilis terbaru](https://github.com/AlGibran18/satria-gambut/releases/latest), ekstrak, lalu jalankan `SatriaGambut.exe` di Windows 64-bit. SmartScreen mungkin menampilkan peringatan karena file belum ditandatangani secara digital.

### Buka proyek

Anda memerlukan [Godot 4.7.2 Standard](https://godotengine.org/) di Windows.

1. Clone repositori:

   ```bash
   git clone https://github.com/AlGibran18/satria-gambut.git
   ```

2. Di Godot Project Manager, pilih **Import** dan buka `project.godot`.
3. Tunggu impor aset selesai, lalu tekan **F5**.

Game berjalan offline setelah proyek tersedia di komputer.

<details>
<summary>Ekspor ke Windows</summary>

1. Pasang export templates yang sesuai dengan versi Godot.
2. Buka **Project → Export** dan pilih preset **Windows Desktop** yang sudah disertakan.
3. Ekspor proyek. Hasilnya satu file `.exe` di `build/windows/`.

GitHub Actions juga menguji dan mem-build setiap push. Push tag seperti `v1.0.0` akan membuat draf rilis berisi ZIP Windows.

</details>

## Kontrol

Bergerak dengan `W` `A` `S` `D`, bidik dengan mouse, dan tahan klik kiri untuk memakai alat. Tombol `1`, `2`, dan `3` memilih alat, sedangkan `Tab` menyalakan mode thermal.

<details>
<summary>Semua kontrol</summary>

| Tombol | Fungsi |
| :--- | :--- |
| `W` `A` `S` `D` | Bergerak |
| `Shift` | Berlari |
| `Space` | Melompat |
| Mouse | Melihat dan membidik |
| Klik kiri (klik atau tahan) | Memakai alat yang dipilih |
| `1` / `2` / `3` | Sekat api / semprot air / tombak gambut |
| `Tab` | Menyalakan atau mematikan thermal |
| `E` | Mengisi air di dekat sumur |
| `V` | Berganti kamera FPS dan TPP |
| `M` | Membuka atau menutup peta operasi |
| `H` | Mengganti tujuan navigasi: hotspot, sumur, pos pengamatan, atau mati |
| `Esc` | Jeda, atau menutup peta |
| `F9` | Pratinjau petir |
| `F10` | Mode sinematik tanpa HUD |
| `F11` | Layar penuh |
| `F12` | Menyimpan tangkapan layar PNG |

</details>

## Pengujian

Setelah clone baru, impor aset satu kali:

```bash
godot --headless --path . --import
```

Lalu jalankan smoke test:

```bash
godot --headless --path . res://tests/gameplay_smoke_test.tscn
```

Tes ini memeriksa tutorial, penanganan api permukaan dan bara, semprotan regu, syarat helikopter, air sumur yang terbatas, serta kondisi menang dan kalah di tiga skenario. Jika berhasil, muncul `ALL SMOKE TESTS PASSED`. Tes ini tidak memeriksa grafis atau frame rate.

## Batasan

- Skor PFVI dan simulasi api dibuat untuk edukasi. Keduanya belum divalidasi dan tidak bisa memprediksi kebakaran nyata.
- Angka karbon, skor, dan laporan misi adalah nilai dalam game, bukan hasil pengukuran lapangan.
- Penyebaran api dan cuaca memakai kejadian acak, jadi hasil skenario yang sama bisa berbeda.

## Tim

Kelompok Konoha, kelas Komputer Grafis TIF-F:

- **Muhammad Fakhri Aldiansyah** (ketua): dokumentasi tim
- **Mochammad Fani Al Gibran**: pengembang fitur utama dari V1 sampai V8.6 dan pembaruan berikutnya. Pekerjaannya mencakup misi dan cuaca, audio, badai, telemetri, kamera dan navigasi, model petugas dan shader, regu AI, bantuan helikopter, dan smoke test
- **Erza Hanif Pramudita Hanggara**: dokumentasi dan kredit dalam game
- **Muhammad Sulthon Aulia Wijaya**: versi awal yang bisa dimainkan, termasuk inti simulasi api dan model PFVI, serta antarmuka bertema hutan dan penyeimbangan api

## Kredit

- **Mesin game:** [Godot Engine](https://godotengine.org/) 4.7.2
- **Aset alam 3D:** *Stylized Nature MegaKit* oleh Quaternius dan *Nature Kit* oleh Kenney (CC0 1.0)
- **Tekstur PBR, panorama HDR, dan latar menu:** Poly Haven (CC0 1.0), dengan [daftar sumber lengkap](assets/textures/field/SOURCES.txt)
- **Font:** [Lilita One](assets/fonts/LilitaOne-OFL.txt) dan [Barlow Condensed](assets/fonts/BarlowCondensed-OFL.txt) (SIL OFL 1.1)
- **Musik:** musik prosedural orisinal yang dibuat untuk proyek ini
- **Rujukan PFVI:** riset risiko kebakaran gambut oleh University of Nottingham, ITB, dan IPB, seperti tercantum di layar Credits game

<details>
<summary>Riwayat versi (V1 sampai V8.6)</summary>

| Versi | Perubahan utama |
| :--- | :--- |
| V1–V2 | Gameplay, interaksi, navigasi, penilaian, dan rekor lokal ([catatan](docs/history/GAMEPLAY_ENHANCEMENT.md)) |
| V3–V3.1 | Hutan lebih hidup dan tanaman bergerak tertiup angin |
| V4–V4.3 | Efek api lebih baik, layar penuh, fokus input, dan ukuran jendela |
| V5 | Suara hutan, hujan, angin, dan kebakaran |
| V6 | Petir, guntur, cipratan hujan, dan gambut basah ([catatan](docs/history/GAMEPLAY_V6_STORM.md)) |
| V7 | Mode sinematik dan tangkapan layar PNG ([catatan](docs/history/GAMEPLAY_V7_CINEMATIC.md)) |
| V8 | Analitik misi dengan ekspor CSV dan JSON ([catatan](docs/history/GAMEPLAY_V8_ANALYTICS.md)) |
| V8.1 | Mengakhiri misi lebih awal dan melihat hasil sementara ([catatan](docs/history/GAMEPLAY_V8_1_VOLUNTARY_STOP.md)) |
| V8.2 | Kamera FPS dan TPP, radar, dan peta besar ([catatan](docs/history/GAMEPLAY_V8_2_CAMERA_MAP.md)) |
| V8.3 | Animasi alat, kostum, dan posko yang bisa dimasuki ([catatan](docs/history/GAMEPLAY_V8_3_TPP_CUSTOM_OUTPOST.md)) |
| V8.4 | Perbaikan posko, musik orisinal, dan alat yang mengikuti bidikan ([catatan](docs/history/GAMEPLAY_V8_4_OUTPOST_MUSIC_AIM.md)) |
| V8.5 | HUD taktis baru dan panduan navigasi ([catatan](docs/history/GAMEPLAY_V8_5_HUD_NAVIGATION.md)) |
| V8.6 | Menu sinematik dan pintu posko otomatis ([catatan](docs/history/GAMEPLAY_V8_6_MENU_DOOR_ARROW.md)) |

Pembaruan berikutnya menambahkan HUD bertema hutan ([catatan](docs/history/UI_V9_JUNGLE_HUD.md)), regu pemadam, bantuan helikopter, grafis Ultra, dan perlindungan posko saat badai.

</details>
