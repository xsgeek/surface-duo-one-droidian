# frame.ps1 SHOTS OUT: draws a phone around the pictures of pictures.sh (PowerShell on Windows). The strip of the picture that
# the hinge hides on the real phone is covered by the hinge here too.
param([Parameter(Mandatory)]$Shots, [Parameter(Mandatory)]$Out)
Add-Type -AssemblyName System.Drawing
function Get-Round([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = [Drawing.Drawing2D.GraphicsPath]::new(); $d = 2 * $r
    $p.AddArc($x, $y, $d, $d, 180, 90); $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90); $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90); $p.CloseFigure(); $p
}
$body = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(222, 224, 227)); $edge = [Drawing.Pen]::new([Drawing.Color]::FromArgb(150, 153, 158), 2)
$metal = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(176, 179, 184)); $m = 26; $t = 60
foreach ($n in 'launcher', 'app-and-launcher', 'two-apps', 'open-apps', 'portrait-typing', 'one-launcher', 'one-open-apps', 'one-app') {
    $s = [Drawing.Image]::FromFile((Join-Path (Resolve-Path $Shots) "$n.png")); $w = $s.Width; $h = $s.Height
    $b = [Drawing.Bitmap]::new($w + 2 * $m, $h + 2 * $t); $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'
    if ($w -lt 700) { $halves = , @(0, 0, $w, $h) }
    elseif ($w -gt $h) { $halves = @(0, 0, 675, $h), @(717, 0, 675, $h) } else { $halves = @(0, 0, $w, 675), @(0, 717, $w, 675) }
    if ($halves.Count -eq 2) {   # the hinge, behind both halves
        if ($w -gt $h) { $g.FillRectangle($metal, $m + 670, 90, 52, 90); $g.FillRectangle($metal, $m + 670, $h + 2 * $t - 180, 52, 90) }
        else { $g.FillRectangle($metal, 90, $t + 670, 90, 52); $g.FillRectangle($metal, $w + 2 * $m - 180, $t + 670, 90, 52) }
    }
    foreach ($q in $halves) {
        # the bezel is narrow along the hinge
        $l = $m; $r = $m; $u = $t - 2; $d = $t - 2
        if ($halves.Count -eq 2) { if ($w -gt $h) { if ($q[0]) { $l = 18 } else { $r = 18 } } else { if ($q[1]) { $u = 18 } else { $d = 18 } } }
        $p = Get-Round ($m + $q[0] - $l + 1) ($t + $q[1] - $u) ($q[2] + $l + $r - 2) ($q[3] + $u + $d) 22; $g.FillPath($body, $p); $g.DrawPath($edge, $p)
        $g.SetClip((Get-Round ($m + $q[0]) ($t + $q[1]) $q[2] $q[3] 6))
        $g.DrawImage($s, [Drawing.Rectangle]::new($m + $q[0], $t + $q[1], $q[2], $q[3]), $q[0], $q[1], $q[2], $q[3], [Drawing.GraphicsUnit]::Pixel); $g.ResetClip()
    }
    $b.Save((Join-Path (Resolve-Path $Out) "$n.png")); $g.Dispose(); $b.Dispose(); $s.Dispose()
}
# folding.png: the launcher on two screens, and on one after folding back
$a = [Drawing.Image]::FromFile((Join-Path (Resolve-Path $Out) 'launcher.png')); $c = [Drawing.Image]::FromFile((Join-Path (Resolve-Path $Out) 'one-launcher.png'))
$gap = 220; $b = [Drawing.Bitmap]::new($a.Width + $gap + $c.Width, $a.Height); $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'
$g.DrawImage($a, 0, 0, $a.Width, $a.Height); $g.DrawImage($c, $a.Width + $gap, 0, $c.Width, $c.Height)
$pen = [Drawing.Pen]::new([Drawing.Color]::FromArgb(140, 145, 152), 16); $pen.StartCap = 'Round'; $pen.EndCap = 'Round'; $pen.LineJoin = 'Round'
$x = $a.Width + 50; $y = $a.Height / 2; $g.DrawLine($pen, $x, $y, $x + 120, $y)
$g.DrawLines($pen, [Drawing.PointF[]]@([Drawing.PointF]::new($x + 78, $y - 42), [Drawing.PointF]::new($x + 120, $y), [Drawing.PointF]::new($x + 78, $y + 42)))
$b.Save((Join-Path (Resolve-Path $Out) 'folding.png')); $g.Dispose(); $b.Dispose(); $a.Dispose(); $c.Dispose()
