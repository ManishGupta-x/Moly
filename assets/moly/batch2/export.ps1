$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
Set-Location $PSScriptRoot
function Save-Sprite($source,$name,$size){
 $left=$source.Width;$top=$source.Height;$bottom=0;$right=0
 $step=if($size -eq 256){2}else{3}
 for($y=0;$y -lt $source.Height;$y+=$step){
  for($x=0;$x -lt $source.Width;$x+=$step){
   if($source.GetPixel($x,$y).A -lt 110){continue}
   if($x -lt $left){$left=$x};if($x -gt $right){$right=$x}
   if($y -lt $top){$top=$y};if($y -gt $bottom){$bottom=$y}
  }
 }
 $cx=($left+$right)/2;$cy=($top+$bottom)/2
 $scale=208.0/[Math]::Max(($right-$left+1),($bottom-$top+1))
 if($size -eq 1024){$cx=$source.Width/2;$scale=896.0/($bottom-$top+1)}
 $b=[Drawing.Bitmap]::new($size,$size)
 $g=[Drawing.Graphics]::FromImage($b)
 $g.InterpolationMode='HighQualityBicubic';$g.PixelOffsetMode='HighQuality'
 $g.DrawImage($source,[Drawing.Rectangle]::new([int]($size/2-$cx*$scale),[int]($size/2-$cy*$scale),[int]($source.Width*$scale),[int]($source.Height*$scale)))
 if($size -eq 1024){$g.CompositingMode='SourceCopy';$g.FillRectangle([Drawing.Brushes]::Transparent,0,961,1024,63)}
 $g.Dispose()
 $b.Save("$PWD/ready/$name.png",[Drawing.Imaging.ImageFormat]::Png)
 $b.Dispose();$source.Dispose()
}
foreach($n in 'kit-call','bun-call','bun-busy','kit-busy'){
 $src=if($n -eq 'kit-busy'){'kit-busy-fixed'}else{$n}
 Save-Sprite ([Drawing.Bitmap]::new("$PWD/$src.png")) $n 1024
}
$app=[Drawing.Bitmap]::new("$PWD/app-icon.png")
$b=[Drawing.Bitmap]::new(1024,1024,[Drawing.Imaging.PixelFormat]::Format24bppRgb)
$g=[Drawing.Graphics]::FromImage($b)
$g.Clear([Drawing.Color]::FromArgb(255,241,241))
$g.InterpolationMode='HighQualityBicubic'
$g.DrawImage($app,51,42,930,930)
$g.Dispose();$app.Dispose()
for($y=42;$y -lt 972;$y++){
 for($x=51;$x -lt 981;$x++){
  $c=$b.GetPixel($x,$y)
  if($c.G -gt 230 -and $c.R -gt 244 -and $c.B -gt 230){$b.SetPixel($x,$y,[Drawing.Color]::FromArgb(255,241,241))}
 }
}
$b.Save("$PWD/ready/app-icon.png",[Drawing.Imaging.ImageFormat]::Png);$b.Dispose()
$sheet=[Drawing.Bitmap]::new("$PWD/sheet.png")
$names='awake','sleeping','missing','call','busy','hug','kiss','misstoo'
for($i=0;$i -lt 8;$i++){
 $w=[int][Math]::Floor($sheet.Width/4);$h=[int][Math]::Floor($sheet.Height/2)
 $r=[Drawing.Rectangle]::new(($i%4)*$w,[int][Math]::Floor($i/4)*$h,$w,$h)
 Save-Sprite ($sheet.Clone($r,$sheet.PixelFormat)) "icon-$($names[$i])" 256
}
$sheet.Dispose()
$b=[Drawing.Bitmap]::new(800,216)
$g=[Drawing.Graphics]::FromImage($b);$g.Clear([Drawing.Color]::FloralWhite)
$i=0;$k=0
Get-ChildItem ready/*.png | ForEach-Object {
 $s=[Drawing.Bitmap]::new($_.FullName)
 if($_.Name.StartsWith('icon-')){$g.DrawImage($s,(32+96*$k),174,28,28);$k++}
 else{$g.DrawImage($s,(160*$i),0,160,160);$i++}
 "$($_.Name) $($s.Size) $($s.PixelFormat) corner alpha $($s.GetPixel(0,0).A)"
 $s.Dispose()
}
$g.Dispose();$b.Save("$PWD/check.png",[Drawing.Imaging.ImageFormat]::Png);$b.Dispose()
