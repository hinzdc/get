#!/bin/bash

# URL installer untuk masing-masing versi Office
ACT_OFFICE_LICENSE_REMOVAL_TOOL="https://go.microsoft.com/fwlink/?linkid=849815"
ACT_OFFICE_RESET="https://github.com/alsyundawy/Microsoft-Office-For-MacOS/raw/refs/heads/master/DATA/Microsoft_Office_Reset_2.0.0.pkg"
ACT_OFFICE_2016="https://github.com/alsyundawy/Microsoft-Office-For-MacOS/raw/refs/heads/master/DATA/Microsoft_Office_2016_VL_Serializer_2.0.pkg"
ACT_OFFICE_2019="https://github.com/alsyundawy/Microsoft-Office-For-MacOS/raw/refs/heads/master/DATA/Microsoft_Office_2019_VL_Serializer_Universal.pkg"
ACT_OFFICE_2021="https://github.com/alsyundawy/Microsoft-Office-For-MacOS/raw/refs/heads/master/DATA/Microsoft_Office_LTSC_2021_VL_Serializer.pkg"
ACT_OFFICE_2024="https://github.com/alsyundawy/Microsoft-Office-For-MacOS/raw/refs/heads/master/DATA/Microsoft_Office_LTSC_2024_VL_Serializer.pkg"
INSTALL_OFFICE_2016_YOSEMITE="https://officecdn.microsoft.com/pr/C1297A47-86C4-4C1F-97FA-950631F94777/MacAutoupdate/Microsoft_Office_16.16.20101200_Installer.pkg" #Yosemite
INSTALL_OFFICE_2019_SIERRA="https://officecdn.microsoft.com/pr/C1297A47-86C4-4C1F-97FA-950631F94777/MacAutoupdate/Microsoft_Office_16.43.20110804_Installer.pkg" #Sierra
INSTALL_OFFICE_2019_HIGHSIERRA="https://officecdn.microsoft.com/pr/C1297A47-86C4-4C1F-97FA-950631F94777/MacAutoupdate/Microsoft_Office_16.43.20110804_Installer.pkg" # High Sierra
INSTALL_OFFICE_2019_MOJAVE="https://officecdn.microsoft.com/pr/C1297A47-86C4-4C1F-97FA-950631F94777/MacAutoupdate/Microsoft_Office_16.54.21101001_Installer.pkg" #Mojave
INSTALL_OFFICE_2019_2021_CATALINA="https://officecdnmac.microsoft.com/pr/C1297A47-86C4-4C1F-97FA-950631F94777/MacAutoupdate/Microsoft_Office_16.66.22101101_Installer.pkg" #Catalina
INSTALL_OFFICE_2019_2021_BIGSURE="https://officecdn.microsoft.com/pr/C1297A47-86C4-4C1F-97FA-950631F94777/MacAutoupdate/Microsoft_365_and_Office_16.77.23091003_Installer.pkg" # Big Sur
INSTALL_OFFICE_2019_2021_MONTEREY="https://officecdn.microsoft.com/pr/C1297A47-86C4-4C1F-97FA-950631F94777/MacAutoupdate/Microsoft_365_and_Office_16.78.23102801_Installer.pkg" # Monterey dan Big Sur
INSTALL_OFFICE_LATEST="https://go.microsoft.com/fwlink/?linkid=525133" # Sequoia ke atas, selalu versi terbaru
INSTALL_OFFICE_2021_2024_SONOMA="https://officecdn.microsoft.com/pr/C1297A47-86C4-4C1F-97FA-950631F94777/MacAutoupdate/Microsoft_365_and_Office_16.114.26110224_Installer.pkg" # Sonoma, versi final 16.114
INSTALL_OFFICE_2021_2024_VENTURA="https://officecdn.microsoft.com/pr/C1297A47-86C4-4C1F-97FA-950631F94777/MacAutoupdate/Microsoft_365_and_Office_16.101.25091314_Installer.pkg" # Ventura, versi final 16.101
INSTALL_OFFICE_2019_2021_MONTEREY_FINAL="https://officecdn.microsoft.com/pr/C1297A47-86C4-4C1F-97FA-950631F94777/MacAutoupdate/Microsoft_365_and_Office_16.88.24081116_Installer.pkg" # Monterey, versi final 16.88
MIST="https://github.com/ninxsoft/Mist/releases/download/v0.30/Mist.0.30.pkg"
BOMBARDIER="https://github.com/ninxsoft/Bombardier/releases/download/v3.0/Bombardier.3.0.pkg"
SENTINEL_INTEL="https://github.com/alienator88/Sentinel/releases/download/3.1.3/Sentinel-intel.zip"
SENTINEL_ARM="https://github.com/alienator88/Sentinel/releases/download/3.1.3/Sentinel-arm.zip"
PEARCLEANER="https://github.com/alienator88/Pearcleaner/releases/download/5.2.1/Pearcleaner.dmg"
ADOBE_CC_CLEANER="https://swupmf.adobe.com/webfeed/CleanerTool/mac/AdobeCreativeCloudCleanerTool.dmg"
APP_CLEANER="https://freemacsoft.net/downloads/AppCleaner_3.6.8.zip"
THE_UNARCHIVER="https://dl.devmate.com/com.macpaw.site.theunarchiver/TheUnarchiver.dmg"
KEKA="https://d.keka.io/"
STATS="https://github.com/exelban/stats/releases/download/v2.11.56/Stats.dmg"
HOMEBREW_INSTALL_COMMAND='/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
pause_key() {
    echo
    printf '%s' "$1"
    read -r _pause_dummy
}


