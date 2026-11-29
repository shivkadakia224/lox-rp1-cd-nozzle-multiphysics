echo off
set LOCALHOST=%COMPUTERNAME%
set KILL_CMD="C:\PROGRA~1\ANSYSI~1\ANSYSS~1\v252\fluent/ntbin/win64/winkill.exe"

start "tell.exe" /B "C:\PROGRA~1\ANSYSI~1\ANSYSS~1\v252\fluent\ntbin\win64\tell.exe" ShivsLaptop 54859 CLEANUP_EXITING
timeout /t 1
"C:\PROGRA~1\ANSYSI~1\ANSYSS~1\v252\fluent\ntbin\win64\kill.exe" tell.exe
if /i "%LOCALHOST%"=="ShivsLaptop" (%KILL_CMD% 31572) 
if /i "%LOCALHOST%"=="ShivsLaptop" (%KILL_CMD% 16164) 
if /i "%LOCALHOST%"=="ShivsLaptop" (%KILL_CMD% 11484)
del "C:\Users\ShivK\OneDrive\Desktop\personal project\cleanup-fluent-ShivsLaptop-16164.bat"
