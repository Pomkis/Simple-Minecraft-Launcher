@echo off
chcp 1251 >nul
setlocal enabledelayedexpansion

set "settingsFile=settings.txt"

if not exist "%settingsFile%" (
	echo nickname=Player> "%settingsFile%"
	echo console=false>> "%settingsFile%"
	echo useMemorySettings=false>> "%settingsFile%"
	echo Xms=256M>> "%settingsFile%"
	echo Xmx=1G>> "%settingsFile%"
)

for /f "tokens=1,* delims==" %%A in ('findstr "=" "%settingsFile%"') do (
	set "%%A=%%B"
)

:checkJava
java -version >nul 2>&1
if errorlevel 1 (
	echo Java is not installed or not found in PATH!
	echo Please download and install Java from:
	echo https://www.java.com/download/
	echo.
	pause
	exit /b 1
)

:mainMenu
cls
title Simple Minecraft Launcher
color 2
echo Welcome to Minecraft!
echo.
echo 1. Launch (Nickname: %nickname%)
echo 2. Change settings
echo 3. Exit
echo.
set /p choice="Select option: "

if "%choice%"=="1" (
    cls
    color 7
    if /i "%console%"=="true" (
        if /i "%useMemorySettings%"=="true" (
            start "Minecraft Console" java -Djava.library.path=bin/natives -Xms%Xms% -Xmx%Xmx% -cp bin/minecraft.jar;bin/lwjgl.jar;bin/lwjgl_util.jar;bin/jinput.jar net.minecraft.client.Minecraft "%nickname%" ""
        ) else (
            start "Minecraft Console" java -Djava.library.path=bin/natives -cp bin/minecraft.jar;bin/lwjgl.jar;bin/lwjgl_util.jar;bin/jinput.jar net.minecraft.client.Minecraft "%nickname%" ""
        )
        exit
    ) else (
        if /i "%useMemorySettings%"=="true" (
            start javaw -Djava.library.path=bin/natives -Xms%Xms% -Xmx%Xmx% -cp bin/minecraft.jar;bin/lwjgl.jar;bin/lwjgl_util.jar;bin/jinput.jar net.minecraft.client.Minecraft "%nickname%" ""
        ) else (
            start javaw -Djava.library.path=bin/natives -cp bin/minecraft.jar;bin/lwjgl.jar;bin/lwjgl_util.jar;bin/jinput.jar net.minecraft.client.Minecraft "%nickname%" ""
        )
        exit
    )
) else if "%choice%"=="2" (
    goto settingsMenu
) else if "%choice%"=="3" (
    exit
) else (
    goto mainMenu
)

:settingsMenu
cls
title Simple Minecraft Launcher - Settings
color 3

set "consoleSymbol=+"
if /i "!console!"=="false" set "consoleSymbol=-"
set "memorySymbol=+"
if /i "!useMemorySettings!"=="false" set "memorySymbol=-"

echo Change settings
echo 1. Change nickname (current: !nickname!)
echo 2. Console (current: !consoleSymbol!)
echo 3. Use automatic memory settings (current: !memorySymbol!)
echo 4. Change min memory (current: !Xms!)
echo 5. Change max memory (current: !Xmx!)
echo 6. Back
echo.
set /p settingChoice="Select option: "

if "%settingChoice%"=="1" (
	set /p newNickname="Enter new nickname: "
	if not "!newNickname!"=="" set "nickname=!newNickname!"
) else if "%settingChoice%"=="2" (
	if /i "!console!"=="true" (
		set "console=false"
	) else (
		set "console=true"
	)
) else if "%settingChoice%"=="3" (
	if /i "!useMemorySettings!"=="true" (
		set "useMemorySettings=false"
	) else (
		set "useMemorySettings=true"
	)
) else if "%settingChoice%"=="4" (
	set /p newXms="Enter new -Xms value (e.g., 256M): "
	if not "!newXms!"=="" set "Xms=!newXms!"
) else if "%settingChoice%"=="5" (
	set /p newXmx="Enter new -Xmx value (e.g., 1G): "
	if not "!newXmx!"=="" set "Xmx=!newXmx!"
) else if "%settingChoice%"=="6" (
	goto mainMenu
) else (
	echo Invalid choice. Please try again.
	pause
)

(
	echo nickname=!nickname!
	echo console=!console!
	echo useMemorySettings=!useMemorySettings!
	echo Xms=!Xms!
	echo Xmx=!Xmx!
) > "%settingsFile%"

goto settingsMenu
