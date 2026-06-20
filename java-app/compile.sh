#!/bin/bash
echo "[*] Dang tao thu muc build 'out'..."
mkdir -p out
echo "[*] Dang bien dich cac tap tin Java..."
javac -d out -cp "lib/*" src/com/logistics/model/*.java src/com/logistics/dao/*.java src/com/logistics/gui/*.java src/com/logistics/benchmark/*.java
if [ $? -ne 0 ]; then
    echo "[-] Bien dich that bai! Vui long kiem tra lai code."
    exit 1
fi
echo "[+] Bien dich thanh cong!"
