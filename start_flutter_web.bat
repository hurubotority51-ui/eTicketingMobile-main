@echo off
set COMSPEC=C:\Windows\System32\cmd.exe
cd /d C:\laragon\eTicketingMobile-main
set LOG=C:\laragon\eTicketingMobile-main\flutter_web.log
C:\flutter\bin\flutter.bat run -d web-server --web-hostname 0.0.0.0 --web-port 3000 > "%LOG%" 2>&1
