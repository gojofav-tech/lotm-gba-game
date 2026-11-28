param(
    [Parameter(Mandatory=$true)][string]$SourcePath,
    [string]$SheetName = 'player_sheet',
    [string]$PreviewName = 'zhou_mingrui_design_sheet',
    [string]$IdleName = 'player_idle_down',
    [ValidateSet(1,2)][int]$PixelScale = 1
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$source = [System.Drawing.Bitmap]::new($SourcePath)
Write-Output "Source: $($source.Width)x$($source.Height); corner alpha: $($source.GetPixel(0,0).A)"
if ($source.GetPixel(0,0).A -gt 0) { throw 'Expected transparent source.' }
$frameWidth = 16 * $PixelScale
$frameHeight = 24 * $PixelScale
$sheet = [System.Drawing.Bitmap]::new(3*$frameWidth,4*$frameHeight)
for ($row=0; $row -lt 4; $row++) {
    for ($col=0; $col -lt 3; $col++) {
        $x0=[int][Math]::Floor($col*$source.Width/3)
        $x1=[int][Math]::Floor(($col+1)*$source.Width/3)
        $y0=[int][Math]::Floor($row*$source.Height/4)
        $y1=[int][Math]::Floor(($row+1)*$source.Height/4)
        $left=$x1; $top=$y1; $right=$x0; $bottom=$y0
        for ($y=$y0; $y -lt $y1; $y++) {
            for ($x=$x0; $x -lt $x1; $x++) {
                if ($source.GetPixel($x,$y).A -ge 200) {
                    $left=[Math]::Min($left,$x); $right=[Math]::Max($right,$x)
                    $top=[Math]::Min($top,$y); $bottom=[Math]::Max($bottom,$y)
                }
            }
        }
        $height=22*$PixelScale
        $width=[Math]::Min($frameWidth,[int][Math]::Round(($right-$left+1)*$height/($bottom-$top+1)))
        $offset=[int][Math]::Floor(($frameWidth-$width)/2)
        for ($dy=0; $dy -lt $height; $dy++) {
            for ($dx=0; $dx -lt $width; $dx++) {
                $sx=$left+[int][Math]::Floor(($dx+0.5)*($right-$left+1)/$width)
                $sy=$top+[int][Math]::Floor(($dy+0.5)*($bottom-$top+1)/$height)
                $color=$source.GetPixel($sx,$sy)
                if ($color.A -ge 200) {
                    $sheet.SetPixel($col*$frameWidth+$offset+$dx,$row*$frameHeight+$PixelScale+$dy,[System.Drawing.Color]::FromArgb(255,$color.R,$color.G,$color.B))
                }
            }
        }
        Write-Output "Frame $row,$col -> ${width}x${height}"
    }
}
# Swap feet for the opposite vertical step.
foreach ($row in @(0,3)) {
    for ($y=0; $y -lt $frameHeight; $y++) {
        for ($x=0; $x -lt $frameWidth; $x++) {
            $sheet.SetPixel(2*$frameWidth+$x,$row*$frameHeight+$y,$sheet.GetPixel(2*$frameWidth-1-$x,$row*$frameHeight+$y))
        }
    }
}
$sheet.Save((Join-Path $PWD "assets/sprites/$SheetName.png"),[System.Drawing.Imaging.ImageFormat]::Png)
$idle=$sheet.Clone([System.Drawing.Rectangle]::new(0,0,$frameWidth,$frameHeight),$sheet.PixelFormat)
$idle.Save((Join-Path $PWD "docs/$IdleName.png"),[System.Drawing.Imaging.ImageFormat]::Png)
$preview=[System.Drawing.Bitmap]::new(384,768)
for ($y=0; $y -lt 768; $y++) {
    for ($x=0; $x -lt 384; $x++) {
        $preview.SetPixel($x,$y,$sheet.GetPixel([int][Math]::Floor($x*$PixelScale/8),[int][Math]::Floor($y*$PixelScale/8)))
    }
}
$preview.Save((Join-Path $PWD "docs/$PreviewName.png"),[System.Drawing.Imaging.ImageFormat]::Png)
$preview.Dispose(); $idle.Dispose(); $sheet.Dispose(); $source.Dispose()
