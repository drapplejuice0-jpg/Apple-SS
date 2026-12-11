﻿# AppleSS v7 - creator navigation, local-first forensic workspace
# Windows PowerShell 5.1+; no remote code execution, no credential collection, no process-memory reads.

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Xaml
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$script:Findings = New-Object System.Collections.Generic.List[object]
$script:SelectedCreator = 'All creators'
$script:CurrentPage = 'Dashboard'
$script:SelectedToolGroup = 'All Tools'
$script:CustomModsPath = ''
$script:CustomMacroPath = ''
$script:ModrinthProfilesPath = Join-Path $env:APPDATA 'ModrinthApp\profiles'
$script:DefaultModsPath = if (Test-Path -LiteralPath $script:ModrinthProfilesPath) { $script:ModrinthProfilesPath } else { Join-Path $env:APPDATA '.minecraft\mods' }
$script:DefaultPrefetchPath = Join-Path $env:WINDIR 'Prefetch'

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="AppleSS v7 | Screenshare Tool Suite" Height="820" Width="1280" MinHeight="700" MinWidth="1050"
        WindowStartupLocation="CenterScreen" Background="#000000" Foreground="#F3F4F6" FontFamily="Segoe UI">
  <Window.Resources>
    <Style TargetType="Button">
      <Setter Property="Background" Value="#090909"/><Setter Property="Foreground" Value="#F3F4F6"/>
      <Setter Property="BorderBrush" Value="#26070B"/><Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="13,9"/><Setter Property="Margin" Value="0,0,8,0"/>
      <Setter Property="FontSize" Value="13"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="7" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="#210006"/><Setter Property="BorderBrush" Value="#E34B58"/></Trigger><Trigger Property="IsPressed" Value="True"><Setter Property="Background" Value="#3A0009"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="DataGrid"><Setter Property="Background" Value="#050505"/><Setter Property="Foreground" Value="#E7E7EC"/><Setter Property="BorderBrush" Value="#26070B"/><Setter Property="RowBackground" Value="#080808"/><Setter Property="AlternatingRowBackground" Value="#0B0B0B"/><Setter Property="GridLinesVisibility" Value="Horizontal"/><Setter Property="HorizontalGridLinesBrush" Value="#1B0508"/><Setter Property="VerticalGridLinesBrush" Value="#1B0508"/><Setter Property="HeadersVisibility" Value="Column"/><Setter Property="CanUserAddRows" Value="False"/><Setter Property="IsReadOnly" Value="True"/><Setter Property="AutoGenerateColumns" Value="True"/><Setter Property="RowHeaderWidth" Value="0"/></Style>
  </Window.Resources>
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="224"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <Grid.RowDefinitions><RowDefinition Height="72"/><RowDefinition Height="54"/><RowDefinition Height="*"/></Grid.RowDefinitions>
    <Border Grid.Column="0" Grid.RowSpan="3" Background="#111116" BorderBrush="#1B0508" BorderThickness="0,0,1,0">
      <DockPanel LastChildFill="True">
        <StackPanel DockPanel.Dock="Top" Margin="18,16,18,24">
          <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
            <TextBlock x:Name="AppleMark" Text="🍎" FontSize="34" Margin="0,0,10,0" VerticalAlignment="Center" RenderTransformOrigin="0.5,0.5">
              <TextBlock.RenderTransform><ScaleTransform ScaleX="1" ScaleY="1"/></TextBlock.RenderTransform>
            </TextBlock>
            <StackPanel VerticalAlignment="Center">
              <TextBlock Text="AppleSS v7" FontSize="27" FontWeight="Bold" Foreground="#FF5664"/>
              <TextBlock Text="SCREENSHARE TOOL SUITE" FontSize="9" Foreground="#8E8E9A" Margin="1,2,0,0"/>
            </StackPanel>
          </StackPanel>
        </StackPanel>
        <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
          <StackPanel Margin="12,0,12,16">
            <TextBlock Text="WORKSPACE" Foreground="#777783" FontSize="10" FontWeight="Bold" Margin="10,0,0,8"/>
            <Button x:Name="NavDashboard" Content="◈   Dashboard" HorizontalContentAlignment="Left" Margin="0,0,0,6"/>
            <TextBlock Text="LOCAL SCANNERS" Foreground="#777783" FontSize="10" FontWeight="Bold" Margin="10,12,0,8"/>
            <Button x:Name="NavMinecraft" Content="Minecraft Mod Analyzer" HorizontalContentAlignment="Left" Margin="0,0,0,4"/>
            <Button x:Name="NavPrefetch" Content="Prefetch Viewer" HorizontalContentAlignment="Left" Margin="0,0,0,4"/>
            <Button x:Name="NavWindows" Content="Windows Audit" HorizontalContentAlignment="Left" Margin="0,0,0,4"/>
            <Button x:Name="NavMacros" Content="Macro Profile Review" HorizontalContentAlignment="Left" Margin="0,0,0,4"/>
            <Button x:Name="NavJava" Content="Java Runtime" HorizontalContentAlignment="Left" Margin="0,0,0,4"/>
            <Button x:Name="NavModules" Content="All Tools Catalogue" HorizontalContentAlignment="Left" Margin="0,0,0,4"/>
            <Button x:Name="NavEvidence" Content="Evidence &amp; Reports" HorizontalContentAlignment="Left" Margin="0,0,0,4"/>
            <Border Background="#080000" CornerRadius="8" Padding="10" Margin="2,14,2,0">
              <StackPanel><TextBlock Text="LOCAL-FIRST" Foreground="#FF6671" FontWeight="Bold" FontSize="11"/><TextBlock Text="Read-only checks. No token collection, uploads, or hidden downloads." Foreground="#A4A4AE" FontSize="11" TextWrapping="Wrap" Margin="0,5,0,0"/></StackPanel>
            </Border>
          </StackPanel>
        </ScrollViewer>
      </DockPanel>
    </Border>
    <Border Grid.ColumnSpan="2" Grid.Column="0" Grid.Row="0" Background="#000000" BorderBrush="#1B0508" BorderThickness="0,0,0,1" Padding="22,12">
      <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
        <StackPanel VerticalAlignment="Center"><TextBlock x:Name="HeaderTitle" Text="Dashboard" FontSize="20" FontWeight="SemiBold"/><TextBlock Text="Local forensic workspace · Windows" Foreground="#858591" FontSize="11" Margin="0,3,0,0"/></StackPanel>
        <Border Grid.Column="1" Background="#061009" BorderBrush="#12351D" BorderThickness="1" CornerRadius="20" Padding="12,6" VerticalAlignment="Center"><TextBlock Text="●  LOCAL MODE" Foreground="#7FE0A0" FontSize="10" FontWeight="Bold"/></Border>
      </Grid>
    </Border>
    <Border Grid.Column="0" Grid.ColumnSpan="2" Grid.Row="1" Background="#080808" BorderBrush="#26070B" BorderThickness="0,0,0,1" Padding="18,7">
      <DockPanel LastChildFill="True" VerticalAlignment="Center">
        <TextBlock DockPanel.Dock="Left" Text="CREATORS" Foreground="#FF6671" FontSize="10" FontWeight="Bold" VerticalAlignment="Center" Margin="2,0,16,0"/>
        <ScrollViewer HorizontalScrollBarVisibility="Auto" VerticalScrollBarVisibility="Disabled">
          <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
            <Button x:Name="NavCreatorOrbdiff" Content="◈  Orbdiff" Margin="0,0,7,0" Padding="12,7"/>
            <Button x:Name="NavCreatorSpokwn" Content="◈  Spokwn" Margin="0,0,7,0" Padding="12,7"/>
            <Button x:Name="NavCreatorTonynoh" Content="◈  Tonynoh" Margin="0,0,7,0" Padding="12,7"/>
            <Button x:Name="NavCreatorRedLotus" Content="◈  RedLotus" Margin="0,0,7,0" Padding="12,7" IsEnabled="False" ToolTip="No RedLotus entries are present in the current imported catalogue."/>
            <Button x:Name="NavCreatorPraiselily" Content="◈  Praiselily" Margin="0,0,7,0" Padding="12,7"/>
            <Button x:Name="NavCreatorZimmerman" Content="◈  Zimmerman" Margin="0,0,7,0" Padding="12,7"/>
            <Button x:Name="NavCreatorNirSoft" Content="◈  NirSoft" Margin="0,0,7,0" Padding="12,7"/>
            <Button x:Name="NavCreatorOthers" Content="◈  Others" Margin="0,0,7,0" Padding="12,7"/>
          </StackPanel>
        </ScrollViewer>
      </DockPanel>
    </Border>
    <Grid Grid.Column="1" Grid.Row="2" Margin="22,18,22,18">
      <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="145"/></Grid.RowDefinitions>
      <StackPanel Grid.Row="0" Margin="0,0,0,14"><TextBlock x:Name="PageTitle" Text="Welcome back" FontSize="25" FontWeight="Bold"/><TextBlock x:Name="PageDescription" Text="Choose a module from the left to inspect local Minecraft and Windows artefacts." Foreground="#A1A1AC" FontSize="12" TextWrapping="Wrap" Margin="0,5,0,0"/></StackPanel>
      <Border Grid.Row="1" Background="#050505" BorderBrush="#1B0508" BorderThickness="1" CornerRadius="10" Padding="12" Margin="0,0,0,12">
        <DockPanel LastChildFill="False"><StackPanel DockPanel.Dock="Left" Orientation="Horizontal"><Button x:Name="PrimaryAction" Content="Run scan" Background="#8E2634" BorderBrush="#D84B5B"/><Button x:Name="SecondaryAction" Content="Secondary action"/><Button x:Name="ExportAction" Content="Export CSV"/><Button x:Name="ClearAction" Content="Clear results"/></StackPanel><TextBlock x:Name="StatusText" DockPanel.Dock="Right" Text="READY" Foreground="#8FE0A8" VerticalAlignment="Center" FontWeight="Bold" FontSize="11"/></DockPanel>
      </Border>
      <Border x:Name="ModuleFilterPanel" Grid.Row="2" Background="#050505" BorderBrush="#1B0508" BorderThickness="1" CornerRadius="10" Padding="10" Margin="0,0,0,10" Visibility="Collapsed">
        <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="2*"/><ColumnDefinition Width="220"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
          <TextBox x:Name="ModuleSearch" Height="34" Padding="9,7" Background="#020202" Foreground="#F3F4F6" BorderBrush="#26070B" CaretBrush="#FF6671" VerticalContentAlignment="Center" ToolTip="Search module names and descriptions" />
          <ComboBox x:Name="CreatorFilter" Grid.Column="1" Height="34" Margin="10,0,0,0" Padding="8,5" Background="#0B0B0B" Foreground="#F3F4F6" BorderBrush="#26070B" />
          <TextBlock x:Name="ModuleCount" Grid.Column="2" Margin="14,0,4,0" VerticalAlignment="Center" Foreground="#A7A7B2" FontSize="11" Text="0 modules" />
        </Grid>
      </Border>
      <Border Grid.Row="3" Background="#050505" BorderBrush="#1B0508" BorderThickness="1" CornerRadius="10" Padding="8">
        <DataGrid x:Name="ResultsGrid" AutoGenerateColumns="True" IsReadOnly="True" CanUserSortColumns="True" SelectionMode="Single" SelectionUnit="FullRow" />
      </Border>
      <Border Grid.Row="4" Background="#050505" BorderBrush="#1B0508" BorderThickness="1" CornerRadius="10" Padding="10" Margin="0,12,0,0">
        <DockPanel><TextBlock DockPanel.Dock="Top" Text="ACTIVITY LOG" Foreground="#FF6671" FontWeight="Bold" FontSize="10" Margin="2,0,0,7"/><TextBox x:Name="LogBox" Background="#020202" Foreground="#BFC0C9" BorderThickness="0" FontFamily="Consolas" FontSize="11" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"/></DockPanel>
      </Border>
    </Grid>
  </Grid>
