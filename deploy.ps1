#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Nuzlocke Tracker Portable Deployment Script

.DESCRIPTION
    Creates a portable, standalone version of the Nuzlocke Tracker
    with streaming capabilities for easy distribution and use.

.PARAMETER OutputPath
    Directory where the portable version will be created
    Default: ../NuzlockeTracker-Portable

.PARAMETER Clean
    Remove existing output directory before deployment

.EXAMPLE
    .\deploy-new.ps1
    .\deploy-new.ps1 -OutputPath "C:\MyFolder\NuzlockePortable" -Clean
#>

param(
    [string]$OutputPath = "..\NuzlockeTracker-Portable",
    [switch]$Clean,
    [switch]$Help
)

# Help display
if ($Help) {
    Get-Help $MyInvocation.MyCommand.Definition -Detailed
    exit 0
}

# Color scheme
$Colors = @{
    Header = 'Cyan'
    Success = 'Green' 
    Info = 'White'
    Warning = 'Yellow'
    Error = 'Red'
    Progress = 'DarkGreen'
}

function Write-Header {
    param([string]$Text)
    Write-Host $Text -ForegroundColor $Colors.Header
    Write-Host ("=" * $Text.Length) -ForegroundColor $Colors.Header
}

function Write-Success {
    param([string]$Text)
    Write-Host "✅ $Text" -ForegroundColor $Colors.Success
}

function Write-Progress {
    param([string]$Text)
    Write-Host "  [OK] $Text" -ForegroundColor $Colors.Progress
}

function Write-Info {
    param([string]$Text)
    Write-Host $Text -ForegroundColor $Colors.Info
}

function Write-Warning {
    param([string]$Text)
    Write-Host "⚠️  $Text" -ForegroundColor $Colors.Warning
}

function Write-Error {
    param([string]$Text)
    Write-Host "❌ $Text" -ForegroundColor $Colors.Error
}

# Main deployment function
function Deploy-NuzlockeTracker {
    Write-Header "🔥 Nuzlocke Tracker Portable Deployment"
    Write-Info ""
    
    # Validate source directory
    if (-not (Test-Path "package.json")) {
        Write-Error "package.json not found! Please run this script from the nuzlocke.app directory."
        exit 1
    }
    
    if (-not (Test-Path "src")) {
        Write-Error "src directory not found! Please run this script from the nuzlocke.app directory."
        exit 1
    }
    
    Write-Info "Source directory validated ✓"
    Write-Info "Output path: $OutputPath"
    Write-Info ""
    
    # Clean existing deployment
    if ($Clean -and (Test-Path $OutputPath)) {
        Write-Warning "Cleaning existing deployment directory..."
        try {
            Remove-Item -Path $OutputPath -Recurse -Force
            Write-Success "Existing directory cleaned"
        }
        catch {
            Write-Error "Failed to clean directory: $($_.Exception.Message)"
            exit 1
        }
    }
    
    # Create directory structure
    Write-Info "Creating directory structure..."
    $Directories = @("app", "shortcuts", "docs")
    
    foreach ($dir in $Directories) {
        $fullPath = Join-Path $OutputPath $dir
        try {
            New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
            Write-Progress "$dir/"
        }
        catch {
            Write-Error "Failed to create directory $dir`: $($_.Exception.Message)"
            exit 1
        }
    }
    
    # Copy application files
    Write-Info ""
    Write-Info "Copying application files..."
    
    $AppFiles = @(
        "package.json",
        "yarn.lock",
        "svelte.config.js", 
        "vite.config.js",
        "tailwind.config.cjs",
        "postcss.config.cjs",
        "jsconfig.json",
        "standalone-server.js"
    )
    
    foreach ($file in $AppFiles) {
        if (Test-Path $file) {
            try {
                Copy-Item -Path $file -Destination "$OutputPath\app\" -Force
                Write-Progress $file
            }
            catch {
                Write-Error "Failed to copy $file`: $($_.Exception.Message)"
                exit 1
            }
        } else {
            Write-Warning "$file not found - skipping"
        }
    }
    
    # Copy directories
    $AppDirectories = @("src", "static")
    
    foreach ($dir in $AppDirectories) {
        if (Test-Path $dir) {
            try {
                Copy-Item -Path $dir -Destination "$OutputPath\app\" -Recurse -Force
                Write-Progress "$dir/"
            }
            catch {
                Write-Error "Failed to copy directory $dir`: $($_.Exception.Message)"
                exit 1
            }
        } else {
            Write-Warning "$dir directory not found - skipping"
        }
    }
    
    # Create startup scripts
    Write-Info ""
    Write-Info "Creating startup scripts..."
    
    Create-StartupScripts -OutputPath $OutputPath
    Create-BrowserShortcuts -OutputPath $OutputPath
    Create-Documentation -OutputPath $OutputPath
    
    # Final success message
    Write-Info ""
    Write-Header "🎉 Deployment Complete!"
    Write-Info ""
    Write-Success "Portable Nuzlocke Tracker created successfully!"
    Write-Info "Location: $OutputPath"
    Write-Info ""
    Write-Info "Next steps:"
    Write-Info "1. Navigate to: $OutputPath"
    Write-Info "2. Run: start-both.bat"
    Write-Info "3. Wait for first-time setup (installs dependencies)"
    Write-Info "4. Open browser shortcuts in shortcuts/ folder"
    Write-Info ""
    Write-Info "🎥 For streaming: Use OBS Overlay.url after both servers are running"
    Write-Info "⚙️  For customization: Use Config Tool.url"
    Write-Info ""
    Write-Success "Happy Nuzlocking! 🔥⚔️"
}

