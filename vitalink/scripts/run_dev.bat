@echo off
REM ==============================================================================
REM Script de demarrage VitaLink - Developpement sur telephone Android physique
REM Version Windows (.bat)
REM ==============================================================================
REM
REM Prerequis :
REM   - Telephone Android connecte en USB ET sur le meme reseau Wi-Fi que le PC
REM   - Debogage USB active sur le telephone
REM   - Flutter SDK installe (version >= 3.22.0)
REM   - Python 3 et Django installes
REM
REM Utilisation :
REM   scripts\run_dev.bat
REM
REM ==============================================================================

setlocal enabledelayedexpansion

echo ==========================================
echo    VitaLink - Demarrage developpement
echo ==========================================
echo.

REM Etape 1 : Detection de l'adresse IP locale
echo [1/5] Detection de l'adresse IP locale...

REM Recuperer l'IPv4 du Wi-Fi
for /f "tokens=3 delims=: " %%i in ('netsh interface ip show address "Wi-Fi" ^| findstr "Adresse IP"') do set LOCAL_IP=%%i

if "%LOCAL_IP%"=="" (
    for /f "tokens=3 delims=: " %%i in ('netsh interface ip show address "Ethernet" ^| findstr "Adresse IP"') do set LOCAL_IP=%%i
)

if "%LOCAL_IP%"=="" (
    echo ATTENTION: Impossible de detecter l'IP automatiquement.
    echo Entrez l'adresse IP de cette machine (ex: 192.168.1.42) :
    set /p LOCAL_IP="IP: "
)

echo    Adresse IP detectee : %LOCAL_IP%
echo    URL du backend : http://%LOCAL_IP%:8000
echo.

REM Etape 2 : Installation des dependances Python
echo [2/5] Installation des dependances Python...
cd backend
pip install -r requirements.txt
cd ..
echo.

REM Etape 3 : Migration Django et demarrage du serveur
echo [3/5] Configuration du backend Django...

cd backend
echo    Application des migrations...
python manage.py migrate --run-syncdb

echo    Demarrage du serveur Django sur 0.0.0.0:8000...
start "Django Server" /B python manage.py runserver 0.0.0.0:8000
set DJANGO_PID=%!
cd ..

REM Petite pause pour laisser Django demarrer
timeout /t 3 /nobreak >nul
echo.

REM Etape 4 : Detection du telephone
echo [4/5] Detection du telephone Android...
adb devices | findstr /v "List of devices attached" | findstr "device" >nul
if %errorlevel%==0 (
    echo    Telephone detecte !
    adb devices | findstr "device" | findstr /v "List"
) else (
    echo    Aucun telephone detecte via adb.
    echo    Verifiez que le debogage USB est active.
)
echo.

REM Etape 5 : Lancement de l'application Flutter
echo [5/5] Lancement de l'application Flutter...
echo    Utilisation de l'IP : %LOCAL_IP%
echo.
echo    flutter run --dart-define=API_BASE_URL=http://%LOCAL_IP%:8000
echo.

cd frontend
flutter run --dart-define=API_BASE_URL="http://%LOCAL_IP%:8000"

REM Nettoyage : arreter Django quand Flutter est ferme
echo.
echo Arret du serveur Django...
taskkill /F /IM python.exe /FI "WINDOWTITLE eq Django Server" 2>nul
echo Termine.

cd ..
endlocal