</Window>
'@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)
$applePulse = New-Object System.Windows.Media.Animation.DoubleAnimation
$applePulse.From = 1.0; $applePulse.To = 1.13; $applePulse.Duration = [TimeSpan]::FromSeconds(0.85); $applePulse.AutoReverse = $true; $applePulse.RepeatBehavior = [System.Windows.Media.Animation.RepeatBehavior]::Forever
$appleMark = $window.FindName('AppleMark')
$appleMark.RenderTransform.BeginAnimation([System.Windows.Media.ScaleTransform]::ScaleXProperty, $applePulse)
$appleMark.RenderTransform.BeginAnimation([System.Windows.Media.ScaleTransform]::ScaleYProperty, $applePulse)
$names = 'AppleMark','HeaderTitle','PageTitle','PageDescription','PrimaryAction','SecondaryAction','ExportAction','ClearAction','StatusText','ResultsGrid','LogBox','ModuleFilterPanel','ModuleSearch','CreatorFilter','ModuleCount','NavDashboard','NavMinecraft','NavPrefetch','NavWindows','NavMacros','NavJava','NavModules','NavEvidence','NavCreatorOrbdiff','NavCreatorSpokwn','NavCreatorTonynoh','NavCreatorRedLotus','NavCreatorPraiselily','NavCreatorZimmerman','NavCreatorNirSoft','NavCreatorOthers'
foreach ($n in $names) { Set-Variable -Name $n -Value $window.FindName($n) -Scope Script }

