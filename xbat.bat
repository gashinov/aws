@echo off
setlocal enabledelayedexpansion

:: приведение метки времени к виду yyyymmdd_hhmm
set "d=%DATE%"
set "t=%TIME%"
if "%t:~0,1%"==" " set "t=0%t:~1%"

set "timestamp=%d:~6,4%%d:~3,2%%d:~0,2%_%t:~0,2%%t:~3,2%"

:: лог-файл
set LOGDIR=C:\aws\logs
set LOGFILE=%LOGDIR%\aws__!timestamp!.log

if not exist "%LOGDIR%" (
    mkdir "%LOGDIR%"
)

echo. >> %LOGFILE%
echo ----- Start at !TIME! ----- >> %LOGFILE%
echo. >> %LOGFILE%

:: Выполнение команды
echo Processing dwh files >> %LOGFILE%
echo --- !TIME! >> %LOGFILE%
aws s3 cp --recursive c:\aws\dwh\ s3://optimac/dwh --exact-timestamps --cli-connect-timeout 10 >> "%LOGFILE%" 2>&1

if errorlevel 1 (
    echo !!! ERROR during upload DWH files !!! >>"%LOGFILE%"
)

echo !TIME! --- >> %LOGFILE%

echo. >> %LOGFILE%
echo ----- Done at !TIME! ----- >> %LOGFILE%
echo. >> %LOGFILE%


:: удаление логов старше 7 дней
forfiles /p "%LOGDIR%" /m *.log /d -7 /c "cmd /c del /q @path"
