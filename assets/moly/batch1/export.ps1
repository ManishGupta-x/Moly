$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$out=Join-Path $PSScriptRoot ready
New-Item -ItemType Directory -Path $out -Force | Out-Null
Get-ChildItem $PSScriptRoot -Filter *.png | ForEach-Object {
 $dest=Join-Path $out $_.Name
 if(Test-Path $dest){return}
 $src=[Drawing.Bitmap]::new($_.FullName)
 $scene=$_.BaseName -in 'room','welcome'
 if($scene){
  $b=[Drawing.Bitmap]::new(1290,1500,[Drawing.Imaging.PixelFormat]::Format24bppRgb)
  $r=[Drawing.Rectangle]::new(0,0,1290,1500)
 }else{
  $b=[Drawing.Bitmap]::new(1024,1024)
  $top=0;$bottom=$src.Height-1
  foreach($dir in 1,-1){
   $found=$false
   for($y=$(if($dir -eq 1){0}else{$src.Height-1});$y -ge 0 -and $y -lt $src.Height;$y+=$dir){
    for($x=0;$x -lt $src.Width;$x+=3){if($src.GetPixel($x,$y).A -gt 128){$found=$true;break}}
    if($found){if($dir -eq 1){$top=$y}else{$bottom=$y};break}
   }
  }
  $scale=896.0/($bottom-$top+1)
  $cx=$src.Width/2
  if($_.BaseName -eq 'bun-neutral'){$cx=629}
  if($_.BaseName -eq 'bun-missing'){$cx=605}
  $r=[Drawing.Rectangle]::new([int](512-$cx*$scale),[int](64-$top*$scale),[int]($src.Width*$scale),[int]($src.Height*$scale))
 }
 $g=[Drawing.Graphics]::FromImage($b)
 $g.InterpolationMode='HighQualityBicubic'
 $g.PixelOffsetMode='HighQuality'
 $g.DrawImage($src,$r)
 if($_.BaseName -eq 'welcome'){
  $pink=[Drawing.Color]::FromArgb(255,241,241)
  $fade=[Drawing.Drawing2D.LinearGradientBrush]::new([Drawing.Point]::new(0,1252),[Drawing.Point]::new(0,1275),[Drawing.Color]::FromArgb(0,$pink),$pink)
  $g.FillRectangle($fade,0,1252,1290,23)
  $g.FillRectangle([Drawing.SolidBrush]::new($pink),0,1275,1290,225)
 }
 $g.Dispose();$src.Dispose()
 if(!$scene){
  for($y=961;$y -lt 1024;$y++){for($x=0;$x -lt 1024;$x++){$b.SetPixel($x,$y,[Drawing.Color]::Transparent)}}
 }
 $b.Save($dest,[Drawing.Imaging.ImageFormat]::Png)
 "$($_.Name) $($b.Size) $r"
 $b.Dispose()
}