function Write-Log([string]$Message) {
    $stamp = Get-Date -Format 'HH:mm:ss'
    $script:LogBox.AppendText("[$stamp] $Message`r`n")
    $script:LogBox.ScrollToEnd()
}
function Set-Status([string]$Message, [bool]$Good = $true) {
    $script:StatusText.Text = $Message.ToUpperInvariant()
    $script:StatusText.Foreground = if ($Good) { [Windows.Media.Brushes]::LightGreen } else { [Windows.Media.Brushes]::Salmon }
}
function Add-Finding {
    param([string]$Module,[string]$Severity,[string]$Item,[string]$Finding,[string]$Details)
    $script:Findings.Add([pscustomobject]@{Time=(Get-Date -Format 'yyyy-MM-dd HH:mm:ss');Module=$Module;Severity=$Severity;Item=$Item;Finding=$Finding;Details=$Details})
}
function Refresh-Grid {
    $script:ResultsGrid.ItemsSource = $null
    $script:ResultsGrid.ItemsSource = @($script:Findings)
}
function Clear-Results {
    $script:Findings.Clear(); Refresh-Grid; Write-Log 'Results cleared.'; Set-Status 'Ready'
}
function Choose-Folder([string]$InitialPath) {
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = 'Choose a folder to scan (read-only)'
    if ($InitialPath -and (Test-Path -LiteralPath $InitialPath)) { $dlg.SelectedPath = $InitialPath }
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { return $dlg.SelectedPath }
    return $null
}
function Export-Report {
    if ($script:Findings.Count -eq 0) { [System.Windows.MessageBox]::Show('There are no findings to export yet.','AppleSS') | Out-Null; return }
    $dlg = New-Object Microsoft.Win32.SaveFileDialog
    $dlg.Title = 'Export AppleSS report'; $dlg.Filter = 'CSV report (*.csv)|*.csv'; $dlg.FileName = 'AppleSS_Report_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + '.csv'
    if ($dlg.ShowDialog()) { $script:Findings | Export-Csv -LiteralPath $dlg.FileName -NoTypeInformation -Encoding UTF8; Write-Log "Report exported to $($dlg.FileName)"; Set-Status 'Report exported' }
}
function Scan-JavaRuntime {
    Write-Log 'Checking Java process inventory (metadata only; no command lines or memory reads).'; Set-Status 'Scanning'
    $items = @(Get-Process -Name java,javaw -ErrorAction SilentlyContinue)
    if ($items.Count -eq 0) { Add-Finding 'Java Runtime' 'INFO' 'java.exe / javaw.exe' 'No Java processes found' 'Minecraft may be closed, or the launcher may use another process name.' }
    foreach ($p in $items) {
        $started = 'Unavailable'; try { $started = $p.StartTime.ToString('yyyy-MM-dd HH:mm:ss') } catch {}
        Add-Finding 'Java Runtime' 'INFO' ("{0} · PID {1}" -f $p.ProcessName,$p.Id) 'Java process detected' ("Start time: {0}; CPU seconds: {1}" -f $started,[math]::Round($p.CPU,1))
    }
    Refresh-Grid; Write-Log ("Java processes found: {0}" -f $items.Count); Set-Status 'Complete'
}
function Scan-Prefetch {
    $path = $script:DefaultPrefetchPath
    Write-Log "Listing Prefetch files in $path (metadata only)."; Set-Status 'Scanning'
    if (-not (Test-Path -LiteralPath $path)) { Add-Finding 'Prefetch' 'WARN' $path 'Folder unavailable' 'Access may be restricted or Prefetch may be disabled.'; Refresh-Grid; Set-Status 'Complete'; return }
    $files = @(Get-ChildItem -LiteralPath $path -Filter '*.pf' -File -ErrorAction SilentlyContinue)
    foreach ($f in $files) {
        $ro = (($f.Attributes -band [IO.FileAttributes]::ReadOnly) -ne 0)
        $sev = if ($ro) { 'REVIEW' } else { 'INFO' }
        $note = if ($ro) { 'File is marked read-only; verify whether this is intentional.' } else { 'Basic file inventory only; this does not parse Prefetch internals.' }
        Add-Finding 'Prefetch' $sev $f.Name 'Prefetch file listed' ("Size: {0} bytes; modified: {1}; read-only: {2}. {3}" -f $f.Length,$f.LastWriteTime,$ro,$note)
    }
    if ($files.Count -eq 0) { Add-Finding 'Prefetch' 'INFO' $path 'No .pf files found' 'Could be disabled, empty, or inaccessible.' }
    Refresh-Grid; Write-Log ("Prefetch files listed: {0}" -f $files.Count); Set-Status 'Complete'
}
function Scan-WindowsAudit {
    Write-Log 'Running read-only Windows configuration checks.'; Set-Status 'Scanning'
    $prefetchKey = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters'
    try {
        $v = (Get-ItemProperty -LiteralPath $prefetchKey -Name EnablePrefetcher -ErrorAction Stop).EnablePrefetcher
        $sev = if ([int]$v -le 1) { 'REVIEW' } else { 'INFO' }
        Add-Finding 'Windows Audit' $sev 'EnablePrefetcher' "Registry value: $v" 'A value of 0 or 1 may limit Prefetch. Managed devices can have intentional policies.'
    } catch { Add-Finding 'Windows Audit' 'INFO' 'EnablePrefetcher' 'Value unavailable' 'The registry value could not be read.' }
    foreach ($key in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System','HKLM:\Software\Microsoft\Windows\CurrentVersion\Policies\System')) {
        foreach ($name in @('DisableTaskMgr','DisableRegistryTools','DisableCMD')) {
            try { $val=(Get-ItemProperty -LiteralPath $key -Name $name -ErrorAction Stop).$name; if ($val -eq 1) { Add-Finding 'Windows Audit' 'REVIEW' $name 'Restriction policy is enabled' "$key. This may be intentional on managed PCs; AppleSS does not change it." } } catch {}
        }
    }
    $hosts = Join-Path $env:WINDIR 'System32\drivers\etc\hosts'
    if (Test-Path -LiteralPath $hosts) {
        foreach ($line in (Get-Content -LiteralPath $hosts -ErrorAction SilentlyContinue)) {
            if ($line -match '^\s*(0\.0\.0\.0|127\.0\.0\.1)\s+(github\.com|discord\.com|discordapp\.com|modrinth\.com|virustotal\.com)\b') {
                Add-Finding 'Windows Audit' 'REVIEW' 'hosts file' 'Known service is redirected locally' $line.Trim()
            }
        }
    }
    try { $svc=Get-Service -Name SysMain -ErrorAction Stop; Add-Finding 'Windows Audit' 'INFO' 'SysMain service' ("Status: {0}; Start type: {1}" -f $svc.Status,$svc.StartType) 'Service state is informational; do not treat it alone as evidence of tampering.' } catch {}
    try {
        $since=(Get-Date).AddDays(-14)
        $ev=@(Get-WinEvent -FilterHashtable @{LogName='System';Id=104;StartTime=$since} -MaxEvents 10 -ErrorAction Stop)
        foreach ($e in $ev) { Add-Finding 'Windows Audit' 'REVIEW' 'System event 104' 'An event log was cleared' ("Time: {0}; Provider: {1}. Context is required." -f $e.TimeCreated,$e.ProviderName) }
    } catch { Add-Finding 'Windows Audit' 'INFO' 'Event log 104' 'Not available' 'The System log could not be queried or no matching events were found.' }
    try {
        $ev2=@(Get-WinEvent -FilterHashtable @{LogName='Security';Id=1102;StartTime=(Get-Date).AddDays(-14)} -MaxEvents 10 -ErrorAction Stop)
        foreach ($e in $ev2) { Add-Finding 'Windows Audit' 'REVIEW' 'Security event 1102' 'Security audit log cleared' ("Time: {0}. Context is required." -f $e.TimeCreated) }
    } catch { Add-Finding 'Windows Audit' 'INFO' 'Security event 1102' 'Not available' 'Reading the Security log may require permission, or no matching events were found.' }
    Refresh-Grid; Write-Log 'Windows audit completed. No settings were changed.'; Set-Status 'Complete'
}
function Scan-Mods {
    $path = $script:CustomModsPath
    if (-not $path) { $path = $script:DefaultModsPath }
    if (-not (Test-Path -LiteralPath $path)) { $chosen=Choose-Folder $script:DefaultModsPath; if (-not $chosen) { return }; $path=$chosen; $script:CustomModsPath=$path }
    Write-Log "Scanning JAR archives in $path (never executes mod code)."; Set-Status 'Scanning'
    $jars=@(Get-ChildItem -LiteralPath $path -Filter '*.jar' -File -Recurse -ErrorAction SilentlyContinue | Select-Object -First 500)
    $pattern='(?i)(meteorclient|meteordevelopment|liquidbounce|wurstclient|novoware|doomsdayclient|vapeclient|rusherhack|impactclient|aristois|autocrystal|killaura|triggerbot|autoclicker|silentaim|aimassist|freecam|xray)'
    foreach ($jar in $jars) {
        $hits=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        $classCount=0; $archive=$null
        try {
            $archive=[IO.Compression.ZipFile]::OpenRead($jar.FullName)
            foreach ($entry in $archive.Entries) {
                if ($entry.FullName -match '\.class$') { $classCount++ }
                foreach ($m in [regex]::Matches($entry.FullName,$pattern)) { [void]$hits.Add($m.Value) }
                if (($entry.FullName -match '\.(class|json)$') -and $entry.Length -gt 0 -and $entry.Length -le 1048576 -and $hits.Count -lt 20) {
                    $stream=$entry.Open(); $ms=New-Object IO.MemoryStream
                    try { $stream.CopyTo($ms); $txt=[Text.Encoding]::UTF8.GetString($ms.ToArray()); $txt=$txt.Normalize([Text.NormalizationForm]::FormKC); foreach ($m in [regex]::Matches($txt,$pattern)) { [void]$hits.Add($m.Value) } }
                    finally { $stream.Dispose(); $ms.Dispose() }
                }
            }
        } catch { [void]$hits.Add('Archive read error') }
        finally { if ($archive) { $archive.Dispose() } }
        $hash=''; try { $hash=(Get-FileHash -LiteralPath $jar.FullName -Algorithm SHA256).Hash } catch {}
        $sev=if ($hits.Count -gt 0) { 'REVIEW' } else { 'INFO' }
        $finding=if ($hits.Count -gt 0) { 'Potential indicators found' } else { 'No configured string indicators found' }
        $details="Classes: $classCount; SHA256: $hash"
        if ($hits.Count -gt 0) { $details += '; Matches: ' + (@($hits) -join ', ') }
        $details += '. String matches are leads only; false positives are possible.'
        Add-Finding 'Minecraft Mods' $sev $jar.Name $finding $details
    }
    if ($jars.Count -eq 0) { Add-Finding 'Minecraft Mods' 'INFO' $path 'No JAR files found' 'Choose the correct Minecraft instance mods folder.' }
    Refresh-Grid; Write-Log ("JAR files checked: {0}" -f $jars.Count); Set-Status 'Complete'
}
function Scan-MacroProfiles {
    $profiles=@(
      "$env:LOCALAPPDATA\LGHUB", "$env:APPDATA\LGHUB", "$env:PROGRAMDATA\LGHUB",
      "$env:APPDATA\Logitech\Logitech Gaming Software", "$env:LOCALAPPDATA\Logitech",
      "$env:APPDATA\Razer\Synapse3", "$env:APPDATA\Razer\Synapse", "$env:LOCALAPPDATA\Razer\Synapse3", "$env:PROGRAMDATA\Razer\Synapse3",
      "$env:APPDATA\SteelSeries\SteelSeries GG", "$env:LOCALAPPDATA\SteelSeries\SteelSeries GG",
      "$env:APPDATA\Corsair\CUE5", "$env:APPDATA\Corsair\CUE4", "$env:LOCALAPPDATA\Corsair"
    )
    if ($script:CustomMacroPath) { $profiles=@($script:CustomMacroPath) }
    $rx='(?i)["'']?(macro|macros|sequence|repeat|delay|commands|keybind|key_bind)["'']?\s*[:=]'
    $count=0; Write-Log 'Scanning selected peripheral-software profile files once; no background watcher.'; Set-Status 'Scanning'
    foreach ($dir in $profiles) {
        if (-not (Test-Path -LiteralPath $dir)) { continue }
        $files=@(Get-ChildItem -LiteralPath $dir -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -in @('.json','.xml','.cfg','.cueprofile') } | Select-Object -First 1500)
        foreach ($f in $files) {
            if ($f.Length -gt 2097152) { continue }
            try {
                $raw=Get-Content -LiteralPath $f.FullName -Raw -ErrorAction Stop
                $matches=[regex]::Matches($raw,$rx)
                if ($matches.Count -gt 0) {
                    $keys=@($matches | ForEach-Object { $_.Groups[1].Value.ToLowerInvariant() } | Select-Object -Unique)
                    Add-Finding 'Macro Profiles' 'REVIEW' $f.Name 'Macro-related profile fields found' ("Software profile path: {0}; field names: {1}. This is not proof of prohibited macro use; review with context." -f $f.DirectoryName,($keys -join ', '))
                    $count++
                }
            } catch {}
        }
    }
    if ($count -eq 0) { Add-Finding 'Macro Profiles' 'INFO' 'Peripheral profiles' 'No macro-related fields found in scanned files' 'Only selected known profile folders were checked.' }
    Refresh-Grid; Write-Log ("Profile files with macro-related fields: {0}" -f $count); Set-Status 'Complete'
}
function Apply-ModuleFilter {
    if (-not $script:ModuleCatalogue) { return }
    $q = [string]$script:ModuleSearch.Text
    $creator = [string]$script:CreatorFilter.SelectedItem
    $group = [string]$script:SelectedToolGroup
    $items = @($script:ModuleCatalogue | Where-Object {
        (($group -eq 'All Tools') -or ($_.ToolGroup -eq $group)) -and
        (($script:SelectedCreator -eq 'All creators') -or ($_.Creator -eq $script:SelectedCreator)) -and
        (($creator -eq 'All creators') -or ($_.Creator -eq $creator)) -and
        ((-not $q) -or ($_.Module -like "*$q*") -or ($_.Description -like "*$q*") -or ($_.Creator -like "*$q*") -or ($_.ToolGroup -like "*$q*"))
    } | Sort-Object ToolGroup,Module)
    $script:ResultsGrid.ItemsSource = $null
    $script:ResultsGrid.ItemsSource = $items
    $script:ModuleCount.Text = "$($items.Count) of $($script:ModuleCatalogue.Count) tools"
}

