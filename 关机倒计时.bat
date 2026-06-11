@echo off
chcp 65001 >nul
title 定时系统操作 - 菜单版
setlocal EnableExtensions EnableDelayedExpansion

set "SHUT=%SystemRoot%\System32\shutdown.exe"
set "RUNDLL=%SystemRoot%\System32\rundll32.exe"

:main
cls
echo ==================================
echo       定时系统操作 - 菜单版
echo ==================================
echo.
echo  1. 定时关机
echo  2. 定时重启
echo  3. 定时休眠
echo  4. 定时注销
echo  5. 定时锁屏
echo  6. 取消已登记的关机/重启
echo  7. 退出
echo.
echo 说明：
echo - 输入分钟数时，填 0 可立即执行
echo - 倒计时过程中，按 C 取消当前任务
echo - 倒计时过程中，按 M 返回主菜单
echo.

choice /c 1234567 /n /m "请选择功能："

if errorlevel 7 exit /b
if errorlevel 6 goto cancel_system_task
if errorlevel 5 (
    set "mode=lock"
    set "modeName=锁屏"
    goto ask_time
)
if errorlevel 4 (
    set "mode=logout"
    set "modeName=注销"
    goto ask_time
)
if errorlevel 3 (
    set "mode=hibernate"
    set "modeName=休眠"
    goto ask_time
)
if errorlevel 2 (
    set "mode=restart"
    set "modeName=重启"
    goto ask_time
)
if errorlevel 1 (
    set "mode=shutdown"
    set "modeName=关机"
    goto ask_time
)

goto main

:cancel_system_task
cls
"%SHUT%" /a >nul 2>&1
echo 已尝试取消系统中已登记的关机或重启任务。
echo.
echo 注意：
echo 本程序自己的倒计时任务，需要在倒计时界面按 C 取消。
echo.
pause
goto main

:ask_time
cls
echo ==================================
echo       定时系统操作 - 菜单版
echo ==================================
echo.
echo 当前选择：!modeName!
echo.
set /p mins=请输入倒计时时长（单位：分钟，填 0 立即执行）： 

if not defined mins goto invalid_time
for /f "delims=0123456789" %%a in ("!mins!") do goto invalid_time

set /a total=!mins!*60

if "!mins!"=="0" goto do_action

:countdown
cls
set /a hh=total/3600
set /a mm=(total%%3600)/60
set /a ss=total%%60

if !hh! LSS 10 set "hh=0!hh!"
if !mm! LSS 10 set "mm=0!mm!"
if !ss! LSS 10 set "ss=0!ss!"

echo ==================================
echo       定时系统操作 - 菜单版
echo ==================================
echo.
echo 当前任务：!modeName!
echo 剩余时间：!hh!:!mm!:!ss!
echo.
echo [C] 取消当前任务
echo [M] 返回主菜单
echo.

if !total! LEQ 0 goto do_action

choice /c CMN /n /t 1 /d N >nul

if errorlevel 3 (
    set /a total-=1
    goto countdown
)
if errorlevel 2 goto main
if errorlevel 1 goto cancel_current

goto countdown

:do_action
cls
echo 正在执行：!modeName! ...
echo.

if /i "!mode!"=="shutdown" goto action_shutdown
if /i "!mode!"=="restart" goto action_restart
if /i "!mode!"=="hibernate" goto action_hibernate
if /i "!mode!"=="logout" goto action_logout
if /i "!mode!"=="lock" goto action_lock

echo 未知操作。
pause
goto main

:action_shutdown
"%SHUT%" /s /t 0 /c "倒计时结束，系统即将关机。"
goto action_check

:action_restart
"%SHUT%" /r /t 0 /c "倒计时结束，系统即将重启。"
goto action_check

:action_hibernate
"%SHUT%" /h
goto action_check

:action_logout
"%SHUT%" /l
goto action_check

:action_lock
"%RUNDLL%" user32.dll,LockWorkStation
goto action_check

:action_check
if errorlevel 1 (
    echo 执行失败。
    echo.
    if /i "!mode!"=="hibernate" (
        echo 休眠失败通常是系统未开启休眠功能。
        echo 可尝试用管理员身份运行：
        echo powercfg -h on
        echo.
    )
    pause
    goto main
)

exit /b

:cancel_current
cls
echo 已取消当前任务：!modeName!
echo.
pause
goto main

:invalid_time
echo.
echo 输入无效，请输入大于等于 0 的整数分钟数。
echo.
pause
goto ask_time