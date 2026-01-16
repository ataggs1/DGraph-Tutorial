@echo off
REM Dgraph Management Utility Script for Windows
REM Provides common operations for managing your Dgraph learning environment

setlocal EnableDelayedExpansion

REM Configuration
set DGRAPH_ALPHA_URL=http://localhost:8080
set DGRAPH_ZERO_URL=http://localhost:6080
set RATEL_URL=http://localhost:8000

REM Check if curl is available
where curl >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] curl is required but not found. Please install curl.
    exit /b 1
)

REM Main script logic
if "%1"=="" goto show_help
if "%1"=="start" goto start_dgraph
if "%1"=="stop" goto stop_dgraph
if "%1"=="status" goto check_dgraph_health
if "%1"=="cluster" goto cluster_status
if "%1"=="reset" goto reset_data
if "%1"=="schema" goto apply_schema
if "%1"=="load" goto load_data
if "%1"=="query" goto query_data
if "%1"=="setup" goto setup_project
if "%1"=="ui" goto open_ui
if "%1"=="help" goto show_help
goto show_help

:start_dgraph
echo ================================
echo Starting Dgraph Services
echo ================================

if exist "..\docker" (
    cd ..\docker
    echo [INFO] Starting Docker Compose services...
    docker-compose up -d
    cd ..\scripts
    
    echo [INFO] Waiting for services to start...
    timeout /t 10 /nobreak >nul
    
    goto check_dgraph_health
) else (
    echo [ERROR] Docker directory not found. Please ensure you're in the scripts directory.
    exit /b 1
)

:stop_dgraph
echo ================================
echo Stopping Dgraph Services
echo ================================

if exist "..\docker" (
    cd ..\docker
    echo [INFO] Stopping Docker Compose services...
    docker-compose down
    cd ..\scripts
) else (
    echo [ERROR] Docker directory not found.
    exit /b 1
)
goto :eof

:check_dgraph_health
echo ================================
echo Checking Dgraph Health
echo ================================

curl -s "%DGRAPH_ALPHA_URL%/health" >nul 2>&1
if %errorlevel% equ 0 (
    echo [INFO] Dgraph Alpha is healthy at %DGRAPH_ALPHA_URL%
) else (
    echo [ERROR] Dgraph Alpha is not responding at %DGRAPH_ALPHA_URL%
    exit /b 1
)

curl.exe -s "%DGRAPH_ZERO_URL%/health" >nul 2>&1
if %errorlevel% equ 0 (
    echo [INFO] Dgraph Zero is healthy at %DGRAPH_ZERO_URL%
) else (
    echo [ERROR] Dgraph Zero is not responding at %DGRAPH_ZERO_URL%
    exit /b 1
)

echo [INFO] All Dgraph services are running!
goto :eof

:reset_data
echo ================================
echo DANGER: Resetting All Data
echo ================================
echo [WARNING] This will DELETE ALL DATA in your Dgraph instance!
set /p confirm="Are you sure? Type 'YES' to continue: "

if "!confirm!"=="YES" (
    echo [INFO] Dropping all data...
    curl.exe -X POST "%DGRAPH_ALPHA_URL%/alter" -d "{\"drop_all\": true}"
    echo [INFO] All data has been dropped!
) else (
    echo [INFO] Data reset cancelled.
)
goto :eof

:apply_schema
if "%~2"=="" (
    echo [ERROR] Usage: %0 schema ^<schema-file^>
    exit /b 1
)

if not exist "%~2" (
    echo [ERROR] Schema file '%~2' not found!
    exit /b 1
)

echo ================================
echo Applying Schema
echo ================================
echo [INFO] Applying schema from: %~2

curl.exe -X POST "%DGRAPH_ALPHA_URL%/alter" --data-binary "@%~2"

echo.
echo [INFO] Schema applied successfully!
goto :eof

:load_data
if "%~2"=="" (
    echo [ERROR] Usage: %0 load ^<data-file^>
    exit /b 1
)

if not exist "%~2" (
    echo [ERROR] Data file '%~2' not found!
    exit /b 1
)

echo ================================
echo Loading Data
echo ================================
echo [INFO] Loading data from: %~2