function Show-ModuleLibrary {
    $catalogueJson = @'
[
  {
    "name": "PrefetchView",
    "desc": "Parses prefetch, extracts file info",
    "category": "Orbdiff",
    "type": "GitHub",
    "url": "https://github.com/Orbdiff/PrefetchView/releases/latest",
    "command": ""
  },
  {
    "name": "BAMReveal",
    "desc": "Parses BAM forensic artefact",
    "category": "Orbdiff",
    "type": "GitHub",
    "url": "https://github.com/Orbdiff/BAMReveal/releases/latest",
    "command": ""
  },
  {
    "name": "StringsParser",
    "desc": "Strings + YARA + signatures scanner",
    "category": "Orbdiff",
    "type": "GitHub",
    "url": "https://github.com/Orbdiff/StringsParser/releases/latest",
    "command": ""
  },
  {
    "name": "Fileless",
    "desc": "Detects fileless via eventlog + memdump",
    "category": "Orbdiff",
    "type": "GitHub",
    "url": "https://github.com/Orbdiff/Fileless/releases/latest",
    "command": ""
  },
  {
    "name": "DPS-Analyzer",
    "desc": "Analyzes DPS memory",
    "category": "Orbdiff",
    "type": "GitHub",
    "url": "https://github.com/Orbdiff/DPS-Analyzer/releases/latest",
    "command": ""
  },
  {
    "name": "UserAssistView",
    "desc": "Parses UserAssist registry artifact",
    "category": "Orbdiff",
    "type": "GitHub",
    "url": "https://github.com/Orbdiff/UserAssistView/releases/latest",
    "command": ""
  },
  {
    "name": "JournalParser",
    "desc": "Parses NTFS USNJournal entries",
    "category": "Orbdiff",
    "type": "GitHub",
    "url": "https://github.com/Orbdiff/JournalParser/releases/latest",
    "command": ""
  },
  {
    "name": "InjGen",
    "desc": "Detects JNI/JVMTI memory injections",
    "category": "Orbdiff",
    "type": "GitHub",
    "url": "https://github.com/Orbdiff/InjGen/releases/latest",
    "command": ""
  },
  {
    "name": "USBDetector",
    "desc": "Detects USB device history",
    "category": "Orbdiff",
    "type": "GitHub",
    "url": "https://github.com/Orbdiff/USBDetector/releases/latest",
    "command": ""
  },
  {
    "name": "PFTrace",
    "desc": "Rundll32/Regsvr32 prefetch analysis",
    "category": "Orbdiff",
    "type": "GitHub",
    "url": "https://github.com/Orbdiff/PFTrace/releases/latest",
    "command": ""
  },
  {
    "name": "CheckDeletedUSN",
    "desc": "Compares USN timestamp vs boot time",
    "category": "Orbdiff",
    "type": "GitHub",
    "url": "https://github.com/Orbdiff/CheckDeletedUSN/releases/latest",
    "command": ""
  },
  {
    "name": "JARParser",
    "desc": "Parses JAR prefetch, DcomLaunch strings",
    "category": "Orbdiff",
    "type": "GitHub",
    "url": "https://github.com/Orbdiff/JARParser/releases/latest",
    "command": ""
  },
  {
    "name": "MFT-HardLink",
    "desc": "Finds hard link entries in the MFT",
    "category": "Orbdiff",
    "type": "Web",
    "url": "https://github.com/Orbdiff/MFT-HardLink/releases/download/v1.2/HardLink.exe",
    "command": ""
  },
  {
    "name": "AmcacheParser (Orbdiff)",
    "desc": "Parses Amcache execution records",
    "category": "Orbdiff",
    "type": "Web",
    "url": "https://github.com/Orbdiff/AmcacheParser/releases/download/v1.0/AmcacheParser.exe",
    "command": ""
  },
  {
    "name": "BAM-parser",
    "desc": "Parses BAM entries for execution history",
    "category": "Spokwn",
    "type": "GitHub",
    "url": "https://github.com/spokwn/BAM-parser/releases/latest",
    "command": ""
  },
  {
    "name": "PathsParser",
    "desc": "Extracts and analyzes executable paths",
    "category": "Spokwn",
    "type": "GitHub",
    "url": "https://github.com/spokwn/PathsParser/releases/latest",
    "command": ""
  },
  {
    "name": "JournalTrace",
    "desc": "Traces file activity via USN journal",
    "category": "Spokwn",
    "type": "GitHub",
    "url": "https://github.com/spokwn/JournalTrace/releases/latest",
    "command": ""
  },
  {
    "name": "KernelLiveDumpTool",
    "desc": "Captures live kernel memory dump",
    "category": "Spokwn",
    "type": "GitHub",
    "url": "https://github.com/spokwn/KernelLiveDumpTool/releases/latest",
    "command": ""
  },
  {
    "name": "BamDeletedKeys",
    "desc": "Finds deleted BAM registry keys",
    "category": "Spokwn",
    "type": "GitHub",
    "url": "https://github.com/spokwn/BamDeletedKeys/releases/latest",
    "command": ""
  },
  {
    "name": "Espouken Tool",
    "desc": "All-in-one SS forensics toolkit",
    "category": "Spokwn",
    "type": "GitHub",
    "url": "https://github.com/spokwn/Tool/releases/latest",
    "command": ""
  },
  {
    "name": "pcasvc-executed",
    "desc": "Extracts PCA service execution records",
    "category": "Spokwn",
    "type": "GitHub",
    "url": "https://github.com/spokwn/pcasvc-executed/releases/latest",
    "command": ""
  },
  {
    "name": "process-parser",
    "desc": "Parses process execution artefacts",
    "category": "Spokwn",
    "type": "GitHub",
    "url": "https://github.com/spokwn/process-parser/releases/latest",
    "command": ""
  },
  {
    "name": "prefetch-parser",
    "desc": "Parses Windows prefetch files",
    "category": "Spokwn",
    "type": "GitHub",
    "url": "https://github.com/spokwn/prefetch-parser/releases/latest",
    "command": ""
  },
  {
    "name": "ActivitiesCache",
    "desc": "Parses ActivitiesCache execution history",
    "category": "Spokwn",
    "type": "GitHub",
    "url": "https://github.com/spokwn/ActivitiesCache-execution/releases/latest",
    "command": ""
  },
  {
    "name": "MeowDoomsdayFucker",
    "desc": "Detects Doomsday cheat artefacts",
    "category": "Tonynoh",
    "type": "GitHub",
    "url": "https://github.com/MeowTonynoh/MeowDoomsdayFucker/releases/latest",
    "command": ""
  },
  {
    "name": "MeowResolver",
    "desc": "Resolves obfuscated strings in binaries",
    "category": "Tonynoh",
    "type": "GitHub",
    "url": "https://github.com/MeowTonynoh/MeowResolver/releases/latest",
    "command": ""
  },
  {
    "name": "MeowNovowareFucker",
    "desc": "Detects Novoware cheat artefacts",
    "category": "Tonynoh",
    "type": "GitHub",
    "url": "https://github.com/MeowTonynoh/MeowNovowareFucker/releases/latest",
    "command": ""
  },
  {
    "name": "MeowImportsChecker",
    "desc": "Checks PE imports for suspicious DLLs",
    "category": "Tonynoh",
    "type": "GitHub",
    "url": "https://github.com/MeowTonynoh/MeowImportsChecker/releases/latest",
    "command": ""
  },
  {
    "name": "MeowClientsFucker",
    "desc": "Detects known cheat client artefacts",
    "category": "Tonynoh",
    "type": "GitHub",
    "url": "https://github.com/MeowTonynoh/MeowClientFucker/releases/latest",
    "command": ""
  },
  {
    "name": "AltDetector",
    "desc": "Lists Minecraft + Discord accounts on the PC",
    "category": "Praiselily",
    "type": "Web",
    "url": "https://github.com/praiselily/AltDetector/releases/latest/download/AltDetector.exe",
    "command": ""
  },
  {
    "name": "Collector",
    "desc": "Downloads SS tools (adds Defender exclusion)",
    "category": "Praiselily",
    "type": "Cmd",
    "url": "",
    "command": "Invoke-Expression (Invoke-RestMethod 'https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Collector.ps1')"
  },
  {
    "name": "CommonDirectories",
    "desc": "Lists files in common suspicious dirs",
    "category": "Praiselily",
    "type": "Cmd",
    "url": "",
    "command": "Invoke-Expression (Invoke-RestMethod 'https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/CommonDirectories.ps1')"
  },
  {
    "name": "DoomsdayFinder",
    "desc": "Hunts for Doomsday client traces",
    "category": "Praiselily",
    "type": "Cmd",
    "url": "",
    "command": "Invoke-Expression (Invoke-RestMethod 'https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/DoomsdayFinder.ps1')"
  },
  {
    "name": "HarddiskConverter",
    "desc": "Converts \\Device\\HarddiskVolume paths",
    "category": "Praiselily",
    "type": "Cmd",
    "url": "",
    "command": "Invoke-Expression (Invoke-RestMethod 'https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/HarddiskConverter.ps1')"
  },
  {
    "name": "IHateScreensharing",
    "desc": "Lily's screenshare check script (admin)",
    "category": "Praiselily",
    "type": "Cmd",
    "url": "",
    "command": "Invoke-Expression (Invoke-RestMethod 'https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/IHateScreensharing.ps1')"
  },
  {
    "name": "SchedulesV2",
    "desc": "Finds suspicious / unsigned scheduled tasks",
    "category": "Praiselily",
    "type": "Cmd",
    "url": "",
    "command": "Invoke-Expression (Invoke-RestMethod 'https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/SchedulesV2.ps1')"
  },
  {
    "name": "Service-Enabler",
    "desc": "GUI to re-enable SS-relevant services",
    "category": "Praiselily",
    "type": "Cmd",
    "url": "",
    "command": "Invoke-Expression (Invoke-RestMethod 'https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Service-Enabler.ps1')"
  },
  {
    "name": "Services",
    "desc": "Lists and analyzes services (admin)",
    "category": "Praiselily",
    "type": "Cmd",
    "url": "",
    "command": "Invoke-Expression (Invoke-RestMethod 'https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Services.ps1')"
  },
  {
    "name": "ShellSearch",
    "desc": "Searches PowerShell event logs (admin)",
    "category": "Praiselily",
    "type": "Cmd",
    "url": "",
    "command": "Invoke-Expression (Invoke-RestMethod 'https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/ShellSearch.ps1')"
  },
  {
    "name": "SignedScheduledTasks",
    "desc": "Finds unsigned / suspicious scheduled tasks",
    "category": "Praiselily",
    "type": "Cmd",
    "url": "",
    "command": "Invoke-Expression (Invoke-RestMethod 'https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Signed-Scheduled-Tasks')"
  },
  {
    "name": "Spokwn-Collect",
    "desc": "Downloads Spokwn's tools to C:\\Screenshare",
    "category": "Praiselily",
    "type": "Cmd",
    "url": "",
    "command": "Invoke-Expression (Invoke-RestMethod 'https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Spokwn-Collect.ps1')"
  },
  {
    "name": "ComputerActivityView",
    "desc": "Timeline of computer activity events",
    "category": "Others",
    "type": "Link",
    "url": "https://www.nirsoft.net/utils/computer_activity_view.html",
    "command": ""
  },
  {
    "name": "AmcacheParser",
    "desc": "Parses AMCache with YARA + signatures",
    "category": "Others",
    "type": "Web",
    "url": "https://download.ericzimmermanstools.com/net/AmcacheParser.zip",
    "command": ""
  },
  {
    "name": "SystemInformer",
    "desc": "Advanced process and kernel inspector",
    "category": "Others",
    "type": "Link",
    "url": "https://www.systeminformer.com/canary",
    "command": ""
  },
  {
    "name": "DIE-engine",
    "desc": "Detects file type, packer, compiler",
    "category": "Others",
    "type": "Web",
    "url": "https://github.com/horsicq/DIE-engine/releases/download/3.10/die_win64_portable_3.10_x64.zip",
    "command": ""
  },
  {
    "name": "RegistryScanner",
    "desc": "Scans registry for suspicious entries",
    "category": "Others",
    "type": "Web",
    "url": "https://github.com/Inkenal/RegistryScanner/releases/download/main/RegistryScanner.exe",
    "command": ""
  },
  {
    "name": "VigilsTaskParser",
    "desc": "Parses scheduled tasks for review",
    "category": "Others",
    "type": "Web",
    "url": "https://github.com/Inkenal/TaskParser/releases/download/main/VigilsTaskParser.exe",
    "command": ""
  },
  {
    "name": "MarsPixelDumpAnalyzer",
    "desc": "Analyzes memory dumps for cheat traces",
    "category": "Others",
    "type": "Web",
    "url": "https://github.com/zedoonvm1/MarsPixelDumpAnalyzer/releases/download/Dev/MarsPixelDumpAnalyzer.exe",
    "command": ""
  },
  {
    "name": "Storm Fuser Finder",
    "desc": "Finds Fuser artefacts on the system",
    "category": "Others",
    "type": "Web",
    "url": "https://github.com/Sorted1/StormSS-Fuser-Finder/releases/download/Main/Storm.Fuser.Finder.zip",
    "command": ""
  },
  {
    "name": "Recaf",
    "desc": "Java bytecode editor / decompiler (needs Java)",
    "category": "Others",
    "type": "Web",
    "url": "https://github.com/Col-E/Recaf/releases/download/2.21.14/recaf-2.21.14-J8-jar-with-dependencies.jar",
    "command": ""
  },
  {
    "name": "MSC Event Viewer",
    "desc": "Event log viewer for SS checks",
    "category": "Others",
    "type": "Web",
    "url": "https://github.com/piespeas/MSC-Event-Viewer/releases/download/BETA/Event.Viewer.MSC.exe",
    "command": ""
  },
  {
    "name": "DQRKIS-FUCKER",
    "desc": "Detects DQRKIS cheat artefacts",
    "category": "Others",
    "type": "Cmd",
    "url": "",
    "command": "Invoke-Expression (Invoke-RestMethod 'https://raw.githubusercontent.com/cheesecatlol/DQRKIS-FUCKER/refs/heads/main/DqrkisFucker.ps1')"
  },
  {
    "name": "Jarabel",
    "desc": "Locates .jar files with detailed checks",
    "category": "Others",
    "type": "GitHub",
    "url": "https://github.com/nay-cat/Jarabel/releases/latest",
    "command": ""
  },
  {
    "name": "Luyten",
    "desc": "Open source Java decompiler GUI (Procyon)",
    "category": "Others",
    "type": "GitHub",
    "url": "https://github.com/deathmarine/Luyten/releases/latest",
    "command": ""
  },
  {
    "name": "VMAware",
    "desc": "Advanced VM detection library and tool",
    "category": "Others",
    "type": "GitHub",
    "url": "https://github.com/NotRequiem/VMAware/releases/latest",
    "command": ""
  },
  {
    "name": "Velociraptor",
    "desc": "Endpoint DFIR and threat hunting agent",
    "category": "Others",
    "type": "GitHub",
    "url": "https://github.com/Velocidex/velociraptor/releases/latest",
    "command": ""
  },
  {
    "name": "NTFS Parser",
    "desc": "NTFS forensics: MFT, Bitlocker, USN",
    "category": "Others",
    "type": "GitHub",
    "url": "https://github.com/thewhiteninja/ntfstool/releases/latest",
    "command": ""
  },
  {
    "name": "Hayabusa",
    "desc": "Fast forensics timeline generator",
    "category": "Others",
    "type": "Web",
    "url": "https://github.com/Yamato-Security/hayabusa/releases/download/v4.1.0/hayabusa-4.1.0-win-x64.zip",
    "command": ""
  },
  {
    "name": "Everything",
    "desc": "Instant filename search engine for Windows",
    "category": "Others",
    "type": "Link",
    "url": "https://www.voidtools.com/downloads/",
    "command": ""
  },
  {
    "name": "HxD",
    "desc": "Fast hex editor with disk and RAM editing",
    "category": "Others",
    "type": "Link",
    "url": "https://mh-nexus.de/en/hxd/",
    "command": ""
  },
  {
    "name": "bstrings",
    "desc": "Searches strings with regex + YARA",
    "category": "Zimmerman",
    "type": "Web",
    "url": "https://download.ericzimmermanstools.com/net/bstrings.zip",
    "command": ""
  },
  {
    "name": "JLECmd",
    "desc": "Parses Jump List files (CLI)",
    "category": "Zimmerman",
    "type": "Web",
    "url": "https://download.ericzimmermanstools.com/net/JLECmd.zip",
    "command": ""
  },
  {
    "name": "JumpListExplorer",
    "desc": "GUI explorer for Jump List artefacts",
    "category": "Zimmerman",
    "type": "Web",
    "url": "https://download.ericzimmermanstools.com/net/JumpListExplorer.zip",
    "command": ""
  },
  {
    "name": "MFTECmd",
    "desc": "Parses MFT, UsnJrnl, LogFile, Boot",
    "category": "Zimmerman",
    "type": "Web",
    "url": "https://download.ericzimmermanstools.com/net/MFTECmd.zip",
    "command": ""
  },
  {
    "name": "PECmd",
    "desc": "Parses Windows prefetch files (CLI)",
    "category": "Zimmerman",
    "type": "Web",
    "url": "https://download.ericzimmermanstools.com/net/PECmd.zip",
    "command": ""
  },
  {
    "name": "RecentFileCacheParser",
    "desc": "Parses RecentFileCache.bcf artefact",
    "category": "Zimmerman",
    "type": "Web",
    "url": "https://download.ericzimmermanstools.com/net/RecentFileCacheParser.zip",
    "command": ""
  },
  {
    "name": "RegistryExplorer",
    "desc": "GUI explorer for registry hives",
    "category": "Zimmerman",
    "type": "Web",
    "url": "https://download.ericzimmermanstools.com/net/RegistryExplorer.zip",
    "command": ""
  },
  {
    "name": "ShellBagsExplorer",
    "desc": "GUI explorer for ShellBags artefacts",
    "category": "Zimmerman",
    "type": "Web",
    "url": "https://download.ericzimmermanstools.com/net/ShellBagsExplorer.zip",
    "command": ""
  },
  {
    "name": "SrumECmd",
    "desc": "Parses SRUM database for usage data",
    "category": "Zimmerman",
    "type": "Web",
    "url": "https://download.ericzimmermanstools.com/net/SrumECmd.zip",
    "command": ""
  },
  {
    "name": "TimelineExplorer",
    "desc": "GUI viewer for CSV timeline output",
    "category": "Zimmerman",
    "type": "Web",
    "url": "https://download.ericzimmermanstools.com/net/TimelineExplorer.zip",
    "command": ""
  },
  {
    "name": "FullEventLogView",
    "desc": "Views all Windows event log entries",
    "category": "NirSoft",
    "type": "Web",
    "url": "https://www.nirsoft.net/utils/fulleventlogview.zip",
    "command": ""
  },
  {
    "name": "NetworkUsageView",
    "desc": "Shows network usage per process",
    "category": "NirSoft",
    "type": "Web",
    "url": "https://www.nirsoft.net/utils/networkusageview.zip",
    "command": ""
  },
  {
    "name": "BrowserDownloadsView",
    "desc": "Lists all browser download history",
    "category": "NirSoft",
    "type": "Web",
    "url": "https://www.nirsoft.net/utils/browserdownloadsview.zip",
    "command": ""
  }
]
'@
    $raw = @(ConvertFrom-Json -InputObject $catalogueJson)
    $script:ModuleCatalogue = @($raw | ForEach-Object {
        $status = 'External · unverified'
        if ($_.name -in @('Collector','IHateScreensharing','Spokwn-Collect','AltDetector','KernelLiveDumpTool','MarsPixelDumpAnalyzer','Velociraptor','HxD')) { $status = 'Restricted review · reference only' }
        $n = [string]$_.name
        $d = [string]$_.desc
        $creator = [string]$_.category
        $haystack = ($n + ' ' + $d).ToLowerInvariant()
        $group = 'Miscellaneous'
        if ($creator -eq 'Tonynoh' -or $n -in @('AltDetector','DoomsdayFinder')) { $group = 'Client Checks' }
        elseif ($haystack -match 'macro|clicker|autoclick|aim assist|aimbot|movement check|reach check') {
            if ($haystack -match 'macro') { $group = 'Macro Checks' }
            elseif ($haystack -match 'clicker|autoclick') { $group = 'Clicker Checks' }
            elseif ($haystack -match 'aim assist|aimbot') { $group = 'Aim Checks' }
            else { $group = 'Movement Checks' }
        }
        elseif ($haystack -match 'minecraft|modrinth|fabric|forge|jar|mod file|mod loader') { $group = 'Mod Checks' }
        elseif ($creator -in @('Orbdiff','Spokwn','Zimmerman','NirSoft') -or $haystack -match 'prefetch|amcache|bam|usn journal|registry|event log|jump list|shellbag|srum|ntfs|scheduled task|service|browser download|computer activity|windows') { $group = 'Windows Checks' }
        elseif ($n -in @('Collector','Spokwn-Collect','IHateScreensharing','Espouken Tool','VigilsTaskParser','MarsPixelDumpAnalyzer','Storm Fuser Finder')) { $group = 'SS Tools' }
        elseif ($haystack -match 'java|jvm|dps memory|injection') { $group = 'Minecraft Checks' }
        [pscustomobject]@{
            ToolGroup = $group
            Creator = $creator
            Module = $n
            Description = $d
            Type = [string]$_.type
            Status = $status
            Source = [string]$_.url
        }
    } | Sort-Object ToolGroup,Module)
    $creators = @('All creators') + @($script:ModuleCatalogue | Select-Object -ExpandProperty Creator -Unique | Sort-Object)
    $script:CreatorFilter.ItemsSource = $creators
    if (-not $script:CreatorFilter.SelectedItem) { $script:CreatorFilter.SelectedIndex = 0 }
    $script:ModuleFilterPanel.Visibility = 'Visible'
    $script:ResultsGrid.AutoGenerateColumns = $true
    Apply-ModuleFilter
    Write-Log ("Loaded {0} catalogue entries, grouped by creator. External references are not executed. External references are not executed." -f $script:ModuleCatalogue.Count)
    Set-Status 'Catalogue loaded'
}

