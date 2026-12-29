$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$dir=Join-Path $PSScriptRoot ready
$src=[Drawing.Bitmap]::new((Join-Path $dir 'bun-neutral.png'))
$parts=@('hair-back','body','outfit','hair-front')
function New-MaskPath($line){
 $p=[Drawing.Drawing2D.GraphicsPath]::new()
 $v=[int[]]($line -split ' ')
 for($i=2;$i -lt $v.Count;$i+=2){$p.AddLine($v[$i-2],$v[$i-1],$v[$i],$v[$i+1])}
 $p.CloseFigure()
 return $p
}
$hair=New-MaskPath '150 0 852 0 852 390 764 440 690 409 683 430 676 441 670 485 653 512 625 532 602 536 624 517 638 496 647 461 627 462 642 454 651 438 657 410 650 401 650 376 630 370 591 344 615 368 579 353 551 324 526 263 529 318 539 351 558 374 529 376 508 368 493 354 481 315 485 353 500 379 481 373 466 355 455 325 453 267 441 313 427 352 404 370 416 342 392 368 366 383 360 404 370 435 381 454 395 464 372 464 357 455 354 486 343 505 320 497 319 443 331 430 280 391 151 390'
$head=New-MaskPath '330 429 358 393 364 337 458 235 526 223 655 335 666 400 692 409 705 416 713 433 712 450 703 467 685 481 669 486 646 474 640 489 625 503 599 515 565 524 544 529 544 544 515 550 489 544 489 534 450 528 421 521 400 512 386 501 378 487 374 470 352 488 333 481 321 469 318 452 321 439'
$sweater=New-MaskPath '438 544 441 533 448 526 468 528 492 541 515 547 537 545 563 530 584 522 592 530 597 545 613 549 629 562 641 586 647 612 650 644 664 663 670 684 669 704 686 722 696 744 698 759 694 776 699 798 696 814 690 826 689 858 681 874 661 886 652 885 669 864 669 837 662 805 647 769 626 740 608 727 584 722 571 723 564 707 547 694 530 690 518 695 510 705 498 692 484 688 463 693 447 707 440 723 415 725 393 736 372 761 353 802 345 846 347 867 360 885 346 881 332 872 326 855 326 825 318 808 318 787 324 772 318 756 320 737 332 715 347 700 348 681 353 667 372 641 377 600 387 575 400 558 417 548'
$gap=New-MaskPath '488 749 498 747 504 741 514 746 526 750 516 771 507 830 498 835 499 785'
$legs=New-MaskPath '338 849 346 817 361 778 380 745 396 731 417 720 437 718 450 701 472 687 493 685 507 696 519 688 540 686 562 700 572 718 600 719 622 730 643 753 667 804 675 848 664 879 640 895 634 1000 363 1000 366 890 343 875'
$res=@{}
foreach($part in $parts){$res[$part]=[Drawing.Bitmap]::new(1024,1024)}
$g=[Drawing.Graphics]::FromImage($res.body)
$g.SmoothingMode='AntiAlias'
$g.FillEllipse([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(255,192,177)),320,431,57,52)
$g.FillEllipse([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(255,192,177)),652,415,56,65)
$g.FillEllipse([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(255,201,187)),350,290,325,218)
$g.FillEllipse([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(255,201,187)),342,144,341,372)
$g.Dispose()
$raw=[byte[]]::new(4194304)
$rect=[Drawing.Rectangle]::new(0,0,1024,1024)
function Read-Bytes($b){
 $data=$b.LockBits($rect,'ReadOnly','Format32bppArgb')
 [Runtime.InteropServices.Marshal]::Copy($data.Scan0,$raw,0,$raw.Length)
 $b.UnlockBits($data)
}
Read-Bytes $src
$origin=[int[]]::new(1048576)
[Buffer]::BlockCopy($raw,0,$origin,0,$raw.Length)
$arrays=@{}
foreach($part in $parts){$arrays[$part]=[int[]]::new(1048576)}
Read-Bytes $res.body
[Buffer]::BlockCopy($raw,0,$arrays.body,0,$raw.Length)
function Get-PathMask($p){
 $b=[Drawing.Bitmap]::new(1024,1024)
 $g=[Drawing.Graphics]::FromImage($b)
 $g.FillPath([Drawing.Brushes]::White,$p)
 $g.Dispose()
 Read-Bytes $b
 $b.Dispose()
 return ,$raw.Clone()
}
$h=Get-PathMask $hair
$f=Get-PathMask $head
$s=Get-PathMask $sweater
$m=Get-PathMask $gap
$l=Get-PathMask $legs
for($i=0;$i -lt $origin.Length;$i++){
 if(($origin[$i] -band 0xff000000) -eq 0){continue}
 $a=4*$i
 $x=$i%1024;$y=$i -shr 10
 $red=($origin[$i] -shr 16) -band 255
 $green=($origin[$i] -shr 8) -band 255
 $key='hair-back'
 if($h[$a]){$key='hair-front'}
 elseif($f[$a] -or $l[$a]){$key='body'}
 if($s[$a] -or $m[$a]){$key='outfit'}
 if($y -lt 540){
  if($y -ge 405 -and $y -lt 489 -and ($x -lt 356 -or $x -gt 669) -and $red -gt 159 -and $green -gt 82){$key='body'}
  if($y -lt 367 -and $x -gt 360 -and $x -lt 658 -and $red -lt 185){$key='hair-front'}
  if($y -lt 365 -and $y -gt 248 -and $x -gt 386 -and $x -lt 612 -and $red -ge 192){$key='body'}
  if($y -gt 380 -and $x -lt 338 -and $red -lt 150){$key='hair-back'}
  if($y -gt 460 -and $x -lt 370 -and $red -lt 145){$key='hair-back'}
  if($y -gt 472 -and $y -lt 508 -and $x -lt 379 -and $red -lt 150){$key='hair-back'}
  if($y -gt 390 -and $x -gt 693 -and $red -lt 144){$key='hair-back'}
  if($key -eq 'hair-back' -and $arrays.body[$i]){$key='hair-front'}
  if($key -eq 'hair-front' -and $arrays.body[$i] -and $red -gt 185 -and $green -gt 109 -and $y -gt 395){$key='body'}
  if($y -gt 402 -and $y -lt 488 -and ($x -lt 357 -or $x -gt 666) -and $red -gt 151 -and $green -gt 80){$key='body'}
  if($y -gt 369 -and $y -lt 451 -and ($x -lt 350 -or $x -gt 686) -and $key -eq 'hair-front'){$key='hair-back'}
  if($key -eq 'hair-front' -and $y -gt 255 -and $y -lt 363 -and $x -gt 400 -and $x -lt 584 -and $red -gt 182){$key='body'}
  if($key -eq 'body' -and ($x -lt 318 -or $x -gt 714) -and $y -lt 515){$key='hair-back'}
  if($y -gt 245 -and $y -lt 363 -and $x -gt 380 -and $x -lt 630 -and $green -lt 172){$key='hair-front'}
  if($key -eq 'hair-back' -and $arrays.body[$i]){$key='hair-front'}
 }
 if($key -eq 'hair-front' -and $arrays.body[$i]){$origin[$i]=$origin[$i] -bor [int]-16777216}
 $arrays[$key][$i]=$origin[$i]
}
$src.Dispose()
$src=[Drawing.Bitmap]::new(1024,1024)
$ptr=$src.LockBits($rect,'WriteOnly','Format32bppArgb')
[Runtime.InteropServices.Marshal]::Copy($origin,0,$ptr.Scan0,1048576)
$src.UnlockBits($ptr)
$src.Save((Join-Path $dir 'bun-neutral.png'),[Drawing.Imaging.ImageFormat]::Png)
Read-Bytes $src
[Buffer]::BlockCopy($raw,0,$origin,0,$raw.Length)
foreach($part in $parts){
 $b=$res[$part]
 $data=$b.LockBits($rect,'WriteOnly','Format32bppArgb')
 [Runtime.InteropServices.Marshal]::Copy($arrays[$part],0,$data.Scan0,1048576)
 $b.UnlockBits($data)
 $b.Save((Join-Path $dir "layer-$part.png"),[Drawing.Imaging.ImageFormat]::Png)
 $b.Dispose()
}
$src.Dispose()
$decoded=foreach($part in $parts){
 $b=[Drawing.Bitmap]::new((Join-Path $dir "layer-$part.png"))
 Read-Bytes $b
 $b.Dispose()
 ,$raw.Clone()
}
$diff=0
for($i=0;$i -lt $origin.Length;$i++){
 $k=4*$i
 $top=-1
 for($j=3;$j -ge 0;$j--){
  if($decoded[$j][$k+3]){$top=$j;break}
 }
 if($top -eq -1){if($origin[$i] -band 0xff000000){$diff++};continue}
 if([BitConverter]::ToInt32($decoded[$top],$k) -ne $origin[$i]){$diff++;continue}
 if($decoded[$top][$k+3] -ne 255){
  for($j=0;$j -lt $top;$j++){if($decoded[$j][$k+3]){$diff++;break}}
 }
}
"Visible pixels differing in composite: $diff"