# ---------- UI ----------
C_RESET=$'\033[0m'; C_CYAN=$'\033[1;36m'; C_BLUE=$'\033[1;34m'
C_DIM=$'\033[2m'; C_GREEN=$'\033[1;32m'; C_YELLOW=$'\033[1;33m'

ui_header() {
    clear
    echo "${C_BLUE}┌─────────────────────────────────────────────────┐${C_RESET}"
    printf "${C_BLUE}│${C_RESET}  ${C_CYAN}%-47s${C_RESET}${C_BLUE}│${C_RESET}\n" "$1"
    printf "${C_BLUE}│${C_RESET}  ${C_DIM}%-48s${C_RESET}${C_BLUE}│${C_RESET}\n" "SARGAVERSE · AuroraToolkit macOS"
    echo "${C_BLUE}└─────────────────────────────────────────────────┘${C_RESET}"
    echo
}
ui_item() { printf "  ${C_CYAN}[%s]${C_RESET}  %s\n" "$1" "$2"; }
ui_back() { echo; printf "  ${C_GREEN}[0]${C_RESET}  %s\n" "${1:-Kembali}"; echo; }

# Ambil URL asset rilis terbaru dari GitHub: github_latest owner/repo pola
github_latest() {
    local repo="$1" pattern="$2" url
    url=$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" 2>/dev/null \
        | grep -o '"browser_download_url": *"[^"]*"' \
        | sed 's/.*"\(https[^"]*\)"/\1/' \
        | grep -i "$pattern" | head -n 1)
    if [[ -n "$url" ]]; then
        echo "⬆️  Rilis terbaru $repo: $(basename "$url")" >&2
        echo "$url"
    else
        echo "⚠️  Gagal cek rilis terbaru $repo, memakai link cadangan." >&2
        echo ""
    fi
}
latest_or() { local u; u=$(github_latest "$1" "$2"); echo "${u:-$3}"; }