function Create-StartupScripts {
    param([string]$OutputPath)
    
    # Main tracker startup script
    $StartTrackerScript = @'
@echo off
title Nuzlocke Tracker - Main Application (Port 5173)
color 0A
echo.
echo  ████████╗██████╗  █████╗  ██████╗██╗  ██╗███████╗██████╗ 
echo  ╚══██╔══╝██╔══██╗██╔══██╗██╔════╝██║ ██╔╝██╔════╝██╔══██╗
echo     ██║   ██████╔╝███████║██║     █████╔╝ █████╗  ██████╔╝
echo     ██║   ██╔══██╗██╔══██║██║     ██╔═██╗ ██╔══╝  ██╔══██╗
echo     ██║   ██║  ██║██║  ██║╚██████╗██║  ██╗███████╗██║  ██║
echo     ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝
echo.
echo  🔥 Starting Nuzlocke Tracker...
echo.

cd /d "%~dp0app"

REM Check if package.json exists
if not exist "package.json" (
    echo ❌ Error: package.json not found!
    echo    Make sure you're running this from the correct directory.
    echo.
    pause
    exit /b 1
)

REM Install dependencies if needed
if not exist "node_modules" (
    echo 📦 Installing dependencies for first time...
    echo    This may take 5-10 minutes depending on your internet connection.
    echo.
    
    where yarn >nul 2>nul
    if %ERRORLEVEL% NEQ 0 (
        echo 🔧 Using npm (yarn not found)...
        npm install --legacy-peer-deps
    ) else (
        echo 🧶 Using yarn...
        yarn install
    )
    
    if %ERRORLEVEL% NEQ 0 (
        echo.
        echo ❌ Failed to install dependencies!
        echo.
        echo 💡 Troubleshooting:
        echo    1. Make sure Node.js is installed: https://nodejs.org/
        echo    2. Check your internet connection
        echo    3. Try running install-dependencies.bat manually
        echo.
        pause
        exit /b 1
    )
    
    echo.
    echo ✅ Dependencies installed successfully!
    echo.
)

REM Start the development server
echo 🚀 Starting development server...
echo.
echo 🌐 Tracker will be available at: http://localhost:5173
echo 🔄 Auto-sync will start automatically for streaming
echo.
echo 💡 Tip: Keep this window open while using the tracker
echo.

where yarn >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    npm run dev
) else (
    yarn dev
)

echo.
echo 🛑 Tracker stopped.
pause
'@

    $StartTrackerScript | Out-File -FilePath "$OutputPath\start-tracker.bat" -Encoding ascii
    Write-Progress "start-tracker.bat"
    
    # API server startup script
    $StartApiScript = @'
@echo off
title Nuzlocke API Server - Streaming Backend (Port 5174)
color 0B
echo.
echo   █████╗ ██████╗ ██╗    ███████╗███████╗██████╗ ██╗   ██╗███████╗██████╗ 
echo  ██╔══██╗██╔══██╗██║    ██╔════╝██╔════╝██╔══██╗██║   ██║██╔════╝██╔══██╗
echo  ███████║██████╔╝██║    ███████╗█████╗  ██████╔╝██║   ██║█████╗  ██████╔╝
echo  ██╔══██║██╔═══╝ ██║    ╚════██║██╔══╝  ██╔══██╗╚██╗ ██╔╝██╔══╝  ██╔══██╗
echo  ██║  ██║██║     ██║    ███████║███████╗██║  ██║ ╚████╔╝ ███████╗██║  ██║
echo  ╚═╝  ╚═╝╚═╝     ╚═╝    ╚══════╝╚══════╝╚═╝  ╚═╝  ╚═══╝  ╚══════╝╚═╝  ╚═╝
echo.
echo  📡 Starting API Server for Streaming...
echo.

