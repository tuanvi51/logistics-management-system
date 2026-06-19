@echo off
echo [*] Dang tao thu muc build 'out'...
if not exist out mkdir out
echo [*] Dang bien dich cac tap tin Java...
javac -d out -cp "lib/*" src/com/logistics/model/*.java src/com/logistics/dao/*.java src/com/logistics/gui/*.java src/com/logistics/benchmark/*.java
if %errorlevel% neq 0 (
    echo [-] Bien dich that bai! Vui long kiem tra lai code.
    pause
    exit /b %errorlevel%
)
echo [+] Bien dich thanh cong!
