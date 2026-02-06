@echo off
setlocal EnableDelayedExpansion

echo ================================================
echo       Neo-Checker Windows Settings Repair Tool
echo ================================================
echo.

:: Create temporary PowerShell script in the same directory as the batch file
set "psScript=%~dp0restore_windows_keys.ps1"

echo Creating recovery script...
(
echo # Remove keyboard restrictions
echo Remove-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layout' -Name 'Scancode Map' -ErrorAction SilentlyContinue
echo.
echo # Enable Windows keys
echo Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' -Name 'NoWinKeys' -ErrorAction SilentlyContinue
echo Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer' -Name 'NoWinKeys' -ErrorAction SilentlyContinue
echo.
echo # Enable Task Manager
echo Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' -Name 'DisableTaskMgr' -ErrorAction SilentlyContinue
echo Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name 'DisableTaskMgr' -ErrorAction SilentlyContinue
echo.
echo # Enable keyboard access
echo Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' -Name 'NoKeyboardAccess' -ErrorAction SilentlyContinue
echo.
echo # Reset Task View functionality
echo Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'EnableTaskGroups' -ErrorAction SilentlyContinue
echo Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'VirtualDesktopTaskbarFilter' -ErrorAction SilentlyContinue
echo Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'VirtualDesktopAltTabFilter' -ErrorAction SilentlyContinue
echo.
echo # Restart Explorer to apply changes
echo Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
echo Start-Process explorer
echo.
echo Write-Host 'Windows key combinations have been restored.' -ForegroundColor Green
echo Write-Host 'Please restart your computer for all changes to take effect.' -ForegroundColor Yellow
echo Write-Host 'Press any key to continue...'
echo $null = $Host.UI.RawUI.ReadKey^('NoEcho,IncludeKeyDown'^)
) > "%psScript%"

echo Attempting to restore Windows key functionality...
echo This requires administrative privileges.
echo Please click 'Yes' when prompted for administrator permissions.
timeout /t 2 > nul

:: Create and run VBS elevation script
set "vbsScript=%~dp0elevate.vbs"
(
echo Set UAC = CreateObject^("Shell.Application"^)
echo UAC.ShellExecute "powershell.exe", "-ExecutionPolicy Bypass -File ""%psScript%""", "", "runas", 1
) > "%vbsScript%"

:: Run the VBS script
cscript //nologo "%vbsScript%"

:: Clean up
timeout /t 2 > nul
del "%psScript%" 2>nul
del "%vbsScript%" 2>nul

exit /b 0