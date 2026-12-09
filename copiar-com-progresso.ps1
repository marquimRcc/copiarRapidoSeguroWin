Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$script:state='Ready'; $script:paused=$false; $script:cancel=$false; $script:source=$null; $script:isFolder=$false
$bg=[Drawing.Color]::FromArgb(25,27,31); $card=[Drawing.Color]::FromArgb(38,41,47); $fg=[Drawing.Color]::WhiteSmoke; $muted=[Drawing.Color]::FromArgb(170,175,185); $blue=[Drawing.Color]::FromArgb(45,135,235); $red=[Drawing.Color]::FromArgb(150,55,60)

$form=New-Object Windows.Forms.Form; $form.Text='FileFlow - Copia de arquivos'; $form.Size=New-Object Drawing.Size(760,470); $form.StartPosition='CenterScreen'; $form.BackColor=$bg; $form.ForeColor=$fg; $form.Font=New-Object Drawing.Font('Segoe UI',10); $form.FormBorderStyle='FixedSingle'; $form.MaximizeBox=$false
$title=New-Object Windows.Forms.Label; $title.Text='FileFlow'; $title.Font=New-Object Drawing.Font('Segoe UI Semibold',20); $title.Location=New-Object Drawing.Point(24,18); $title.AutoSize=$true
$sub=New-Object Windows.Forms.Label; $sub.Text='Copie arquivos e pastas com acompanhamento em tempo real'; $sub.ForeColor=$muted; $sub.Location=New-Object Drawing.Point(27,55); $sub.AutoSize=$true
$srcHead=New-Object Windows.Forms.Label; $srcHead.Text='ORIGEM'; $srcHead.ForeColor=$muted; $srcHead.Location=New-Object Drawing.Point(28,92); $srcHead.AutoSize=$true
$sourceLabel=New-Object Windows.Forms.Label; $sourceLabel.Text='Nenhuma origem selecionada'; $sourceLabel.Location=New-Object Drawing.Point(28,116); $sourceLabel.Size=New-Object Drawing.Size(690,25)
$browseBtn=New-Object Windows.Forms.Button; $browseBtn.Text='Procurar'; $browseBtn.Location=New-Object Drawing.Point(28,145); $browseBtn.Size=New-Object Drawing.Size(110,32)
$dstHead=New-Object Windows.Forms.Label; $dstHead.Text='DESTINO'; $dstHead.ForeColor=$muted; $dstHead.Location=New-Object Drawing.Point(28,190); $dstHead.AutoSize=$true
$dest=New-Object Windows.Forms.Label; $dest.Text='Nenhum destino selecionado'; $dest.Location=New-Object Drawing.Point(28,214); $dest.Size=New-Object Drawing.Size(690,25)
$destBtn=New-Object Windows.Forms.Button; $destBtn.Text='Selecionar destino'; $destBtn.Location=New-Object Drawing.Point(28,243); $destBtn.Size=New-Object Drawing.Size(140,32)
$playButton=New-Object Windows.Forms.Button; $playButton.Text='Iniciar'; $playButton.Location=New-Object Drawing.Point(470,243); $playButton.Size=New-Object Drawing.Size(110,32); $playButton.BackColor=$blue; $playButton.ForeColor=[Drawing.Color]::White; $playButton.FlatStyle='Flat'
$cancelButton=New-Object Windows.Forms.Button; $cancelButton.Text='Cancelar'; $cancelButton.Location=New-Object Drawing.Point(590,243); $cancelButton.Size=New-Object Drawing.Size(110,32); $cancelButton.BackColor=$red; $cancelButton.ForeColor=[Drawing.Color]::White; $cancelButton.FlatStyle='Flat'; $cancelButton.Enabled=$false
$current=New-Object Windows.Forms.Label; $current.Text='Pronto para iniciar'; $current.Location=New-Object Drawing.Point(28,300); $current.Size=New-Object Drawing.Size(690,25); $current.ForeColor=$muted
$bar=New-Object Windows.Forms.ProgressBar; $bar.Location=New-Object Drawing.Point(28,330); $bar.Size=New-Object Drawing.Size(672,24); $bar.Style='Continuous'
$status=New-Object Windows.Forms.Label; $status.Location=New-Object Drawing.Point(28,365); $status.Size=New-Object Drawing.Size(690,65); $status.ForeColor=$muted
$form.Controls.AddRange(@($title,$sub,$srcHead,$sourceLabel,$browseBtn,$dstHead,$dest,$destBtn,$playButton,$cancelButton,$current,$bar,$status))
foreach($b in @($browseBtn,$destBtn)){ $b.FlatStyle='Flat'; $b.BackColor=$card; $b.ForeColor=$fg; $b.FlatAppearance.BorderColor=[Drawing.Color]::FromArgb(75,80,90) }