REM Determine content type based on file extension
echo %~2 | findstr /i "\.json$" >nul
if %errorlevel% equ 0 (
    set content_type=application/json
) else (
    echo %~2 | findstr /i "\.rdf$" >nul
    if %errorlevel% equ 0 (
        set content_type=application/rdf
    ) else (
        echo [WARNING] Unknown file type, assuming JSON
        set content_type=application/json
    )
)

curl.exe -X POST "%DGRAPH_ALPHA_URL%/mutate" --data-binary "@%~2" -H "Content-Type: !content_type!"

echo.
echo [INFO] Data loaded successfully!
goto :eof

:query_data
if "%~2"=="" (
    echo [ERROR] Usage: %0 query ^<query-file^>
    exit /b 1
)

if not exist "%~2" (
    echo [ERROR] Query file '%~2' not found!
    exit /b 1
)

echo ================================
echo Executing Query
echo ================================
echo [INFO] Running query from: %~2

curl.exe -X POST "%DGRAPH_ALPHA_URL%/query" --data-binary "@%~2" -H "Content-Type: application/graphql+-"
goto :eof

:cluster_status
echo ================================
echo Cluster Status
echo ================================

echo [INFO] Zero cluster state:
curl.exe -s "%DGRAPH_ZERO_URL%/state"

echo.
echo [INFO] Alpha cluster state:
curl.exe -s "%DGRAPH_ALPHA_URL%/state"
goto :eof

:setup_project
if "%~2"=="" (
    echo [ERROR] Usage: %0 setup ^<project-name^>
    echo [INFO] Available projects:
    dir /b "..\06-projects" 2>nul | findstr /v "README.md"
    exit /b 1
)

set project_dir=..\06-projects\%~2

if not exist "!project_dir!" (
    echo [ERROR] Project '%~2' not found!
    echo [INFO] Available projects:
    dir /b "..\06-projects" 2>nul | findstr /v "README.md"
    exit /b 1
)

echo ================================
echo Setting up Project: %~2
echo ================================

REM Check if Dgraph is running
curl -s "%DGRAPH_ALPHA_URL%/health" >nul 2>&1
if %errorlevel% neq 0 (
    echo [INFO] Starting Dgraph services first...
    goto start_dgraph
)

REM Apply schema if it exists
if exist "!project_dir!\schema.graphql" (
    echo [INFO] Applying project schema...
    curl.exe -X POST "%DGRAPH_ALPHA_URL%/alter" --data-binary "@!project_dir!\schema.graphql"
    echo.
)

REM Load sample data if it exists
if exist "!project_dir!\sample-data.json" (
    echo [INFO] Loading sample data...
    curl.exe -X POST "%DGRAPH_ALPHA_URL%/mutate" --data-binary "@!project_dir!\sample-data.json" -H "Content-Type: application/json"
    echo.
)

echo [INFO] Project setup complete!
echo [INFO] You can now:
echo   - Open Ratel UI: %RATEL_URL%
echo   - Run queries from: !project_dir!\queries\
echo   - View documentation: !project_dir!\README.md
goto :eof

:open_ui
echo ================================
echo Opening Dgraph Ratel UI
echo ================================
start %RATEL_URL%
goto :eof

:show_help
echo Dgraph Learning Project Management Script
echo.
echo Usage: %0 ^<command^> [options]
echo.
echo Commands:
echo   start                   - Start Dgraph services
echo   stop                    - Stop Dgraph services
echo   status                  - Check Dgraph health
echo   cluster                 - Show cluster status
echo   reset                   - Reset all data (DANGEROUS!)
echo   schema ^<file^>           - Apply schema from file
echo   load ^<file^>             - Load data from file
echo   query ^<file^>            - Execute query from file
echo   setup ^<project^>         - Setup and initialize a project
echo   ui                      - Open Ratel UI in browser
echo   help                    - Show this help
echo.
echo Examples:
echo   %0 start
echo   %0 setup social-media
echo   %0 schema ..\02-schema-design\schemas\movie-database.graphql
echo   %0 load ..\03-mutations\sample-data.json
echo   %0 query ..\04-queries\examples\user-feed.graphql
goto :eof