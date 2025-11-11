<powershell>
# Windows VM Setup Script with VS Code Installation
# This script runs on first boot of the Windows EC2 instance

# Set execution policy
Set-ExecutionPolicy Bypass -Scope Process -Force

# Create log file
$logFile = "C:\provision-log.txt"
function Write-Log {
    param($Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$timestamp - $Message" | Out-File -FilePath $logFile -Append
    Write-Host $Message
}

Write-Log "Starting Windows VM provisioning..."

# Install Chocolatey package manager
Write-Log "Installing Chocolatey..."
try {
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
    Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
    Write-Log "Chocolatey installed successfully"
} catch {
    Write-Log "Error installing Chocolatey: $_"
}

# Refresh environment variables
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# Install VS Code
Write-Log "Installing Visual Studio Code..."
try {
    choco install vscode -y
    Write-Log "VS Code installed successfully"
} catch {
    Write-Log "Error installing VS Code: $_"
}

# Install Git
Write-Log "Installing Git..."
try {
    choco install git -y
    Write-Log "Git installed successfully"
} catch {
    Write-Log "Error installing Git: $_"
}

# Install common development tools
Write-Log "Installing additional development tools..."
try {
    # Install .NET SDK
    choco install dotnet-sdk -y
    Write-Log ".NET SDK installed"

    # Install Node.js and npm
    choco install nodejs -y
    Write-Log "Node.js installed"

    # Install Python
    choco install python -y
    Write-Log "Python installed"

    # Install 7zip
    choco install 7zip -y
    Write-Log "7zip installed"

    # Install Chrome browser
    choco install googlechrome -y
    Write-Log "Chrome installed"
} catch {
    Write-Log "Error installing additional tools: $_"
}

# Install common VS Code extensions
Write-Log "Installing VS Code extensions..."
try {
    # Wait for VS Code to be fully installed
    Start-Sleep -Seconds 30

    $extensions = @(
        "ms-vscode.powershell",
        "ms-python.python",
        "ms-dotnettools.csharp",
        "ms-vscode.vscode-node-azure-pack",
        "eamodio.gitlens",
        "esbenp.prettier-vscode",
        "dbaeumer.vscode-eslint"
    )

    foreach ($ext in $extensions) {
        code --install-extension $ext --force
        Write-Log "Installed extension: $ext"
    }
} catch {
    Write-Log "Error installing VS Code extensions: $_"
}

# Configure Windows Updates to manual
Write-Log "Configuring Windows Updates..."
try {
    Stop-Service wuauserv -Force
    Set-Service wuauserv -StartupType Manual
    Write-Log "Windows Updates configured to manual"
} catch {
    Write-Log "Error configuring Windows Updates: $_"
}

# Disable IE Enhanced Security Configuration
Write-Log "Disabling IE Enhanced Security Configuration..."
try {
    $AdminKey = "HKLM:\SOFTWARE\Microsoft\Active Setup\Installed Components\{A509B1A7-37EF-4b3f-8CFC-4F3A74704073}"
    $UserKey = "HKLM:\SOFTWARE\Microsoft\Active Setup\Installed Components\{A509B1A8-37EF-4b3f-8CFC-4F3A74704073}"
    Set-ItemProperty -Path $AdminKey -Name "IsInstalled" -Value 0
    Set-ItemProperty -Path $UserKey -Name "IsInstalled" -Value 0
    Write-Log "IE Enhanced Security Configuration disabled"
} catch {
    Write-Log "Error disabling IE ESC: $_"
}

# Create desktop shortcuts
Write-Log "Creating desktop shortcuts..."
try {
    $WshShell = New-Object -comObject WScript.Shell

    # VS Code shortcut
    $Shortcut = $WshShell.CreateShortcut("C:\Users\Public\Desktop\VS Code.lnk")
    $Shortcut.TargetPath = "C:\Program Files\Microsoft VS Code\Code.exe"
    $Shortcut.Save()
    Write-Log "VS Code desktop shortcut created"
} catch {
    Write-Log "Error creating shortcuts: $_"
}

# Final message
Write-Log "Provisioning completed successfully!"
Write-Log "Instance Name: ${instance_name}"

# Display completion message
$message = @"
Windows Development VM Setup Complete!

Installed Software:
- Visual Studio Code
- Git
- .NET SDK
- Node.js
- Python
- Chrome Browser
- 7zip

Next Steps:
1. Connect via RDP
2. Set a strong Administrator password
3. Configure VS Code settings
4. Start developing!

Log file: C:\provision-log.txt
"@

Write-Log $message

# Create a readme file on desktop
$message | Out-File -FilePath "C:\Users\Public\Desktop\README.txt"

</powershell>