function Set-Page([string]$Page) {
    $script:CurrentPage=$Page
    $script:HeaderTitle.Text=$Page
    switch ($Page) {
      'Dashboard' { $script:SelectedToolGroup='All Tools'; $script:PageTitle.Text='AppleSS Control Center'; $script:PageDescription.Text='Choose a tool category or run one of the built-in local scanners.'; $script:PrimaryAction.Content='Scan Java Runtime'; $script:SecondaryAction.Content='Run Windows Audit' }
      'Minecraft Mods' { $script:PageTitle.Text='Minecraft Mod Analyzer'; $script:PageDescription.Text='Inspect JAR names, class paths and embedded strings without launching or modifying mods.'; $script:PrimaryAction.Content='Analyze Mods Folder'; $script:SecondaryAction.Content='Choose Mods Folder' }
      'Prefetch Viewer' { $script:PageTitle.Text='Prefetch Viewer'; $script:PageDescription.Text='List .pf file metadata. This is a basic inventory, not a full PrefetchView++ parser.'; $script:PrimaryAction.Content='Inventory Prefetch'; $script:SecondaryAction.Content='Open Prefetch Folder' }
      'Windows Audit' { $script:PageTitle.Text='Windows Read-only Audit'; $script:PageDescription.Text='Review selected policy, hosts-file, Prefetch and event-log indicators. Nothing is repaired or changed.'; $script:PrimaryAction.Content='Run Read-only Audit'; $script:SecondaryAction.Content='Inventory Prefetch' }
      'Macro Profiles' { $script:PageTitle.Text='Peripheral Macro Profile Review'; $script:PageDescription.Text='One-time scan of Logitech, Razer, SteelSeries and Corsair profile files. Findings need human review.'; $script:PrimaryAction.Content='Scan Macro Profiles'; $script:SecondaryAction.Content='Choose Folder' }
      'Java Runtime' { $script:PageTitle.Text='Java Runtime Inventory'; $script:PageDescription.Text='Show Java process name, PID and start time only. No command lines, access tokens or process memory are read.'; $script:PrimaryAction.Content='Refresh Java Processes'; $script:SecondaryAction.Content='Clear Results' }
      'Module Library' { $script:SelectedToolGroup='All Tools'; $script:SelectedCreator='All creators'; $script:PageTitle.Text='All Tools Catalogue'; $script:PageDescription.Text='Browse the complete catalogue, grouped by creator, with original tool names and source links retained.'; $script:PrimaryAction.Content='Refresh Catalogue'; $script:SecondaryAction.Content='Open Selected Source'; Show-ModuleLibrary }
      'Tool Category' { $group=[string]$script:SelectedCreator; $script:HeaderTitle.Text=$group; $script:PageTitle.Text=$group; $script:PageDescription.Text='Tools by this creator. Original tool names, descriptions and source links are retained.'; $script:PrimaryAction.Content='Refresh Catalogue'; $script:SecondaryAction.Content='Open Selected Source'; Show-ModuleLibrary }
      'Evidence & Reports' { $script:PageTitle.Text='Evidence & Reports'; $script:PageDescription.Text='Export the current result table to CSV. Reports stay on this PC unless you choose to share them.'; $script:PrimaryAction.Content='Export CSV'; $script:SecondaryAction.Content='Clear Results' }
    }
    if ($Page -notin @('Module Library','Tool Category')) { $script:ModuleFilterPanel.Visibility = 'Collapsed' }
    Set-Status 'Ready'
}