# Fungsi utama untuk mengunduh dan menangani file
handle_file() {
    local start_time=$(date +%s)
    local url=$1
    # Jika URL kosong, keluar
    if [[ -z "$url" ]]; then
        echo "URL tidak tersedia untuk item ini."
        return
    fi

    local tmp_dir=$(mktemp -d "$HOME/Downloads/.auroratoolkit.XXXXXX")
    chmod 755 "$tmp_dir"
    local install_ok=0
    local final_filename=""
    local tmp_file=""

    # Nama file untuk ditampilkan (dari header server / URL efektif)
    local display_name=$(curl -sIL "$url" | grep -i '^content-disposition' | tail -n 1 | sed -n 's/.*filename=//p' | cut -d';' -f1 | tr -d '\r"')
    if [[ -z "$display_name" ]]; then
        display_name=$(basename "$(curl -sIL -o /dev/null -w '%{url_effective}' "$url")")
        display_name="${display_name%%\?*}"
    fi
    [[ -z "$display_name" || "$display_name" == "/" ]] && display_name="installer"
    echo
    echo " >> Mengunduh $display_name ..."
    # -J: pakai nama file dari Content-Disposition server bila ada,
    # -O: simpan dengan nama tersebut di folder temp.
    # Ini menangani URL query, redirect, dan nama file resmi sekaligus.
    if ! (cd "$tmp_dir" && curl -fLJO --progress-bar "$url"); then
        # Server tidak memberi nama file (mis. Mozilla): unduh ke nama sementara,
        # ekstensi ditentukan dari isi file setelahnya
        rm -f "$tmp_dir"/*
        if ! curl -fL --progress-bar "$url" -o "$tmp_dir/installer"; then
            echo "❌  Gagal mengunduh file! Pastikan URL benar dan koneksi internet stabil."
            rm -rf "$tmp_dir"
            return 1
        fi
    fi
    tmp_file=$(find "$tmp_dir" -type f -maxdepth 1 | head -n 1)
    if [[ -z "$tmp_file" || ! -s "$tmp_file" ]]; then
        echo "❌  Gagal mengunduh file! Hasil unduhan kosong."
        rm -rf "$tmp_dir"
        return 1
    fi
    final_filename=$(basename "$tmp_file")
    echo "✅  Unduhan selesai: $final_filename"

    # Link salah biasanya mengembalikan halaman HTML, bukan installer
    if file -b "$tmp_file" | grep -qiE 'html|text'; then
        echo "❌  File yang terunduh bukan installer (halaman web). Link mungkin sudah berubah."
        rm -rf "$tmp_dir"
        return 1
    fi

    # Ekstensi tidak dikenal atau tidak ada: deteksi dari isi file, lalu ganti nama
    local ext_lower=$(echo "${final_filename##*.}" | tr '[:upper:]' '[:lower:]')
    if [[ "$final_filename" != *.* || ( "$ext_lower" != "pkg" && "$ext_lower" != "zip" && "$ext_lower" != "dmg" ) ]]; then
        local detected=$(file -b "$tmp_file")
        local base_name="${final_filename%.*}"
        [[ -z "$base_name" ]] && base_name="installer"
        if hdiutil imageinfo "$tmp_file" >/dev/null 2>&1; then
            final_filename="$base_name.dmg"
        else
            case "$detected" in
                *Zip*|*zip*) final_filename="$base_name.zip" ;;
                *xar*|*package*) final_filename="$base_name.pkg" ;;
                *) final_filename="$base_name.dmg" ;;
            esac
        fi
        mv "$tmp_file" "$tmp_dir/$final_filename"
        tmp_file="$tmp_dir/$final_filename"
        echo "🔎  Tipe file terdeteksi: $final_filename"
    fi

    # Cek ekstensi file
    local extension=$(echo "${tmp_file##*.}" | tr '[:upper:]' '[:lower:]')

    case "$extension" in
        pkg)
            echo
            echo "File .pkg terdeteksi. Pilih cara instalasi:"
            echo ""
            echo " [1] Mode GUI (Buka installer)"
            echo " [2] Mode Silent (Perlu password admin)"
            echo ""
            echo -n "Masukkan pilihan [1-2] (default 1): "
            read -r mode
            mode=${mode:-1}

            if [[ "$mode" == "1" ]]; then
                echo "🚀  Menjalankan installer dalam mode GUI..."
                open -W -a "Installer" "$tmp_file"
            else
                echo "⚙️  Menjalankan installer dalam mode Silent..."
                echo "Proses ini bisa memakan waktu beberapa menit dan tidak akan menampilkan output."
                echo "Harap tunggu hingga skrip memberikan notifikasi selesai."
                if ! pkgutil --check-signature "$tmp_file" > /dev/null 2>&1; then
                    echo "⚠️  Tanda tangan paket tidak terverifikasi."
                    echo -n "Tetap lanjutkan instalasi? (y/N): "
                    read -r sig_confirm
                    if [[ ! "$sig_confirm" =~ ^[Yy]$ ]]; then
                        echo "❌  Instalasi dibatalkan."
                        cp "$tmp_file" "$HOME/Downloads/" 2>/dev/null
                        rm -rf "$tmp_dir"
                        return 1
                    fi
                fi
                sudo installer -pkg "$tmp_file" -target / > /dev/null 2>&1
            fi
            
            if [[ $? -eq 0 ]]; then
                install_ok=1; echo "✅  Instalasi selesai!"
            else
                echo "⚠️  Proses instalasi selesai dengan kemungkinan error."
            fi
            ;;
        zip)
            local extract_dir="$HOME/Downloads/$(basename "$tmp_file" .zip)"
            echo "File .zip terdeteksi. Mengekstrak ke: $extract_dir"
            mkdir -p "$extract_dir"
            unzip -o "$tmp_file" -d "$extract_dir"
            if [[ $? -eq 0 ]]; then
                echo "✅  Ekstraksi selesai."
                local app_path=$(find "$extract_dir" -name "*.app" -maxdepth 2 | head -n 1)
                if [[ -n "$app_path" ]]; then
                    local app_name=$(basename "$app_path")
                    local dest_path="/Applications/$app_name"
                    echo "Aplikasi ditemukan: $app_name"

                    if [ -d "$dest_path" ]; then
                        echo -n "⚠️  Aplikasi '$app_name' sudah ada. Ganti? (y/N): "
                        read -r replace_confirm
                        if [[ "$replace_confirm" =~ ^[Yy]$ ]]; then
                            echo "⚙️  Memindahkan versi baru ke /Applications... (Mungkin perlu password)"
                            sudo rm -rf "$dest_path" && sudo mv "$app_path" "/Applications/"
                        else
                            echo "❌  Instalasi dibatalkan."
                            # Hapus folder ekstraksi karena tidak jadi diinstal
                            rm -rf "$extract_dir"
                            return
                        fi
                    else
                        echo "⚙️  Memindahkan aplikasi ke /Applications... (Mungkin perlu password)"
                        sudo mv "$app_path" "/Applications/"
                    fi

                    if [ -d "$dest_path" ]; then
                        install_ok=1; echo "✅  Aplikasi berhasil diinstal di $dest_path"
                        # Hapus sisa folder ekstraksi yg kosong
                        rm -rf "$extract_dir"
                        echo "🚀  Membuka aplikasi..."
                        open -F -n "$dest_path"
                    else
                        echo "❌  Gagal memindahkan aplikasi ke /Applications."
                    fi
                else
                    echo "Tidak ada file .app yang ditemukan. Membuka folder di Finder..."
                    open "$extract_dir"
                fi
            else
                echo "❌  Gagal mengekstrak file zip."
            fi
            ;;
        dmg)
            echo "File .dmg terdeteksi. Memasang (mounting) image..."
            mount_output=$(hdiutil attach "$tmp_file")
            if [[ $? -eq 0 ]]; then
                local mount_point=$(echo "$mount_output" | grep -o "/Volumes/.*" | head -n 1)
                echo "✅  DMG berhasil dipasang di: $mount_point"
                
                local app_path=$(find "$mount_point" -name "*.app" -maxdepth 2 | head -n 1)
                if [[ -n "$app_path" ]]; then
                    local app_name=$(basename "$app_path")
                    local dest_path="/Applications/$app_name"
                    echo "Aplikasi ditemukan: $app_name"

                    if [ -d "$dest_path" ]; then
                        echo -n "⚠️  Aplikasi '$app_name' sudah ada. Ganti? (y/N): "
                        read -r replace_confirm
                        if [[ ! "$replace_confirm" =~ ^[Yy]$ ]]; then
                            echo "❌  Instalasi dibatalkan."
                            # Langsung ke proses unmount
                            app_path=""
                        fi
                    fi

                    if [[ -n "$app_path" ]]; then
                        echo "⚙️  Menyalin aplikasi ke /Applications... (Mungkin perlu password)"
                        sudo rm -rf "$dest_path" && sudo cp -R "$app_path" "/Applications/"
                        if [ -d "$dest_path" ]; then
                            install_ok=1; echo "✅  Aplikasi berhasil diinstal di $dest_path"
                            echo "🚀  Membuka aplikasi..."
                            open -F -n "$dest_path"
                        else
                            echo "❌  Gagal menyalin aplikasi ke /Applications."
                        fi
                    fi
                else
                    echo "Tidak ada file .app yang ditemukan. Membuka volume di Finder..."
                    open "$mount_point"
                fi

                echo
                pause_key "Tekan ENTER untuk melepaskan (unmount) DMG..."
                echo
                echo "⚙️  Melepaskan DMG..."
                hdiutil detach "$mount_point" -force
            else
                echo "❌  Gagal memasang file DMG."
            fi
            ;;
        *)
            echo "Unsupported file type: $extension"
            echo "File tersimpan di $tmp_file"
            ;;
    esac

    if [[ $install_ok -eq 1 ]]; then
        echo "🧹  Membersihkan file sementara..."
        rm -rf "$tmp_dir"
    else
        echo "💾  File unduhan disimpan ke $HOME/Downloads/$final_filename agar tidak perlu unduh ulang."
        cp "$tmp_file" "$HOME/Downloads/" 2>/dev/null
        rm -rf "$tmp_dir"
    fi
    echo

    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    local minutes=$((duration / 60))
    local seconds=$((duration % 60))
    echo "✅  Proses selesai dalam $minutes menit $seconds detik."
}

submenu_installoffice_manual() {
    clear
    ui_header "PILIH VERSI OFFICE MANUAL"
    
    local manual_options=(
        "Office Terbaru (Sequoia 15 ke atas)"
        "Office 16.114 (Sonoma 14)"
        "Office 16.101 (Ventura 13)"
        "Office 16.88 (Monterey 12)"
        "Office 2019/2021 (Big Sur)"
        "Office 2019/2021 (Catalina)"
        "Office 2019 (Mojave)"
        "Office 2019 (High Sierra)"
        "Office 2019 (Sierra)"
        "Office 2016 (El Capitan/Yosemite)"
    )
    local manual_urls=(
        "$INSTALL_OFFICE_LATEST"
        "$INSTALL_OFFICE_2021_2024_SONOMA"
        "$INSTALL_OFFICE_2021_2024_VENTURA"
        "$INSTALL_OFFICE_2019_2021_MONTEREY_FINAL"
        "$INSTALL_OFFICE_2019_2021_BIGSURE"
        "$INSTALL_OFFICE_2019_2021_CATALINA"
        "$INSTALL_OFFICE_2019_MOJAVE"
        "$INSTALL_OFFICE_2019_HIGHSIERRA"
        "$INSTALL_OFFICE_2019_SIERRA"
        "$INSTALL_OFFICE_2016_YOSEMITE"
    )

    for i in "${!manual_options[@]}"; do
        echo "[$((i+1))] ${manual_options[$i]}"
    done
    ui_back "Kembali"
    echo
    echo -n "Pilih versi untuk diinstal: "
    read -r manual_choice

    if [[ "$manual_choice" == "0" ]]; then
        return
    elif [[ "$manual_choice" =~ ^[0-9]+$ && "$manual_choice" -gt 0 && "$manual_choice" -le ${#manual_options[@]} ]]; then
        local selected_url=${manual_urls[$((manual_choice-1))]}
        handle_file "$selected_url"
    else
        echo "Pilihan tidak valid!"
    fi
}

submenu_installoffice() {
    local os_version_full=$(sw_vers -productVersion)
    local os_version_major=$(echo "$os_version_full" | cut -d. -f1)
    local os_version_minor=$(echo "$os_version_full" | cut -d. -f2)

    local url_to_install=""
    local os_name=""

    # Deteksi OS berdasarkan versi
    case $os_version_major in
        27) # Golden Gate
            os_name="Golden Gate"
            url_to_install=$INSTALL_OFFICE_LATEST
            ;;
        26) # Tahoe
            os_name="Tahoe"
            url_to_install=$INSTALL_OFFICE_LATEST
            ;;
        15) #Sequoia
            os_name="Sequoia"
            url_to_install=$INSTALL_OFFICE_LATEST
            ;;
        14) # Sonoma
            os_name="Sonoma"
            url_to_install=$INSTALL_OFFICE_2021_2024_SONOMA
            ;;
        13) # Ventura
            os_name="Ventura"
            url_to_install=$INSTALL_OFFICE_2021_2024_VENTURA
            ;;
        12) # Monterey
            os_name="Monterey"
            url_to_install=$INSTALL_OFFICE_2019_2021_MONTEREY_FINAL
            ;;
        11) # Big Sur
            os_name="Big Sur"
            url_to_install=$INSTALL_OFFICE_2019_2021_BIGSURE
            ;;
        10) # OS X
            case $os_version_minor in
                15) os_name="Catalina"; url_to_install=$INSTALL_OFFICE_2019_2021_CATALINA ;;
                14) os_name="Mojave"; url_to_install=$INSTALL_OFFICE_2019_MOJAVE ;;
                13) os_name="High Sierra"; url_to_install=$INSTALL_OFFICE_2019_HIGHSIERRA ;;
                12) os_name="Sierra"; url_to_install=$INSTALL_OFFICE_2019_SIERRA ;;
                11) os_name="El Capitan"; url_to_install=$INSTALL_OFFICE_2016_YOSEMITE ;;
                10) os_name="Yosemite"; url_to_install=$INSTALL_OFFICE_2016_YOSEMITE ;;
                *) os_name="Unsupported OS X" ;;
            esac
            ;;
        *)
            os_name="Unknown"
            ;;
    esac

    clear
    ui_header "INSTALL OFFICE"
    echo "macOS $os_name $os_version_full terdeteksi."
    echo

    if [[ -n "$url_to_install" ]]; then
        echo "Versi Office yang direkomendasikan untuk OS Anda telah ditemukan."
        echo
        ui_item 1 "Install Versi Rekomendasi"
        ui_item 2 "Pilih Versi Lain (Manual)"
        ui_back "Kembali ke Menu Utama"
        echo
        echo -n "Pilih opsi [1, 2, 0]: "
        read -r choice

        case $choice in
            1)
                handle_file "$url_to_install"
                ;;
            2)
                submenu_installoffice_manual
                ;;
            0)
                return
                ;;
            *)
                echo "Pilihan tidak valid!"
                ;;
        esac
    else
        echo "Tidak ada versi rekomendasi untuk OS Anda. Silakan pilih dari daftar manual."
        sleep 2
        submenu_installoffice_manual
    fi

    echo
    pause_key "Tekan ENTER untuk kembali ke menu utama..."
}

submenu_installapps() {
    while true; do
        ui_header "INSTALL APLIKASI"
        ui_item 1 "Google Chrome"
        ui_item 2 "Mozilla Firefox"
        ui_item 3 "Visual Studio Code"
        ui_item 4 "VLC Media Player"
        ui_item 5 "IINA (pemutar video)"
        ui_item 6 "Telegram"
        ui_item 7 "Zoom"
        ui_item 8 "Spotify"
        ui_item 9 "OBS Studio"
        ui_item 10 "Rectangle (window manager)"
        ui_item 11 "WhatsApp"
        ui_item 12 "Discord"
        ui_item 13 "Slack"
        ui_item 14 "Notion"
        ui_item 15 "Figma"
        ui_item 16 "Brave Browser"
        ui_item 17 "HandBrake"
        ui_item 18 "balenaEtcher"
        ui_back "Kembali ke Menu Utama"
        printf '  >> Pilih opsi: '
        read -r app_choice
        case $app_choice in
            1) handle_file "https://dl.google.com/chrome/mac/universal/stable/GGRO/googlechrome.dmg" ;;
            2) handle_file "https://download.mozilla.org/?product=firefox-latest-ssl&os=osx&lang=en-US" ;;
            3) handle_file "https://update.code.visualstudio.com/latest/darwin-universal/stable" ;;
            4) handle_file "https://get.videolan.org/vlc/3.0.21/macosx/vlc-3.0.21-universal.dmg" ;;
            5) handle_file "$(latest_or iina/iina '\.dmg$' 'https://dl.iina.io/IINA.v1.3.5.dmg')" ;;
            6) handle_file "https://telegram.org/dl/macos" ;;
            7) handle_file "https://zoom.us/client/latest/Zoom.pkg" ;;
            8) handle_file "https://download.scdn.co/SpotifyInstaller.zip" ;;
            9) if [[ "$(uname -m)" == "arm64" ]]; then
                   handle_file "$(latest_or obsproject/obs-studio 'macos-apple\.dmg$' '')"
               else
                   handle_file "$(latest_or obsproject/obs-studio 'macos-intel\.dmg$' '')"
               fi ;;
            10) handle_file "$(latest_or rxhanson/Rectangle '\.dmg$' '')" ;;
            11) handle_file "https://web.whatsapp.com/desktop/mac_native/release/" ;;
            12) handle_file "https://discord.com/api/download?platform=osx" ;;
            13) handle_file "https://slack.com/ssb/download-osx-universal" ;;
            14) handle_file "https://www.notion.so/desktop/mac-universal/download" ;;
            15) handle_file "https://desktop.figma.com/mac-installer/Figma.zip" ;;
            16) handle_file "https://laptop-updates.brave.com/latest/osx" ;;
            17) handle_file "$(latest_or HandBrake/HandBrake 'HandBrake-[0-9][^/]*\.dmg$' '')" ;;
            18) if [[ "$(uname -m)" == "arm64" ]]; then
                    handle_file "$(latest_or balena-io/etcher 'arm64\.dmg$' '')"
                else
                    handle_file "$(latest_or balena-io/etcher 'x64\.dmg$' '')"
                fi ;;
            0) return ;;
            *) echo "  Pilihan tidak valid!"; sleep 1; continue ;;
        esac
        pause_key "Tekan ENTER untuk kembali ke menu..."
    done
}

submenu_poweruser() {
    while true; do
        clear
        ui_header "POWER USER TOOLS"
        echo "Homebrew adalah package manager esensial untuk macOS."
        echo
        ui_item 1 "Install Homebrew"
        ui_back "Kembali ke Menu Utama"
        echo -n "Pilih opsi: "
        read -r choice

        case $choice in
            1)
                echo
                echo "Perintah instalasi Homebrew akan dijalankan."
                echo "Ini akan mengunduh dan menjalankan skrip dari situs resmi Homebrew."
                echo -n "Lanjutkan? (y/N): "
                read -r confirm
                if [[ "$confirm" =~ ^[Yy]$ ]]; then
                    echo "Menjalankan installer Homebrew..."
                    eval "$HOMEBREW_INSTALL_COMMAND"
                else
                    echo "Instalasi dibatalkan."
                fi
                ;;
            0)
                return
                ;;
            *)
                echo "Pilihan tidak valid!"
                ;;
        esac
        echo
        pause_key "Tekan ENTER untuk kembali ke menu..."
    done
}

# Sub-menu Aktivasi Office
submenu_activeoffice() {
    while true; do
        ui_header "ACTIVATION OFFICE"
        ui_item 1 "Office 2011"
        ui_item 2 "Office 2016"
        ui_item 3 "Office 2019"
        ui_item 4 "Office 2021"
        ui_item 5 "Office 2024"
        ui_item 6 "Office Reset"
        ui_item 7 "License Removal Tool"
        ui_back "Back to menu"
        printf '  >> Input Option [0-7]: '
        read -r subpilih

        case $subpilih in
            1) echo -e "\n\n Pilih salah satu serial number di bawah dan masukan di office 2011.." ;
               echo -e "╔═══════════════════════════════╗\n" ;
               echo -e "  2WBVT-PTKRB-2RH2B-X2DYY-QBXP4" ;
               echo -e "  V22QX-RC6F3-CMWP7-WV6DH-K29P7" ;
               echo -e "  KCDHJ-KGTKV-788PG-WVBQT-GRWX8" ;
               echo -e "  4FVWX-W7Q37-GKYMW-JDWWR-89763" ;
               echo -e "  6JTF2-PM3PD-62WQY-TBC3V-H7KKC" ;
               echo -e "  4D484-GT8D2-CMR2M-WBJ49-GWFTD" ;
               echo -e "  KB3V9-3T4X4-32YR6-MX62Q-CVMK4" ;
               echo -e "  YPWTM-X3QR3-QHV8Q-9QH9H-RMHX3" ;
               echo -e "  C7TTK-M29H8-9H7JR-P82WG-2DCDW\n" ;
               echo "╚═══════════════════════════════╝" ;;
            2) handle_file "$ACT_OFFICE_2016" ;;
            3) handle_file "$ACT_OFFICE_2019" ;;
            4) handle_file "$ACT_OFFICE_2021" ;;
            5) handle_file "$ACT_OFFICE_2024" ;;
            6) handle_file "$ACT_OFFICE_RESET" ;;
            7) handle_file "$ACT_OFFICE_LICENSE_REMOVAL_TOOL" ;;
            0) return ;;
            *) echo "Pilihan tidak valid!" ;;
        esac

        echo
        pause_key "Tekan ENTER untuk kembali ke menu..."
    done
}

submenu_tools() {
    while true; do
        ui_header "TOOLS"
        ui_item 1 "Mist (macOS installer downloader)"
        ui_item 2 "Bombardier"
        ui_item 3 "Sentinel"
        ui_item 4 "PearCleaner"
        ui_item 5 "Office Reset"
        ui_item 6 "Adobe CC Cleaner Tool"
        ui_item 7 "AppCleaner"
        ui_item 8 "The Unarchiver"
        ui_item 9 "Keka File Archiver"
        ui_item 10 "Stats System Monitor"
        ui_back "Kembali ke Menu Utama"
        printf '  >> Pilih opsi: '
        read -r subpilih
        case $subpilih in
            1) handle_file "$(latest_or ninxsoft/Mist '\.pkg$' "$MIST")" ;;
            2) handle_file "$(latest_or ninxsoft/Bombardier '\.pkg$' "$BOMBARDIER")" ;;
            3)
                if [[ "$(uname -m)" == "arm64" ]]; then
                    echo "Apple Silicon (ARM) terdeteksi."
                    handle_file "$(latest_or alienator88/Sentinel 'arm.*\.zip$' "$SENTINEL_ARM")"
                else
                    echo "Intel terdeteksi."
                    handle_file "$(latest_or alienator88/Sentinel 'intel.*\.zip$' "$SENTINEL_INTEL")"
                fi ;;
            4) handle_file "$(latest_or alienator88/Pearcleaner '\.dmg$' "$PEARCLEANER")" ;;
            5) handle_file "$ACT_OFFICE_RESET" ;;
            6) handle_file "$ADOBE_CC_CLEANER" ;;
            7) handle_file "$APP_CLEANER" ;;
            8) handle_file "$THE_UNARCHIVER" ;;
            9) handle_file "$KEKA" ;;
            10) handle_file "$(latest_or exelban/stats '\.dmg$' "$STATS")" ;;
            0) return ;;
            *) echo "  Pilihan tidak valid!"; sleep 1; continue ;;
        esac
        pause_key "Tekan ENTER untuk kembali ke menu..."
    done
}

# Menu utama

C_RESET=$'\033[0m'
C_CYAN=$'\033[1;36m'
C_BLUE=$'\033[1;34m'
C_DIM=$'\033[2m'
C_GREEN=$'\033[1;32m'

show_banner() {
    clear
    echo "${C_BLUE}┌─────────────────────────────────────────────────┐${C_RESET}"
    echo "${C_BLUE}│${C_RESET}  ${C_CYAN}███████╗ █████╗ ██████╗  ██████╗  █████╗${C_RESET}"
    echo "${C_BLUE}│${C_RESET}  ${C_CYAN}██╔════╝██╔══██╗██╔══██╗██╔════╝ ██╔══██╗${C_RESET}"
    echo "${C_BLUE}│${C_RESET}  ${C_CYAN}███████╗███████║██████╔╝██║  ███╗███████║${C_RESET}"
    echo "${C_BLUE}│${C_RESET}  ${C_CYAN}╚════██║██╔══██║██╔══██╗██║   ██║██╔══██║${C_RESET}"
    echo "${C_BLUE}│${C_RESET}  ${C_CYAN}███████║██║  ██║██║  ██║╚██████╔╝██║  ██║${C_RESET}"
    echo "${C_BLUE}│${C_RESET}  ${C_CYAN}╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═╝${C_RESET}"
    printf "${C_BLUE}│${C_RESET}  ${C_DIM}%-47s${C_RESET}
" "AURORATOOLKIT · macOS"
    printf "${C_BLUE}│${C_RESET}  ${C_DIM}%-47s${C_RESET}
" "$(sw_vers -productName) $(sw_vers -productVersion) · $(uname -m)"
    echo "${C_BLUE}└─────────────────────────────────────────────────┘${C_RESET}"
    echo
}

while true; do
    show_banner
    ui_item 1 "Aktivasi Microsoft Office"
    ui_item 2 "Install Office"
    ui_item 3 "Install Aplikasi"
    ui_item 4 "Tools"
    ui_item 5 "Power User Tools"
    echo
    printf "  ${C_GREEN}[0]${C_RESET}  Keluar\n"
    echo
    printf '  >> Pilih opsi [0-5]: '
    read -r pilihan

    case $pilihan in
      1) submenu_activeoffice ;;
      2) submenu_installoffice ;;
      3) submenu_installapps ;;
      4) submenu_tools ;;
      5) submenu_poweruser ;;
      0) echo; echo "  Bye..  👋"; exit 0 ;;
      *) echo "  Pilihan tidak valid!"; sleep 1 ;;
    esac
done
