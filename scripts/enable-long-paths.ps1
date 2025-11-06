# Enable Windows Long Path Support
# This script must be run as Administrator

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Enable Windows Long Path Support" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "ERROR: This script must be run as Administrator" -ForegroundColor Red
    Write-Host "Right-click PowerShell and select 'Run as Administrator'" -ForegroundColor Yellow
    exit 1
}

# Set registry key
$registryPath = "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem"
$propertyName = "LongPathsEnabled"
$value = 1

try {
    $currentValue = Get-ItemProperty -Path $registryPath -Name $propertyName -ErrorAction SilentlyContinue
    
    if ($currentValue.LongPathsEnabled -eq 1) {
        Write-Host "Long path support is already enabled" -ForegroundColor Green
    } else {
        Set-ItemProperty -Path $registryPath -Name $propertyName -Value $value -Type DWord
        Write-Host "Long path support has been enabled!" -ForegroundColor Green
        Write-Host "WARNING: You may need to restart your computer for changes to take effect" -ForegroundColor Yellow
    }
} catch {
    Write-Host "ERROR: Failed to set registry key" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Also configure Git for long paths:" -ForegroundColor Yellow
Write-Host "  git config --global core.longpaths true" -ForegroundColor Cyan
Write-Host ""
Write-Host "Done!" -ForegroundColor Green