function Open-CreatorGroup([string]$Creator) {
    $script:SelectedToolGroup = 'All Tools'
    $script:SelectedCreator = $Creator
    if ($script:CreatorFilter) { $script:CreatorFilter.SelectedItem = 'All creators' }
    Set-Page 'Tool Category'
}

$script:NavDashboard.Add_Click({ Set-Page 'Dashboard' })
$script:NavMinecraft.Add_Click({ Set-Page 'Minecraft Mods' })
$script:NavPrefetch.Add_Click({ Set-Page 'Prefetch Viewer' })
$script:NavWindows.Add_Click({ Set-Page 'Windows Audit' })
$script:NavMacros.Add_Click({ Set-Page 'Macro Profiles' })
$script:NavJava.Add_Click({ Set-Page 'Java Runtime' })
$script:NavModules.Add_Click({ Set-Page 'Module Library' })
$script:NavEvidence.Add_Click({ Set-Page 'Evidence & Reports' })
$script:NavCreatorOrbdiff.Add_Click({ Open-CreatorGroup 'Orbdiff' })
$script:NavCreatorSpokwn.Add_Click({ Open-CreatorGroup 'Spokwn' })
$script:NavCreatorTonynoh.Add_Click({ Open-CreatorGroup 'Tonynoh' })
$script:NavCreatorPraiselily.Add_Click({ Open-CreatorGroup 'Praiselily' })
$script:NavCreatorZimmerman.Add_Click({ Open-CreatorGroup 'Zimmerman' })
$script:NavCreatorNirSoft.Add_Click({ Open-CreatorGroup 'NirSoft' })
$script:NavCreatorOthers.Add_Click({ Open-CreatorGroup 'Others' })