cd /d "%~dp0app"

if not exist "standalone-server.js" (
    echo ❌ Error: standalone-server.js not found!
    echo    This file is required for streaming functionality.
    echo.
    pause
    exit /b 1
)

echo 🌐 API Server will be available at: http://localhost:5174
echo 🎥 OBS Overlay: http://localhost:5174/examples/obs-overlay.html
echo ⚙️  Config Tool: http://localhost:5174/examples/obs-config.html
echo.
echo 💡 This server provides real-time data for streaming overlays
echo 🔗 Make sure the main tracker is also running for live data
echo.

node standalone-server.js

echo.
echo 🛑 API Server stopped.
pause
'@

    $StartApiScript | Out-File -FilePath "$OutputPath\start-api.bat" -Encoding ascii
    Write-Progress "start-api.bat"
    
    # Combined startup script
    $StartBothScript = @'
@echo off
title Nuzlocke Tracker - Complete Setup Launcher
color 0E
cls
echo.
echo  ███╗   ██╗██╗   ██╗███████╗██╗      ██████╗  ██████╗██╗  ██╗███████╗
echo  ████╗  ██║██║   ██║╚══███╔╝██║     ██╔═══██╗██╔════╝██║ ██╔╝██╔════╝
echo  ██╔██╗ ██║██║   ██║  ███╔╝ ██║     ██║   ██║██║     █████╔╝ █████╗  
echo  ██║╚██╗██║██║   ██║ ███╔╝  ██║     ██║   ██║██║     ██╔═██╗ ██╔══╝  
echo  ██║ ╚████║╚██████╔╝███████╗███████╗╚██████╔╝╚██████╗██║  ██╗███████╗
echo  ╚═╝  ╚═══╝ ╚═════╝ ╚══════╝╚══════╝ ╚═════╝  ╚═════╝╚═╝  ╚═╝╚══════╝
echo.
echo  🔥 COMPLETE STREAMING SETUP LAUNCHER 🔥
echo.
echo  This will start both required servers:
echo.
echo  📱 Main Tracker    → http://localhost:5173
echo  📡 API Server      → http://localhost:5174  
echo  🎥 OBS Overlay     → http://localhost:5174/examples/obs-overlay.html
echo  ⚙️  Config Tool     → http://localhost:5174/examples/obs-config.html
echo.
echo  💡 First run? Dependencies will be installed automatically
echo     (This may take 5-10 minutes with internet connection)
echo.
echo  🎬 Ready for streaming setup!
echo.
echo  Press any key to start both servers...
pause >nul

echo.
echo 🚀 Starting API Server...
start "Nuzlocke API Server" /min "%~dp0start-api.bat"

echo ⏳ Waiting for API server to initialize...
timeout /t 5 /nobreak >nul

echo 🚀 Starting Main Tracker...
start "Nuzlocke Tracker" "%~dp0start-tracker.bat"

echo.
echo ✅ Both servers are starting!
echo.
echo 📋 Quick Reference:
echo    Main Tracker: http://localhost:5173
echo    API Server:   http://localhost:5174
echo    OBS Overlay:  http://localhost:5174/examples/obs-overlay.html
echo    Config Tool:  http://localhost:5174/examples/obs-config.html
echo.
echo 💡 Use the shortcuts folder for quick browser access
echo 🎥 Add Browser Source in OBS with the overlay URL
echo.
echo 🔄 Both servers will run until you close their windows
echo.
echo Press any key to close this launcher...
pause >nul
'@

    $StartBothScript | Out-File -FilePath "$OutputPath\start-both.bat" -Encoding ascii
    Write-Progress "start-both.bat"
    
    # Dependency installation script
    $InstallDepsScript = @'