function Set-State([string]$s){ $script:state=$s; switch($s){ 'Ready'{$playButton.Text='Iniciar';$playButton.Enabled=$true;$cancelButton.Enabled=$false;$status.Text='Pronto para iniciar.'} 'Copying'{$playButton.Text='Pausar';$playButton.Enabled=$true;$cancelButton.Enabled=$true} 'Paused'{$playButton.Text='Continuar';$playButton.Enabled=$true;$cancelButton.Enabled=$true;$status.Text='Copia pausada. Clique em Continuar.'} 'Completed'{$playButton.Text='Iniciar novamente';$playButton.Enabled=$true;$cancelButton.Enabled=$false} 'Cancelled'{$playButton.Text='Iniciar novamente';$playButton.Enabled=$true;$cancelButton.Enabled=$false} 'Error'{$playButton.Text='Tentar novamente';$playButton.Enabled=$true;$cancelButton.Enabled=$false} } }
function Get-PathFromDialog([bool]$origin){
    $d=New-Object Windows.Forms.Form; $d.Text=if($origin){'Escolher origem'}else{'Escolher destino'}; $d.Size=New-Object Drawing.Size(620,180); $d.StartPosition='CenterParent'; $d.BackColor=$bg; $d.ForeColor=$fg; $d.Font=New-Object Drawing.Font('Segoe UI',10); $d.FormBorderStyle='FixedDialog'; $d.MaximizeBox=$false; $d.MinimizeBox=$false
    $lab=New-Object Windows.Forms.Label; $lab.Text='Cole o caminho completo:'; $lab.Location=New-Object Drawing.Point(18,16); $lab.AutoSize=$true
    $box=New-Object Windows.Forms.TextBox; $box.Location=New-Object Drawing.Point(18,42); $box.Size=New-Object Drawing.Size(565,25)
    $use=New-Object Windows.Forms.Button; $use.Text='Usar caminho'; $use.Location=New-Object Drawing.Point(18,85); $use.Size=New-Object Drawing.Size(115,30); $use.DialogResult='OK'
    $browseFolder=New-Object Windows.Forms.Button; $browseFolder.Text='Procurar pasta'; $browseFolder.Location=New-Object Drawing.Point(143,85); $browseFolder.Size=New-Object Drawing.Size(120,30)
    $browseFile=New-Object Windows.Forms.Button; $browseFile.Text='Procurar arquivo'; $browseFile.Location=New-Object Drawing.Point(273,85); $browseFile.Size=New-Object Drawing.Size(125,30); $browseFile.Visible=$origin
    $no=New-Object Windows.Forms.Button; $no.Text='Cancelar'; $no.Location=New-Object Drawing.Point(480,85); $no.Size=New-Object Drawing.Size(103,30); $no.DialogResult='Cancel'
    $d.Controls.AddRange(@($lab,$box,$use,$browseFolder,$browseFile,$no)); $d.AcceptButton=$use; $d.CancelButton=$no
    $browseFolder.Add_Click({$x=New-Object Windows.Forms.FolderBrowserDialog;if($x.ShowDialog($d) -eq 'OK'){$box.Text=$x.SelectedPath}})
    $browseFile.Add_Click({$x=New-Object Windows.Forms.OpenFileDialog;if($x.ShowDialog($d) -eq 'OK'){$box.Text=$x.FileName}})
    if($d.ShowDialog($form) -eq 'OK' -and $box.Text.Trim()){return $box.Text.Trim()}; return $null
}
$browseBtn.Add_Click({$p=Get-PathFromDialog $true;if($p){if(Test-Path -LiteralPath $p -PathType Container){$script:source=$p;$script:isFolder=$true}elseif(Test-Path -LiteralPath $p -PathType Leaf){$script:source=$p;$script:isFolder=$false}else{[Windows.Forms.MessageBox]::Show('O caminho nao existe.','Aviso','OK','Warning');return};$sourceLabel.Text='Origem: '+$script:source}})
$destBtn.Add_Click({$p=Get-PathFromDialog $false;if($p){if(-not(Test-Path -LiteralPath $p)){New-Item -ItemType Directory -Path $p -Force|Out-Null};if(Test-Path -LiteralPath $p -PathType Container){$dest.Text=$p;$dest.Tag=$p}else{[Windows.Forms.MessageBox]::Show('O destino precisa ser uma pasta.','Aviso','OK','Warning')}}})
$cancelButton.Add_Click({if([Windows.Forms.MessageBox]::Show('Deseja realmente cancelar a copia?','Confirmar cancelamento','YesNo','Question') -eq 'Yes'){$script:cancel=$true}})