$script:PrimaryAction.Add_Click({
    switch ($script:CurrentPage) {
      'Dashboard' { Scan-JavaRuntime }
      'Minecraft Mods' { Scan-Mods }
      'Prefetch Viewer' { Scan-Prefetch }
      'Windows Audit' { Scan-WindowsAudit }
      'Macro Profiles' { Scan-MacroProfiles }
      'Java Runtime' { Scan-JavaRuntime }
      'Module Library' { Show-ModuleLibrary }
      'Tool Category' { Show-ModuleLibrary }
      'Evidence & Reports' { Export-Report }
    }
})
$script:SecondaryAction.Add_Click({
    switch ($script:CurrentPage) {
      'Dashboard' { Scan-WindowsAudit }
      'Minecraft Mods' { $p=Choose-Folder $script:DefaultModsPath; if ($p) { $script:CustomModsPath=$p; Write-Log "Mods folder set to $p" } }
      'Prefetch Viewer' { if (Test-Path $script:DefaultPrefetchPath) { Start-Process explorer.exe -ArgumentList "`"$script:DefaultPrefetchPath`"" } }
      'Windows Audit' { Scan-Prefetch }
      'Macro Profiles' { $p=Choose-Folder $env:APPDATA; if ($p) { $script:CustomMacroPath=$p; Write-Log "Macro profile folder set to $p" } }
      'Java Runtime' { Clear-Results }
      'Module Library' { $sel=$script:ResultsGrid.SelectedItem; if ($sel -and $sel.Source -match '^https://') { Start-Process $sel.Source; Write-Log "Opened source page for $($sel.Module)." } else { [System.Windows.MessageBox]::Show('Select a module with a web source first.','AppleSS') | Out-Null } }
      'Tool Category' { $sel=$script:ResultsGrid.SelectedItem; if ($sel -and $sel.Source -match '^https://') { Start-Process $sel.Source; Write-Log "Opened source page for $($sel.Module)." } else { [System.Windows.MessageBox]::Show('Select a module with a web source first.','AppleSS') | Out-Null } }
      'Evidence & Reports' { Clear-Results }
    }
})
$script:ExportAction.Add_Click({ Export-Report })
$script:ClearAction.Add_Click({ Clear-Results })

$script:ModuleSearch.Add_TextChanged({ Apply-ModuleFilter })
$script:CreatorFilter.Add_SelectionChanged({ if ($script:CurrentPage -in @('Module Library','Tool Category')) { Apply-ModuleFilter } })
$script:ResultsGrid.Add_MouseDoubleClick({
    if ($script:CurrentPage -in @('Module Library','Tool Category')) {
        $sel=$script:ResultsGrid.SelectedItem
        if ($sel -and $sel.Source -match '^https://') { Start-Process $sel.Source; Write-Log "Opened source page for $($sel.Module)." }
    }
})

Write-Log 'AppleSS initialized. Local-only mode enabled. Tool catalogue is grouped by function with creator credits.'
Write-Log 'No network requests, token collection, external executable launch, or system modifications are performed.'
Set-Page 'Dashboard'
[void]$window.ShowDialog()
