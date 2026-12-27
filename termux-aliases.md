# Daftar Semua Alias & Helper Termux (Zsh)

File sumber: `~/.zshrc`, `~/.tool-aliases.sh`, `~/.build-aliases.sh`.
Buka cepat daftar ini dengan `aliases` atau `myalias` (render rapi via `glow`), atau `aliases-raw` untuk tampil langsung tanpa pager.

---

## 1. Navigasi, File & Pencarian

| Alias / Fungsi | Perintah Asli / Fungsi | Keterangan |
| --- | --- | --- |
| `..` | `cd ..` | Naik 1 folder |
| `...` | `cd ../..` | Naik 2 folder |
| `home` | `cd "$HOME"` | Pindah ke folder home |
| `root` | `cd "$PREFIX/../.."` | Pindah ke root Termux |
| `download` | `cd "$HOME/storage/downloads"` | Pindah ke folder Download Android |
| `ls` | `eza --icons` | Daftar file dengan ikon |
| `ll` | `eza -la --icons --git` | Daftar lengkap + hidden + status Git |
| `l` | `eza -la --icons` | Daftar lengkap + hidden + ikon |
| `la` | `eza -a --icons` | Daftar termasuk file hidden |
| `lt` | `eza --tree --level=2 --icons` | Tree folder 2 level |
| `lt3` | `eza --tree --level=3 --icons` | Tree folder 3 level |
| `cat` | `bat --paging=never` | Lihat isi file berwarna tanpa pager |
| `batp` | `bat` | Lihat isi file berwarna dengan pager |
| `s` | `rg --smart-case` | Cari teks di dalam file (ripgrep) |
| `f` | `fd` | Cari nama file/folder cepat |
| `y` | `yazi` wrapper | File manager terminal + auto `cd` saat keluar |
| `ff` | `fzf` + preview `bat` | Cari file lalu buka di `EDITOR` |
| `fcd` | `fd` + `fzf` + preview `eza` | Cari folder lalu langsung `cd` |
| `z <nama>` | `zoxide` | Lompat pintar ke folder yang sering dipakai |
| `zi` | `zoxide` + `fzf` | Pilih folder interaktif via `fzf` |
| `nc` | `ncdu` | Cek penggunaan ruang disk interaktif |
| `df` | `duf` | Cek kapasitas partisi & penyimpanan |
| `backup <path>` | fungsi `cp -a` | Backup file/folder dengan timestamp |
| `extract <arsip>` | fungsi extract | Ekstrak tar/zip/rar/7z otomatis |
| `mkcd <dir>` | `mkdir -p && cd` | Buat folder lalu langsung masuk |
| `z7 <out> <in>` | `7zz a` | Kompres file/folder ke arsip 7z/zip |
| `x7 <arsip>` | `7zz x` | Ekstrak arsip pakai 7-Zip |
| `zs <file>` | `zstd -T0` | Kompres cepat multi-core (zstd) |
| `uzs <file.zst>` | `zstd -d` | Dekompres file `.zst` |

---

## 2. Terminal, Editor, Git & Sistem