$playButton.Add_Click({
    if($script:state -eq 'Copying'){$script:paused=$true;Set-State 'Paused';return}
    if($script:state -eq 'Paused'){$script:paused=$false;Set-State 'Copying';return}
    if(-not $script:source -or -not $dest.Tag){[Windows.Forms.MessageBox]::Show('Selecione a origem e o destino primeiro.','Aviso');return}
    $browseBtn.Enabled=$false;$destBtn.Enabled=$false;$script:cancel=$false;$script:paused=$false;Set-State 'Copying'
    if($script:isFolder){$final=Join-Path $dest.Tag (Split-Path $script:source -Leaf);$files=@(Get-ChildItem -LiteralPath $script:source -File -Recurse)}else{$final=$dest.Tag;$files=@(Get-Item -LiteralPath $script:source)}
    $total=($files|Measure-Object Length -Sum).Sum;$done=0;$errors=@();$clock=[Diagnostics.Stopwatch]::StartNew()
    foreach($f in $files){while($script:paused -and -not $script:cancel){[Windows.Forms.Application]::DoEvents();Start-Sleep -Milliseconds 100};if($script:cancel){break};$current.Text='Arquivo atual: '+$f.Name;if($script:isFolder){$rel=$f.FullName.Substring($script:source.Length).TrimStart('\');$target=Join-Path $final $rel}else{$target=Join-Path $final $f.Name};try{New-Item -ItemType Directory -Path (Split-Path $target -Parent) -Force|Out-Null;[IO.File]::Copy($f.FullName,$target,$true);(Get-Item $target).LastWriteTimeUtc=$f.LastWriteTimeUtc;$done+=$f.Length}catch{$errors+=$_.Exception.Message};$pct=if($total -gt 0){[int](100*$done/$total)}else{100};$el=$clock.Elapsed;$speed=if($el.TotalSeconds -gt 0){$done/$el.TotalSeconds}else{0};$left=if($speed -gt 0){[TimeSpan]::FromSeconds(($total-$done)/$speed)}else{[TimeSpan]::Zero};$bar.Value=[Math]::Min(100,[Math]::Max(0,$pct));$status.Text="$pct%   $([math]::Round($done/1GB,2)) GB de $([math]::Round($total/1GB,2)) GB`r`nDecorrido: $($el.ToString('hh\:mm\:ss'))   Restante: $($left.ToString('hh\:mm\:ss'))   Velocidade: $([math]::Round($speed/1MB,2)) MB/s";[Windows.Forms.Application]::DoEvents()}
    $clock.Stop();$browseBtn.Enabled=$true;$destBtn.Enabled=$true;if($script:cancel){Set-State 'Cancelled';$status.Text+="`r`nCopia cancelada."}elseif($errors.Count){Set-State 'Error';$status.Text+="`r`nConcluida com $($errors.Count) erro(s).";$errors|Set-Content (Join-Path $env:TEMP 'copia-erros.log')}else{$bar.Value=100;Set-State 'Completed';$status.Text+="`r`nCopia concluida com sucesso."}
})
Set-State 'Ready';[void]$form.ShowDialog()