@echo off
title Install Dependencies - Nuzlocke Tracker
color 0D
echo.
echo  ██████╗ ███████╗██████╗ ███████╗███╗   ██╗██████╗ ███████╗███╗   ██╗ ██████╗██╗███████╗███████╗
echo  ██╔══██╗██╔════╝██╔══██╗██╔════╝████╗  ██║██╔══██╗██╔════╝████╗  ██║██╔════╝██║██╔════╝██╔════╝
echo  ██║  ██║█████╗  ██████╔╝█████╗  ██╔██╗ ██║██║  ██║█████╗  ██╔██╗ ██║██║     ██║█████╗  ███████╗
echo  ██║  ██║██╔══╝  ██╔═══╝ ██╔══╝  ██║╚██╗██║██║  ██║██╔══╝  ██║╚██╗██║██║     ██║██╔══╝  ╚════██║
echo  ██████╔╝███████╗██║     ███████╗██║ ╚████║██████╔╝███████╗██║ ╚████║╚██████╗██║███████╗███████║
echo  ╚═════╝ ╚══════╝╚═╝     ╚══════╝╚═╝  ╚═══╝╚═════╝ ╚══════╝╚═╝  ╚═══╝ ╚═════╝╚═╝╚══════╝╚══════╝
echo.
echo  📦 Installing Nuzlocke Tracker Dependencies
echo.

cd /d "%~dp0app"

echo 🔍 System Check:
echo    Node.js: 
node --version 2>nul || echo     ❌ Not installed! Download from: https://nodejs.org/
echo    npm: 
npm --version 2>nul || echo     ❌ Not available!
echo    yarn: 
yarn --version 2>nul || echo     ⚠️  Not installed (optional)
echo.

echo 📋 Requirements:
echo    ✅ Node.js 16+ (LTS recommended)
echo    ✅ Internet connection
echo    ✅ ~100MB free space
echo.
echo 💡 This will download and install all required packages
echo    for the Nuzlocke Tracker to work properly.
echo.
pause

echo 📦 Installing dependencies...
echo.

where yarn >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo 🔧 Using npm (Yarn not found)
    npm install --legacy-peer-deps
) else (
    echo 🧶 Using Yarn
    yarn install
)

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ✅ SUCCESS! Dependencies installed successfully!
    echo.
    echo 🚀 You can now run start-both.bat to start the tracker
    echo 📁 Or use the shortcuts in the shortcuts/ folder
) else (
    echo.
    echo ❌ FAILED! Error installing dependencies
    echo.
    echo 🛠️  Troubleshooting:
    echo    1. Make sure Node.js is installed: https://nodejs.org/
    echo    2. Check your internet connection
    echo    3. Make sure you have administrator privileges
    echo    4. Try closing antivirus temporarily
    echo.
    echo 💬 If problems persist, try:
    echo    npm cache clean --force
    echo    npm install --legacy-peer-deps --verbose
)

echo.
pause
'@

    $InstallDepsScript | Out-File -FilePath "$OutputPath\install-dependencies.bat" -Encoding ascii
    Write-Progress "install-dependencies.bat"
}

function Create-BrowserShortcuts {
    param([string]$OutputPath)
    
    $ShortcutTargets = @{
        "Main Tracker" = "http://localhost:5173"
        "API Server" = "http://localhost:5174" 
        "OBS Overlay" = "http://localhost:5174/examples/obs-overlay.html"
        "Config Tool" = "http://localhost:5174/examples/obs-config.html"
        "API Status" = "http://localhost:5174/api/external?endpoint=status"
    }
    
    foreach ($name in $ShortcutTargets.Keys) {
        $url = $ShortcutTargets[$name]
        $shortcutPath = "$OutputPath\shortcuts\$name.url"
        
        $shortcutContent = @"
[InternetShortcut]
URL=$url
IconFile=shell32.dll
IconIndex=14
"@
        
        $shortcutContent | Out-File -FilePath $shortcutPath -Encoding ascii
        Write-Progress "$name.url"
    }
}

