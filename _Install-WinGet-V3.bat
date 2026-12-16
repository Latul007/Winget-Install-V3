@echo off
:: BatchGotAdmin
::-------------------------------------
REM  --> Check for permissions
>nul 2>&1 "%SYSTEMROOT%\system32\cacls.exe" "%SYSTEMROOT%\system32\config\system"

REM --> If error flag set, we do not have admin.
if '%errorlevel%' NEQ '0' (
    echo Requesting administrative privileges...
    goto UACPrompt
) else ( goto gotAdmin )

:UACPrompt
    echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\getadmin.vbs"
    set params = %*:"="
    echo UAC.ShellExecute "cmd.exe", "/c %~s0 %params%", "", "runas", 1 >> "%temp%\getadmin.vbs"

    "%temp%\getadmin.vbs"
    del "%temp%\getadmin.vbs"
    exit /B

:gotAdmin
    pushd "%CD%"
    CD /D "%~dp0"
::--------------------------------------

::ENTER YOUR CODE BELOW:
color 0a
set "LenovoType=0"

:MenuOffice
cls
echo.
echo === ETAPE 1 : CHOIX DE LA SUITE BUREAUTIQUE ===
echo.
echo 1. Microsoft 365 Business (32 bits) + Utilitaires
echo 2. LibreOffice + Utilitaires
echo 3. Sans Office (Utilitaires uniquement)
echo 4. Rien (Logiciel du fabricant uniquement)
echo.
Set /p Choix=Le choix: 
If "%Choix%"=="1" goto MenuMarque
If "%Choix%"=="2" goto MenuMarque
If "%Choix%"=="3" goto MenuMarque
If "%Choix%"=="4" goto MenuMarque
goto MenuOffice

:MenuMarque
cls
echo.
echo === ETAPE 2 : CHOIX DU FABRICANT ===
echo.
echo 1. Lenovo
echo 2. HP
echo 3. Dell
echo 4. Dynabook
echo 5. Autre (Aucun logiciel fabricant)
echo.
Set /p Marque=Le choix du fabricant: 
If "%Marque%"=="1" goto MenuLenovo
If "%Marque%"=="2" goto Executer
If "%Marque%"=="3" goto Executer
If "%Marque%"=="4" goto Executer
If "%Marque%"=="5" goto Executer
goto MenuMarque

:MenuLenovo
cls
echo.
echo === ETAPE 3 : EDITION LENOVO VANTAGE ===
echo.
echo 1. Lenovo Commercial Vantage (ThinkPad / ThinkCentre )
echo 2. Lenovo Vantage Standard (IdeaPad / Yoga / Legion / ThinkBook)
echo.
Set /p LenovoType=Le choix Lenovo: 
If "%LenovoType%"=="1" goto Executer
If "%LenovoType%"=="2" goto Executer
goto MenuLenovo

:Executer
cls
title "Deploiement en cours..."
winget source update

:: Si le choix 4 n'a pas ete pris, on installe les utilitaires de base + la bureautique
If NOT "%Choix%"=="4" (
    call :InstallBaseApps
    If "%Choix%"=="1" call :InstallOffice32
    If "%Choix%"=="2" winget install -e --id TheDocumentFoundation.LibreOffice --silent --accept-package-agreements --accept-source-agreements
)

:: Installation du logiciel fabricant (sauf si Autre = 5)
If "%Marque%"=="1" (
    If "%LenovoType%"=="1" winget install -e --id 9NR5B8GVVM13 --silent --accept-package-agreements --accept-source-agreements
    If "%LenovoType%"=="2" winget install -e --id 9WZDNCRFJ4MV --silent --accept-package-agreements --accept-source-agreements
)
If "%Marque%"=="2" (
    winget install -e --id HP.SupportAssistant --silent --accept-package-agreements --accept-source-agreements
)
If "%Marque%"=="3" (
    winget install -e --id XPDCCXDN26VNBT --silent --accept-package-agreements --accept-source-agreements
)
If "%Marque%"=="4" (
    winget install -e --id 9PLV5DTB04KD --silent --accept-package-agreements --accept-source-agreements
)
If "%Marque%"=="5" (
    echo Aucun logiciel fabricant selectionne.
)

timeout -T 5 /nobreak
goto End

:InstallBaseApps
winget install -e --id Google.Chrome.EXE --silent --accept-package-agreements --accept-source-agreements
winget install -e --id Microsoft.Edge --silent --accept-package-agreements --accept-source-agreements
winget install -e --id 7zip.7zip --silent --accept-package-agreements --accept-source-agreements
winget install -e --id VideoLAN.VLC --silent --accept-package-agreements --accept-source-agreements
winget install -e --id TeamViewer.TeamViewer --silent --accept-package-agreements --accept-source-agreements
winget install -e --id Adobe.Acrobat.Reader.64-bit --silent --accept-package-agreements --accept-source-agreements
goto :eof

:InstallOffice32
echo.
echo Preparation et installation de Microsoft 365 Business (32 bits)...
(
echo ^<Configuration^>
echo   ^<Remove All="TRUE" /^>
echo   ^<Add OfficeClientEdition="32" Channel="Current"^>
echo     ^<Product ID="O365BusinessRetail"^>
echo       ^<Language ID="fr-ca" /^>
echo     ^</Product^>
echo   ^</Add^>
echo   ^<Property Name="FORCEAPPSHUTDOWN" Value="TRUE" /^>
echo   ^<Display Level="None" AcceptEULA="TRUE" /^>
echo ^</Configuration^>
) > "%TEMP%\office32.xml"

:: 1. Installer l'outil Office Deployment Tool via winget
winget install -e --id Microsoft.OfficeDeploymentTool --silent --accept-package-agreements --accept-source-agreements

:: 2. Trouver setup.exe et lancer l'installation d'Office 32 bits
set "ODT_PATH="
for /f "delims=" %%i in ('where /r "%ProgramFiles%" setup.exe 2^>nul ^| findstr /i "OfficeDeploymentTool"') do set "ODT_PATH=%%i"
if not defined ODT_PATH (
    for /f "delims=" %%i in ('where /r "%LOCALAPPDATA%\Microsoft\WinGet\Packages" setup.exe 2^>nul') do set "ODT_PATH=%%i"
)

if defined ODT_PATH (
    echo Lancement de l'installation Office 32 bits...
    "%ODT_PATH%" /configure "%TEMP%\office32.xml"
) else (
    echo ERREUR : Impossible de trouver setup.exe de OfficeDeploymentTool.
    pause
)

del /f /q "%TEMP%\office32.xml" 2>nul
goto :eof

:End
@exit