| Alias / Fungsi | Perintah Asli / Fungsi | Keterangan |
| --- | --- | --- |
| `c` | `clear` | Bersihkan layar terminal |
| `q` | `exit` | Tutup sesi shell |
| `reload` | `source ~/.zshrc` | Muat ulang konfigurasi Zsh |
| `zshrc` | `nano "$HOME/.zshrc"` | Edit `~/.zshrc` |
| `banner` | `startup_banner.py --animate` | Putar ulang banner logo + fastfetch |
| `m` | `micro` | Editor teks modern di terminal |
| `lg` | `lazygit` | Antarmuka Git interaktif (TUI) |
| `gs` | `git status` | Cek status repo Git |
| `ga` | `git add` | Stage perubahan |
| `gc "<pesan>"` | `git commit -m` | Commit dengan pesan |
| `gp` | `git push` | Push commit ke remote |
| `gl` | `git log --oneline --decorate -20` | Lihat 20 commit terakhir |
| `gd` | `git diff` | Lihat perbedaan perubahan |
| `gcl` | `git clone` | Clone repo Git |
| `tm` | `tmux` | Terminal multiplexer |
| `tma` | `tmux attach \|\| tmux new -s main` | Masuk sesi `main` tmux (atau buat baru) |
| `tml` | `tmux ls` | Daftar sesi tmux aktif |
| `bt` | `su -c btop` | Monitor CPU/RAM/proses (butuh root) |
| `psx` | `procs` | Daftar proses modern (pengganti `ps`) |
| `ffetch` | `fastfetch` | Info sistem + logo |
| `h <cmd>` | `tldr` | Cheat-sheet cepat perintah CLI |
| `md <file.md>` | `glow -p` | Baca file Markdown rapi di terminal |
| `kcheck` | fungsi root | Cek kernel (`uname -r`), SELinux & `/data/adb/modules` |
| `ssh-start` | `sshd` | Nyalakan SSH server Termux |
| `ssh-stop` | `pkill sshd` | Matikan SSH server Termux |
| `ssh-status` | `pgrep -x sshd` | Cek apakah SSH server sedang aktif |
| `syncdot` | fungsi subshell | Backup semua config ke `~/dotfiles`, commit & auto-push bila ada remote |
| `ghr` | `gh repo` | Kelola repository GitHub via CLI |
| `ghpr` | `gh pr` | Kelola Pull Request GitHub via CLI |
| `ghi` | `gh issue` | Kelola Issue GitHub via CLI |
| `ghst` | `gh auth status` | Cek status login GitHub CLI |
| `cron-edit` | `crontab -e` | Edit jadwal cron |
| `cron-ls` | `crontab -l` | Lihat daftar jadwal cron aktif |

---

## 3. Paket Termux & Python `uv`

| Alias / Fungsi | Perintah Asli / Fungsi | Keterangan |
| --- | --- | --- |
| `update` | `pkg update && pkg upgrade -y` | Update & upgrade semua paket Termux |
| `i <pkg>` | `pkg install -y` | Install paket Termux |
| `r <pkg>` | `pkg uninstall -y` | Hapus paket Termux |
| `search <kata>` | `pkg search` | Cari paket Termux |
| `pkg-search <kata>` | fungsi `pkg search` | Cari paket Termux dengan pengecekan argumen |
| `clean` | `pkg clean` | Bersihkan cache paket |
| `repo` | `termux-change-repo` | Ganti mirror repository Termux |
| `uvi <pkg>` | `uv tool install --python ...` | Install CLI Python global pakai Python Termux |
| `uvl` | `uv tool list` | Daftar tool Python yang terpasang via `uv` |

---

## 4. Jaringan, API & Benchmark

| Alias / Fungsi | Perintah Asli / Fungsi | Keterangan |
| --- | --- | --- |
| `scan <host>` | `nmap -sV -T4` | Scan port + deteksi versi layanan |
| `scanfast <host>` | `nmap -F -T4` | Scan port cepat (top 100 port) |
| `trace <host>` | `mtr` | Traceroute + ping real-time |
| `pingg` | `gping 1.1.1.1` | Ping grafik real-time ke `1.1.1.1` |
| `dns <domain>` | `dig +short` | Lookup DNS ringkas |
| `bw` | `su -c "$HOME/.cargo/bin/bandwhich"` | Monitor bandwidth per proses (butuh root) |
| `req <url>` | `http` | HTTP client berwarna (HTTPie) |
| `j` | `jq .` | Format & filter JSON |
| `serve` | `miniserve --upload-files /sdcard/Download` | Share & upload file via browser LAN |
| `dl <url>` | `aria2c -x 16 -s 16` | Download cepat paralel 16 koneksi |
| `bench "<cmd>"` | `hyperfine` | Benchmark kecepatan perintah |
| `loc [dir]` | `tokei` | Hitung baris kode per bahasa |

---

## 5. Media & Downloader

| Alias / Fungsi | Perintah Asli / Fungsi | Keterangan |
| --- | --- | --- |
| `yt <url>` | `yt-dlp` → MP4 ke `/sdcard/Download` | Download video kualitas terbaik |
| `ytmp3 <url>` | `yt-dlp` → MP3 ke `/sdcard/Download` | Download audio MP3 kualitas terbaik |
| `dlmp3 <url>` | `yt-dlp` → MP3 ke `/sdcard/Music` | Download audio MP3 kualitas terbaik ke folder Music |
| `dlmp4 <url>` | `yt-dlp` → MP4 ≤1080p ke `/sdcard/Download` | Download video MP4 maks 1080p ke folder Download |
| `sp <url>` | `spotdl download` → `/sdcard/Download` | Download lagu/playlist Spotify |
| `sc <url>` | `scdl -l` | Download track/playlist SoundCloud |
| `play <file/url>` | `mpv` | Putar video/audio |
| `playa <file/url>` | `mpv --no-video` | Putar audio saja |
| `ffm` | `ffmpeg -hide_banner` | Proses/konversi audio & video |
| `img <file>` | `chafa` | Tampilkan gambar sebagai ASCII/blok di terminal |

