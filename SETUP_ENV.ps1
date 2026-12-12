# Environment Setup Script for Windows
# Run as Administrator

Write-Host "Setting up Flyway Migration Environment..."
Write-Host ""

# Detect Java 25
Write-Host "Checking for Java 25..."
$java25Paths = @(
    "C:\Program Files\Eclipse Adoptium\jdk-25.0.5.10002-hotspot",
    "C:\Program Files\Java\jdk-25",
    "C:\Program Files (x86)\Java\jdk-25"
)

$javaHome = $null
foreach ($path in $java25Paths) {
    if (Test-Path "$path\bin\java.exe") {
        $javaHome = $path
        Write-Host "Found Java 25 at: $javaHome"
        break
    }
}

if (-not $javaHome) {
    Write-Host "ERROR: Java 25 not found!"
    Write-Host "Please install Java 25 first:"
    Write-Host "  winget install EclipseAdoptium.Temurin.25.JDK"
    exit 1
}

# Set JAVA_HOME
Write-Host "Setting JAVA_HOME=$javaHome"
[Environment]::SetEnvironmentVariable("JAVA_HOME", $javaHome, "User")

# Verify
$env:JAVA_HOME = $javaHome
$env:PATH = "$javaHome\bin;$env:PATH"

Write-Host ""
Write-Host "Verifying Java installation..."
java -version

Write-Host ""
Write-Host "Checking for Docker..."
if (Get-Command docker -ErrorAction SilentlyContinue) {
    Write-Host "Docker found:"
    docker version --format '{{.Server.Version}}'
} else {
    Write-Host "WARNING: Docker not found. Install Docker Desktop from https://www.docker.com/products/docker-desktop"
}

Write-Host ""
Write-Host "Setup complete! Please restart your terminal/IDE for changes to take effect."
