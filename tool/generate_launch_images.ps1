Add-Type -AssemblyName System.Drawing
$srcPath = "assets\images\gameplanet_logo.jpg"
$src = [System.Drawing.Image]::FromFile($srcPath)

$densities = @(
    @{ folder = "mipmap-mdpi"; size = 160 },
    @{ folder = "mipmap-hdpi"; size = 240 },
    @{ folder = "mipmap-xhdpi"; size = 320 },
    @{ folder = "mipmap-xxhdpi"; size = 480 },
    @{ folder = "mipmap-xxxhdpi"; size = 640 },
    @{ folder = "drawable"; size = 480 }
)

foreach ($d in $densities) {
    $destDir = Join-Path "android\app\src\main\res" $d.folder
    if (-not (Test-Path $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }
    $destFile = Join-Path $destDir "launch_image.png"
    
    $s = $d.size
    $bmp = New-Object System.Drawing.Bitmap($s, $s, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    
    $g.DrawImage($src, 0, 0, $s, $s)
    $g.Dispose()
    
    $bmp.Save($destFile, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Output "Generated $destFile ($s x $s)"
}
$src.Dispose()