---

## 6. Dev, Database, Compile Binary & Build APK

| Alias / Fungsi | Perintah Asli / Fungsi | Keterangan |
| --- | --- | --- |
| `py` | `python3` | Jalankan Python 3 |
| `sq` | `sqlite3` | Client database SQLite |
| `lcli` | `litecli` | SQLite CLI dengan auto-complete & syntax highlight |
| `mdb` | `mariadb` | Client database MariaDB |
| `mcli` | `mycli` | MariaDB/MySQL CLI dengan auto-complete & syntax highlight |
| `mdb-start` | `mariadbd-safe ... &` | Jalankan server MariaDB di background |
| `pd` | `proot-distro` | Kelola sandbox distro Linux di Termux |
| `pdl` | `proot-distro list` | Daftar distro Linux yang tersedia/terpasang |
| `cc-c <f.c> [out]` | `clang -O2 -Wall` + `strip` | Compile C ke binary optimized |
| `cc-cpp <f.cpp> [out]` | `clang++ -std=c++20 -O2` + `strip` | Compile C++20 ke binary optimized |
| `cc-static <f> [out]` | `clang/clang++ -O2 -static` | Compile binary static standalone |
| `cc-so <f> [out.so]` | `clang/clang++ -shared -fPIC` | Compile shared library `.so` |
| `cc-ndk <f> [out] [api]` | Android NDK `aarch64-linux-android` | Compile binary native Android ARM64 |
| `cm-build [dir]` | `cmake -G Ninja` + build Release | Build proyek CMake + Ninja paralel |
| `go-build` | `go build -ldflags="-s -w"` | Build binary Go release (stripped) |
| `rs-build` | `cargo build --release` | Build binary Rust release |
| `bin-info <bin>` | `file` + `ls -lh` + `readelf -d` | Cek arsitektur, ukuran & shared libs |
| `apkbuild [opsi]` | `apk-build` | Build APK cepat tanpa Gradle |
| `apkinspect <apk>` | `apk-build --inspect` | Audit metadata, 16KB align & signature APK |
| `apksign <in> [out]` | `zipalign -P 16` + `apksigner` | Align 16KB + sign + verify APK |
| `apkinstall <apk>` | `adb install -r` | Install APK lewat ADB |
| `gdebug` | `gradlew assembleDebug` | Build APK debug via Gradle |
| `grelease` | `gradlew assembleRelease` | Build APK release via Gradle |
| `gclean` | `gradlew clean` | Bersihkan build Gradle |
| `gbuild` | `gradlew build` | Jalankan build Gradle penuh |
| `buildhelp` | fungsi cheat-sheet | Ringkasan alias compile binary & APK |

---

## 7. Fun / Flexing

| Alias / Fungsi | Perintah Asli / Fungsi | Keterangan |
| --- | --- | --- |
| `matrix` | `cmatrix -b -C cyan` | Efek hujan kode Matrix warna cyan |
| `clock` | `tty-clock -c -C 6 -s` | Jam digital di tengah terminal |
| `bonsai` | `cbonsai -l -i` | Pohon bonsai ASCII tumbuh animasi |
| `viz` | `cava` | Audio spectrum visualizer |

---

## 8. Daftar Alias

| Alias / Fungsi | Perintah Asli / Fungsi | Keterangan |
| --- | --- | --- |
| `aliases` | `glow -p ~/.termux-aliases.md` | Buka file daftar alias ini (tampilan rapi) |
| `myalias` | `aliases` | Alias alternatif untuk `aliases` |
| `aliases-raw` | `bat --paging=never ~/.termux-aliases.md` | Cetak langsung daftar alias tanpa pager |
| `aliases-edit` | `micro ~/.tool-aliases.sh` | Edit file definisi alias tool |
