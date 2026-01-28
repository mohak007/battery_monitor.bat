@echo off
title Battery Monitor
echo Battery monitor started. Checking every 30 seconds...
echo Low battery ^<20%% or full 100%% will trigger alerts. Press Ctrl+C to stop.

:loop
REM Get battery charge percentage using WMIC [web:1][web:5][web:17]
for /f "tokens=2 delims==" %%i in ('wmic path Win32_Battery get EstimatedChargeRemaining /value 2^>nul ^| find "EstimatedChargeRemaining"') do set "charge=%%i"

REM Handle no battery or invalid reading
if "%charge%"=="" (
    timeout /t 30 /nobreak >nul
    goto loop
)
if %charge% gtr 100 set "charge=100"

REM Get estimated runtime in minutes (0 if charging) [web:23]
for /f "tokens=2 delims==" %%j in ('wmic path Win32_Battery get EstimatedRunTime /value 2^>nul ^| find "EstimatedRunTime"') do set "runtime=%%j"
if "%runtime%"=="" set runtime=0
if %runtime% gtr 65535 set runtime=0

REM Convert runtime to HH:MM
set /a hours=%runtime%/60, mins=%runtime%%%60
if %mins% lss 10 (set "timestr=%hours%:0%mins%") else (set "timestr=%hours%:%mins%")

REM Show current status briefly
echo [%date% %time%] Battery: %charge%%% - Time left: %timestr% min

REM Alert if low battery (<20% and discharging)
if %charge% lss 20 if %runtime% geq 1 (
    msg * "LOW BATTERY! %charge%%% left (%timestr% remaining). Plug in charger NOW!"
)

REM Alert if full (100%)
if %charge%==100 (
    msg * "BATTERY FULL! 100 percent charged. Safe to unplug charger."
)




timeout /t 30 /nobreak >nul
goto loop
