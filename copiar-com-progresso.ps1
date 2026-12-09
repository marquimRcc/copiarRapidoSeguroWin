Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class ProcessControl {
 [DllImport("ntdll.dll")] public static extern int NtSuspendProcess(IntPtr processHandle);
 [DllImport("ntdll.dll")] public static extern int NtResumeProcess(IntPtr processHandle);
}
"@

$script:state='Ready'; $script:process=$null; $script:source=$null; $script:isFolder=$false; $script:paused=$false
$bg=[Drawing.Color]::FromArgb(25,27,31); $card=[Drawing.Color]::FromArgb(38,41,47); $fg=[Drawing.Color]::WhiteSmoke; $muted=[Drawing.Color]::FromArgb(170,175,185); $blue=[Drawing.Color]::FromArgb(45,135,235); $red=[Drawing.Color]::FromArgb(150,55,60)
$form=New-Object Windows.Forms.Form; $form.Text='FileFlow Rclone'; $form.Size=New-Object Drawing.Size(760,430); $form.StartPosition='CenterScreen'; $form.BackColor=$bg; $form.ForeColor=$fg; $form.Font=New-Object Drawing.Font('Segoe UI',10); $form.FormBorderStyle='FixedSingle'; $form.MaximizeBox=$false
$title=New-Object Windows.Forms.Label; $title.Text='FileFlow Rclone'; $title.Font=New-Object Drawing.Font('Segoe UI Semibold',20); $title.Location=New-Object Drawing.Point(24,18); $title.AutoSize=$true
$sub=New-Object Windows.Forms.Label; $sub.Text='Copia robusta usando o motor rclone'; $sub.ForeColor=$muted; $sub.Location=New-Object Drawing.Point(27,55); $sub.AutoSize=$true
$sourceLabel=New-Object Windows.Forms.Label; $sourceLabel.Text='Origem: nenhuma selecionada'; $sourceLabel.Location=New-Object Drawing.Point(28,95); $sourceLabel.Size=New-Object Drawing.Size(690,25)
$browse=New-Object Windows.Forms.Button; $browse.Text='Procurar origem'; $browse.Location=New-Object Drawing.Point(28,125); $browse.Size=New-Object Drawing.Size(125,32)
$dest=New-Object Windows.Forms.Label; $dest.Text='Destino: nenhum selecionado'; $dest.Location=New-Object Drawing.Point(28,180); $dest.Size=New-Object Drawing.Size(690,25)
$destBtn=New-Object Windows.Forms.Button; $destBtn.Text='Destino'; $destBtn.Location=New-Object Drawing.Point(28,210); $destBtn.Size=New-Object Drawing.Size(100,32)
$play=New-Object Windows.Forms.Button; $play.Text='Iniciar'; $play.Location=New-Object Drawing.Point(470,210); $play.Size=New-Object Drawing.Size(110,32); $play.BackColor=$blue; $play.ForeColor=[Drawing.Color]::White; $play.FlatStyle='Flat'
$cancel=New-Object Windows.Forms.Button; $cancel.Text='Cancelar'; $cancel.Location=New-Object Drawing.Point(590,210); $cancel.Size=New-Object Drawing.Size(110,32); $cancel.BackColor=$red; $cancel.ForeColor=[Drawing.Color]::White; $cancel.FlatStyle='Flat'; $cancel.Enabled=$false
$current=New-Object Windows.Forms.Label; $current.Text='Pronto para iniciar'; $current.Location=New-Object Drawing.Point(28,270); $current.Size=New-Object Drawing.Size(690,25); $current.ForeColor=$muted
$bar=New-Object Windows.Forms.ProgressBar; $bar.Location=New-Object Drawing.Point(28,300); $bar.Size=New-Object Drawing.Size(672,24)
$status=New-Object Windows.Forms.Label; $status.Location=New-Object Drawing.Point(28,335); $status.Size=New-Object Drawing.Size(690,60); $status.ForeColor=$muted
$form.Controls.AddRange(@($title,$sub,$sourceLabel,$browse,$dest,$destBtn,$play,$cancel,$current,$bar,$status))
foreach($b in @($browse,$destBtn)){ $b.FlatStyle='Flat'; $b.BackColor=$card; $b.ForeColor=$fg; $b.FlatAppearance.BorderColor=[Drawing.Color]::FromArgb(75,80,90) }
function Set-State([string]$s){$script:state=$s;switch($s){'Ready'{$play.Text='Iniciar';$play.Enabled=$true;$cancel.Enabled=$false;$status.Text='Pronto para iniciar.'}'Copying'{$play.Text='Pausar';$play.Enabled=$true;$cancel.Enabled=$true}'Paused'{$play.Text='Continuar';$play.Enabled=$true;$cancel.Enabled=$true;$status.Text='Copia pausada.'}'Completed'{$play.Text='Iniciar novamente';$play.Enabled=$true;$cancel.Enabled=$false}'Cancelled'{$play.Text='Iniciar novamente';$play.Enabled=$true;$cancel.Enabled=$false}'Error'{$play.Text='Tentar novamente';$play.Enabled=$true;$cancel.Enabled=$false}}}
function Get-Path([bool]$origin){$d=New-Object Windows.Forms.Form;$d.Text=if($origin){'Escolher origem'}else{'Escolher destino'};$d.Size=New-Object Drawing.Size(620,180);$d.StartPosition='CenterParent';$d.BackColor=$bg;$d.ForeColor=$fg;$d.Font=New-Object Drawing.Font('Segoe UI',10);$d.FormBorderStyle='FixedDialog';$box=New-Object Windows.Forms.TextBox;$box.Location=New-Object Drawing.Point(18,42);$box.Size=New-Object Drawing.Size(565,25);$lab=New-Object Windows.Forms.Label;$lab.Text='Cole o caminho completo:';$lab.Location=New-Object Drawing.Point(18,16);$lab.AutoSize=$true;$ok=New-Object Windows.Forms.Button;$ok.Text='Usar caminho';$ok.Location=New-Object Drawing.Point(18,85);$ok.Size=New-Object Drawing.Size(115,30);$ok.DialogResult='OK';$fd=New-Object Windows.Forms.Button;$fd.Text='Procurar pasta';$fd.Location=New-Object Drawing.Point(143,85);$fd.Size=New-Object Drawing.Size(120,30);$ff=New-Object Windows.Forms.Button;$ff.Text='Procurar arquivo';$ff.Location=New-Object Drawing.Point(273,85);$ff.Size=New-Object Drawing.Size(125,30);$ff.Visible=$origin;$no=New-Object Windows.Forms.Button;$no.Text='Cancelar';$no.Location=New-Object Drawing.Point(480,85);$no.Size=New-Object Drawing.Size(103,30);$no.DialogResult='Cancel';$d.Controls.AddRange(@($lab,$box,$ok,$fd,$ff,$no));$d.AcceptButton=$ok;$d.CancelButton=$no;$fd.Add_Click({$x=New-Object Windows.Forms.FolderBrowserDialog;if($x.ShowDialog($d) -eq 'OK'){$box.Text=$x.SelectedPath}});$ff.Add_Click({$x=New-Object Windows.Forms.OpenFileDialog;if($x.ShowDialog($d) -eq 'OK'){$box.Text=$x.FileName}});if($d.ShowDialog($form) -eq 'OK' -and $box.Text.Trim()){return $box.Text.Trim()};return $null}
$browse.Add_Click({$p=Get-Path $true;if($p){if(Test-Path $p -PathType Container){$script:source=$p;$script:isFolder=$true}elseif(Test-Path $p -PathType Leaf){$script:source=$p;$script:isFolder=$false}else{[Windows.Forms.MessageBox]::Show('O caminho nao existe.','Aviso');return};$sourceLabel.Text='Origem: '+$script:source}})
$destBtn.Add_Click({$p=Get-Path $false;if($p){if(-not(Test-Path $p)){New-Item -ItemType Directory -Path $p -Force|Out-Null};$dest.Text='Destino: '+$p;$dest.Tag=$p}})
$cancel.Add_Click({if([Windows.Forms.MessageBox]::Show('Deseja cancelar a copia?','Confirmar','YesNo','Question') -eq 'Yes'){$script:process.Kill()}})
$play.Add_Click({
 if(-not(Get-Command rclone -ErrorAction SilentlyContinue)){[Windows.Forms.MessageBox]::Show('rclone nao foi encontrado. Instale o rclone e coloque rclone.exe no PATH.','rclone ausente','OK','Error');return}
 if($script:state -eq 'Copying'){$script:paused=$true;[ProcessControl]::NtSuspendProcess($script:process.Handle)|Out-Null;Set-State 'Paused';return}
 if($script:state -eq 'Paused'){$script:paused=$false;[ProcessControl]::NtResumeProcess($script:process.Handle)|Out-Null;Set-State 'Copying';return}
 if(-not $script:source -or -not $dest.Tag){[Windows.Forms.MessageBox]::Show('Selecione a origem e o destino.','Aviso');return}
 $target=if($script:isFolder){Join-Path $dest.Tag (Split-Path $script:source -Leaf)}else{$dest.Tag};$args=@('copy',$script:source,$target,'--progress','--stats=1s','--stats-one-line','--stats-log-level','NOTICE','--transfers','8','--checkers','16','--create-empty-src-dirs')
 $psi=New-Object Diagnostics.ProcessStartInfo;$psi.FileName='rclone';$psi.UseShellExecute=$false;$psi.RedirectStandardOutput=$true;$psi.RedirectStandardError=$true;$psi.CreateNoWindow=$true;$psi.Arguments=(($args|ForEach-Object{'"'+($_ -replace '"','\"')+'"'}) -join ' ')
 $script:process=New-Object Diagnostics.Process;$script:process.StartInfo=$psi;$script:process.EnableRaisingEvents=$true;$script:process.add_OutputDataReceived({param($sender,$e)if($e.Data){$form.BeginInvoke([Action]{ $current.Text=$e.Data;$status.Text=$e.Data })|Out-Null}});$script:process.add_ErrorDataReceived({param($sender,$e)if($e.Data){$form.BeginInvoke([Action]{ $status.Text=$e.Data })|Out-Null}});[void]$script:process.Start();$script:process.BeginOutputReadLine();$script:process.BeginErrorReadLine();$browse.Enabled=$false;$destBtn.Enabled=$false;Set-State 'Copying'
 $timer=New-Object Windows.Forms.Timer;$timer.Interval=500;$timer.Add_Tick({if($script:process.HasExited){$timer.Stop();$browse.Enabled=$true;$destBtn.Enabled=$true;if($script:process.ExitCode -eq 0){Set-State 'Completed';$status.Text='Copia concluida com sucesso.'}else{Set-State 'Error';$status.Text="rclone terminou com codigo $($script:process.ExitCode)."}}});$timer.Start()
})
Set-State 'Ready';[void]$form.ShowDialog()
