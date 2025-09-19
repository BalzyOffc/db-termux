#!/bin/bash
# tools.sh - Multi Tools Termux (Spam NGL, Lacak IP)
# Role: Owner & User
# Data login tersimpan di GitHub raw file (users.json)

GITHUB_RAW="https://raw.githubusercontent.com/username/repo/main/users.json"
LOCAL_DB="users.json"
SCRIPT_URL="https://raw.githubusercontent.com/username/repo/main/tools.sh"

# --- Fungsi animasi login BALZY ---
animasi_login() {
    clear
    cols=$(tput cols)
    text="BALZY TOOLS"
    len=${#text}
    pos=$(( (cols - len) / 2 ))

    echo ""
    for ((i=1; i<=len; i++)); do
        printf "%*s" $pos ""
        echo -n "${text:0:i}"
        sleep 0.1
        clear
    done

    # Tampilkan full text dengan gaya
    for i in {1..3}; do
        printf "%*s" $pos ""
        echo -e "\e[1;36m$text\e[0m"
        sleep 0.3
        clear
        sleep 0.1
    done

    printf "%*s" $pos ""
    echo -e "\e[1;32m$text\e[0m"
    echo ""
    sleep 1
}

# --- Function ambil data user dari GitHub ---
update_users() {
    curl -s -o $LOCAL_DB $GITHUB_RAW
}

# --- Login system ---
login() {
    update_users
    echo "=== LOGIN SYSTEM ==="
    read -p "Username: " USERNAME
    read -sp "Password: " PASSWORD
    echo ""

    ROLE=$(jq -r --arg u "$USERNAME" --arg p "$PASSWORD" '.users[] | select(.username==$u and .password==$p) | .role' $LOCAL_DB)

    if [[ -z "$ROLE" ]]; then
        echo "Login gagal ❌"
        exit 1
    else
        echo "Login berhasil ✅ (Role: $ROLE)"
    fi
}

# --- Exit function ---
keluar() {
    echo "Bye byee $USERNAME 👋"
    exit 0
}

# --- Menu utama ---
menu_user() {
    while true; do
        echo "=== MENU USER ==="
        echo "1. Spam NGL"
        echo "2. Lacak IP"
        echo "0. Keluar"
        read -p "Pilih: " choice
        case $choice in
            1) spam_ngl ;;
            2) lacak_ip ;;
            0) keluar ;;
            *) echo "Pilihan salah!" ;;
        esac
    done
}

menu_owner() {
    while true; do
        echo "=== MENU OWNER ==="
        echo "1. Menu User"
        echo "2. Tambah User"
        echo "3. Auto Update Script"
        echo "0. Keluar"
        read -p "Pilih: " choice
        case $choice in
            1) menu_user ;;
            2) tambah_user ;;
            3) auto_update ;;
            0) keluar ;;
            *) echo "Pilihan salah!" ;;
        esac
    done
}

# --- Fungsi Spam NGL ---
spam_ngl() {
    read -p "Masukkan URL NGL: " url
    read -p "Masukkan pesan: " message
    read -p "Jumlah spam: " total
    read -p "Delay antar spam (detik): " delay
    username=$(echo "$url" | awk -F/ '{print $NF}')
    echo "Mulai spam ke $username 🌀"
    for ((i=1;i<=total;i++)); do
        curl -s -X POST "https://ngl.link/api/submit" \
            -H "Content-Type: application/x-www-form-urlencoded" \
            --data "username=$username&question=$message&deviceId=29f168cd-25b" > /dev/null
        echo "[$i/$total] Sent"
        sleep $delay
    done
    echo "Selesai ✅"
}

# --- Fungsi Lacak IP ---
lacak_ip() {
    read -p "Masukkan IP: " ip
    curl -s "http://ip-api.com/json/$ip" | jq
}

# --- Fungsi Tambah User (Owner only) ---
tambah_user() {
    read -p "Masukkan username baru: " new_user
    read -sp "Masukkan password baru: " new_pass
    echo ""
    read -p "Role (user/owner): " new_role

    jq --arg u "$new_user" --arg p "$new_pass" --arg r "$new_role" \
       '.users += [{"username":$u,"password":$p,"role":$r}]' $LOCAL_DB > tmp.json && mv tmp.json $LOCAL_DB

    echo "User berhasil ditambahkan ✅"
    echo "Upload manual $LOCAL_DB ke GitHub agar tersimpan permanen."
}

# --- Fungsi Auto Update (Owner only) ---
auto_update() {
    echo "Mengambil update dari GitHub..."
    curl -s -o tools.sh $SCRIPT_URL
    chmod +x tools.sh
    echo "Update selesai ✅ jalankan ulang script."
    exit 0
}

# --- Main Program ---
animasi_login
login
if [[ "$ROLE" == "owner" ]]; then
    menu_owner
else
    menu_user
fi