function Create-Documentation {
    param([string]$OutputPath)
    
    # Main README
    $ReadmeContent = @"
🔥 NUZLOCKE TRACKER PORTABLE EDITION
===================================

Welcome to your complete Nuzlocke tracking and streaming solution!

🚀 QUICK START (3 Easy Steps)
=============================

1. INSTALL NODE.JS
   - Download from: https://nodejs.org/
   - Choose the LTS (Long Term Support) version
   - Restart your computer after installation

2. START THE TRACKER
   - Double-click: start-both.bat
   - Wait for first-time setup (5-10 minutes)
   - Don't close the command windows that open

3. OPEN YOUR TRACKER
   - Double-click: shortcuts/Main Tracker.url
   - Or go to: http://localhost:5173

🎥 STREAMING SETUP
==================

For OBS Studio:
1. Make sure both servers are running (start-both.bat)
2. In OBS: Add → Sources → Browser Source
3. URL: http://localhost:5174/examples/obs-overlay.html
4. Width: 1920, Height: 1080
5. Check "Refresh browser when scene becomes active"

For Customization:
- Use: shortcuts/Config Tool.url
- Or go to: http://localhost:5174/examples/obs-config.html

📱 AVAILABLE SERVICES
====================

| Service         | URL                                          | Shortcut File        |
|-----------------|----------------------------------------------|----------------------|
| Main Tracker    | http://localhost:5173                        | Main Tracker.url     |
| API Server      | http://localhost:5174                        | API Server.url       |
| OBS Overlay     | http://localhost:5174/examples/obs-overlay.html | OBS Overlay.url   |
| Config Tool     | http://localhost:5174/examples/obs-config.html  | Config Tool.url   |
| API Status      | http://localhost:5174/api/external?endpoint=status | API Status.url |

🔧 TROUBLESHOOTING
==================

"Node is not recognized" Error:
→ Install Node.js from https://nodejs.org/ and restart your computer

First-time setup is slow:
→ This is normal! Dependencies are downloading (5-10 minutes)
→ Make sure you have a stable internet connection

Can't create games or import saves:
→ Make sure dependencies finished installing
→ Try running install-dependencies.bat manually
→ Restart both servers

Servers won't start:
→ Check if ports 5173 and 5174 are free
→ Close other applications that might use these ports
→ Run as administrator if needed

OBS overlay not updating:
→ Make sure both servers are running
→ Check the sync indicator in the tracker (top-right corner)
→ Refresh the browser source in OBS

💡 TIPS & FEATURES
==================

✅ Auto-sync: Data updates automatically for streaming
✅ Real-time: No manual refresh needed
✅ Customizable: Use Config Tool for appearance
✅ Death tracking: Shows who killed your Pokemon
✅ Shiny support: Golden borders for shiny Pokemon
✅ Multiple layouts: Grid, horizontal, vertical options
✅ Graveyard: Memorial display with death causes

🛠️ MANUAL INSTALLATION
=======================

If automatic setup fails:
1. Open Command Prompt as Administrator
2. Navigate to the app/ folder
3. Run: npm install --legacy-peer-deps
4. Wait for completion
5. Run start-both.bat again

📁 FILE STRUCTURE
=================

start-both.bat          → Start everything at once
start-tracker.bat       → Main tracker only (port 5173)
start-api.bat          → API server only (port 5174)  
install-dependencies.bat → Manual dependency installation
shortcuts/             → Browser shortcuts for all services
docs/                  → Technical documentation
app/                   → Complete application source code

🔥 HAPPY NUZLOCKING! ⚔️
=======================

This portable version works independently and includes everything
you need for tracking and streaming your Nuzlocke runs!

For support or updates, check the original project repository.
"@

    $ReadmeContent | Out-File -FilePath "$OutputPath\README.txt" -Encoding utf8
    Write-Progress "README.txt"
    
    # Technical documentation
    $TechContent = @"
TECHNICAL DOCUMENTATION
=======================

SYSTEM REQUIREMENTS
-------------------
- Windows 10/11 (64-bit recommended)
- Node.js 16+ (LTS version recommended)
- Modern web browser (Chrome, Firefox, Edge)
- 200MB free disk space
- Internet connection (for Pokemon sprites and first-time setup)

PORT USAGE
----------
- 5173: Main Nuzlocke tracker (SvelteKit development server)
- 5174: Standalone API server (Node.js HTTP server)

Both ports must be available for the system to work properly.

ARCHITECTURE
------------
Main Tracker (Port 5173):
- SvelteKit application running in development mode
- Handles all user interface and game logic
- Stores data in browser localStorage
- Auto-sync feature sends data to API server

API Server (Port 5174):
- Node.js HTTP server with CORS support
- Receives real-time data from main tracker
- Serves data to external applications (OBS overlay)
- Hosts static files for overlay and configuration

DATA FLOW
----------
1. User interacts with main tracker (port 5173)
2. Data stored in browser localStorage
3. Auto-sync sends data to API server (port 5174)
4. OBS overlay fetches data from API server
5. Overlay updates in real-time

API ENDPOINTS
-------------
All endpoints return JSON data with CORS headers:

GET /api/external?endpoint=full
- Complete game data including team, box, dead Pokemon

GET /api/external?endpoint=team  
- Current team Pokemon only

GET /api/external?endpoint=box
- Box Pokemon (caught but not in team)

GET /api/external?endpoint=dead
- Dead Pokemon with death information

GET /api/external?endpoint=stats
- Game statistics and counts

POST /api/update-data
- Receives real-time data from main tracker

DEVELOPMENT MODE
----------------
This portable version runs in development mode for maximum compatibility:
- No build step required
- Hot reloading enabled
- Source maps available
- All SvelteKit features work as expected

CUSTOMIZATION
-------------
Overlay Customization:
- Edit: app/static/examples/obs-overlay.html
- Use: Config Tool for easy changes
- Modify CSS for advanced styling

Application Changes:
- Source code in: app/src/
- Restart servers after changes
- Development mode enables hot reloading

DEPLOYMENT NOTES
----------------
- Deployed outside development directory to avoid conflicts
- Uses automatic dependency detection (yarn/npm)
- Includes complete source code for modifications
- Works offline after initial setup (except Pokemon sprites)

TROUBLESHOOTING
---------------
Build Errors:
- This version doesn't build, it runs in development mode
- No build artifacts to worry about

Dependency Issues:
- Delete app/node_modules/ and run install-dependencies.bat
- Use --legacy-peer-deps flag for npm compatibility

Port Conflicts:
- Change ports in app/vite.config.js (5173) and app/standalone-server.js (5174)
- Update shortcuts accordingly

Performance:
- Development mode is slightly slower than production
- Trade-off for maximum compatibility and ease of use

SECURITY
--------
- Servers only bind to localhost (127.0.0.1)
- No external network access required after setup
- CORS enabled for localhost origins only
- No sensitive data transmitted over network
"@

    $TechContent | Out-File -FilePath "$OutputPath\docs\TECHNICAL.txt" -Encoding utf8
    Write-Progress "TECHNICAL.txt"
    
    # Version information
    $VersionContent = @"
Nuzlocke Tracker Portable Edition
=================================

Version: 2.0.0
Build Date: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
Deployment Script: deploy-new.ps1
Platform: Windows PowerShell

FEATURES
--------
✅ Complete Pokemon tracking system
✅ Real-time streaming overlay support  
✅ OBS Studio integration
✅ Auto-sync functionality
✅ Customizable overlay layouts
✅ Death cause tracking and graveyard
✅ Multiple game support
✅ Shiny Pokemon highlighting
✅ Team builder and analysis tools
✅ Save import/export functionality

TECHNICAL DETAILS
-----------------
Frontend: SvelteKit + TypeScript
Backend: Node.js HTTP Server
Database: Browser localStorage
Sprites: Pokemon Showdown (animated)
Styling: Tailwind CSS + PostCSS
Build Tool: Vite
Package Manager: Yarn/npm (auto-detected)

DEPLOYMENT INFO
---------------
Created: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
Source: $(Get-Location)
Output: $OutputPath
Mode: Development (for maximum compatibility)
Dependencies: Auto-install on first run

IMPROVEMENTS IN V2.0
--------------------
✅ Completely rewritten deployment script
✅ Better error handling and validation
✅ Improved startup scripts with ASCII art
✅ Enhanced documentation and troubleshooting
✅ Cleaner directory structure
✅ More reliable dependency installation
✅ Better PowerShell compatibility

COMPATIBILITY
-------------
- Windows 10/11 (Primary)
- Windows 8.1 (Should work)
- Windows Server 2016+ (Should work)
- PowerShell 5.1+ (Required for deployment)
- Node.js 16+ (Required for runtime)

For support, updates, or source code, visit the original project repository.
"@

    $VersionContent | Out-File -FilePath "$OutputPath\VERSION.txt" -Encoding utf8
    Write-Progress "VERSION.txt"
}

# Execute deployment
try {
    Deploy-NuzlockeTracker
    exit 0
}
catch {
    Write-Error "Deployment failed: $($_.Exception.Message)"
    Write-Info ""
    Write-Info "Please report this error with the following information:"
    Write-Info "- PowerShell version: $($PSVersionTable.PSVersion)"
    Write-Info "- Working directory: $(Get-Location)"
    Write-Info "- Error: $($_.Exception.Message)"
    exit 1
}