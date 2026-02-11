@echo off
setlocal enabledelayedexpansion

:: Starttijd vastleggen
set "start_time=%time%"
echo Build gestart om: %start_time%
echo Target: Alleen RP2350 VGA/HDMI Versies
echo.

set "fixed_string=V6.01.00"
set "extension=.uf2"
set "directory=../"

:: Wissel naar de RP2350 build map
ren buildRP2350L build
cd build

:: 1. PicoMite RP2350 VGA
echo Bouwen: RP2350 VGA...
cmake -G "NMake Makefiles" -DCOMPILE=VGARP2350 ..
nmake
set "filename=PicoMiteRP2350VGA"
if exist "%filename%%fixed_string%%extension%" del "%filename%%fixed_string%%extension%"
copy "PicoMite.uf2" "%directory%%filename%%fixed_string%%extension%"
python ../GetHighestHexAddress.py PicoMite.hex

:: 2. PicoMite RP2350 VGA USB
echo Bouwen: RP2350 VGA USB...
cmake -G "NMake Makefiles" -DCOMPILE=VGAUSBRP2350 ..
nmake
set "filename=PicoMiteRP2350VGAUSB"
if exist "%filename%%fixed_string%%extension%" del "%filename%%fixed_string%%extension%"
copy "PicoMite.uf2" "%directory%%filename%%fixed_string%%extension%"
python ../GetHighestHexAddress.py PicoMite.hex

:: 3. PicoMite RP2350 HDMI (vaak gebruikt als digitale VGA opvolger)
echo Bouwen: RP2350 HDMI...
cmake -G "NMake Makefiles" -DCOMPILE=HDMI ..
nmake
set "filename=PicoMiteHDMI"
if exist "%filename%%fixed_string%%extension%" del "%filename%%fixed_string%%extension%"
copy "PicoMite.uf2" "%directory%%filename%%fixed_string%%extension%"
python ../GetHighestHexAddress.py PicoMite.hex

:: 4. PicoMite RP2350 HDMI USB
echo Bouwen: RP2350 HDMI USB...
cmake -G "NMake Makefiles" -DCOMPILE=HDMIUSB ..
nmake
set "filename=PicoMiteHDMIUSB"
if exist "%filename%%fixed_string%%extension%" del "%filename%%fixed_string%%extension%"
copy "PicoMite.uf2" "%directory%%filename%%fixed_string%%extension%"
python ../GetHighestHexAddress.py PicoMite.hex

:: Map weer terugzetten
cd ..
timeout /t 5 /nobreak
ren build buildRP2350L

:: Eindtijd en resultaat
set "end_time=%time%"
echo.
echo ========================================
echo Build voltooid om: %end_time%
call :elapsed_time "%start_time%" "%end_time%"
endlocal
goto :eof

:elapsed_time
setlocal
set "start=%~1"
for /f "tokens=1-4 delims=:., " %%a in ("%start%") do (set /a "start_h=%%a", "start_m=%%b", "start_s=%%c", "start_ms=%%d")
set "end=%~2"
for /f "tokens=1-4 delims=:., " %%a in ("%end%") do (set /a "end_h=%%a", "end_m=%%b", "end_s=%%c", "end_ms=%%d")
set /a "start_cs=(start_h*360000)+(start_m*6000)+(start_s*100)+start_ms"
set /a "end_cs=(end_h*360000)+(end_m*6000)+(end_s*100)+end_ms"
if %end_cs% lss %start_cs% set /a "end_cs+=8640000"
set /a "diff_cs=end_cs-start_cs", "hours=diff_cs/360000", "remainder=diff_cs%%360000", "minutes=remainder/6000", "remainder=remainder%%6000", "seconds=remainder/100", "centisecs=remainder%%100"
if %hours% lss 10 set "hours=0%hours%"
if %minutes% lss 10 set "minutes=0%minutes%"
if %seconds% lss 10 set "seconds=0%seconds%"
if %centisecs% lss 10 set "centisecs=0%centisecs%"
echo Totale bouwtijd:      %hours%:%minutes%:%seconds%.%centisecs%
echo ========================================
endlocal
goto :eof