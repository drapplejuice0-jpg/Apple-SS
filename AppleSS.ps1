# AppleSS v3 - local, read-only Minecraft / Windows forensic helper
# Windows PowerShell 5.1+; no remote code execution, no credential collection, no process-memory reads.

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Xaml
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$script:Findings = New-Object System.Collections.Generic.List[object]
$script:CurrentPage = 'Dashboard'
$script:CustomModsPath = ''
$script:CustomMacroPath = ''
$script:ModrinthProfilesPath = Join-Path $env:APPDATA 'ModrinthApp\profiles'
$script:DefaultModsPath = if (Test-Path -LiteralPath $script:ModrinthProfilesPath) { $script:ModrinthProfilesPath } else { Join-Path $env:APPDATA '.minecraft\mods' }
$script:DefaultPrefetchPath = Join-Path $env:WINDIR 'Prefetch'

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="AppleSS | Minecraft Forensics" Height="820" Width="1280" MinHeight="700" MinWidth="1050"
        WindowStartupLocation="CenterScreen" Background="#0B0B0F" Foreground="#F3F4F6" FontFamily="Segoe UI">
  <Window.Resources>
    <Style TargetType="Button">
      <Setter Property="Background" Value="#24242C"/><Setter Property="Foreground" Value="#F3F4F6"/>
      <Setter Property="BorderBrush" Value="#454550"/><Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="13,9"/><Setter Property="Margin" Value="0,0,8,0"/>
      <Setter Property="FontSize" Value="13"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="7" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="#3B2025"/><Setter Property="BorderBrush" Value="#E34B58"/></Trigger><Trigger Property="IsPressed" Value="True"><Setter Property="Background" Value="#641F2A"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="DataGrid"><Setter Property="Background" Value="#111117"/><Setter Property="Foreground" Value="#E7E7EC"/><Setter Property="BorderBrush" Value="#34343D"/><Setter Property="RowBackground" Value="#15151C"/><Setter Property="AlternatingRowBackground" Value="#1A1A22"/><Setter Property="GridLinesVisibility" Value="Horizontal"/><Setter Property="HorizontalGridLinesBrush" Value="#30303A"/><Setter Property="VerticalGridLinesBrush" Value="#30303A"/><Setter Property="HeadersVisibility" Value="Column"/><Setter Property="CanUserAddRows" Value="False"/><Setter Property="IsReadOnly" Value="True"/><Setter Property="AutoGenerateColumns" Value="True"/><Setter Property="RowHeaderWidth" Value="0"/></Style>
  </Window.Resources>
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="224"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <Grid.RowDefinitions><RowDefinition Height="72"/><RowDefinition Height="*"/></Grid.RowDefinitions>
    <Border Grid.Column="0" Grid.RowSpan="2" Background="#111116" BorderBrush="#292932" BorderThickness="0,0,1,0">
      <DockPanel LastChildFill="True">
        <StackPanel DockPanel.Dock="Top" Margin="18,22,18,24">
          <TextBlock Text="AppleSS" FontSize="27" FontWeight="Bold" Foreground="#FF5664"/>
          <TextBlock Text="MINECRAFT FORENSICS" FontSize="10" Foreground="#8E8E9A" Margin="1,3,0,0"/>
        </StackPanel>
        <StackPanel Margin="12,0,12,16">
          <TextBlock Text="WORKSPACE" Foreground="#777783" FontSize="10" FontWeight="Bold" Margin="10,0,0,10"/>
          <Button x:Name="NavDashboard" Content="◈   Dashboard" HorizontalContentAlignment="Left" Margin="0,0,0,6"/>
          <Button x:Name="NavMinecraft" Content="▣   Minecraft Mods" HorizontalContentAlignment="Left" Margin="0,0,0,6"/>
          <Button x:Name="NavPrefetch" Content="▤   Prefetch Viewer" HorizontalContentAlignment="Left" Margin="0,0,0,6"/>
          <Button x:Name="NavWindows" Content="⌘   Windows Audit" HorizontalContentAlignment="Left" Margin="0,0,0,6"/>
          <Button x:Name="NavMacros" Content="⌁   Macro Profiles" HorizontalContentAlignment="Left" Margin="0,0,0,6"/>
          <Button x:Name="NavJava" Content="☕   Java Runtime" HorizontalContentAlignment="Left" Margin="0,0,0,6"/>
          <Button x:Name="NavModules" Content="▦   Module Library" HorizontalContentAlignment="Left" Margin="0,0,0,6"/>
          <Button x:Name="NavEvidence" Content="▧   Evidence & Reports" HorizontalContentAlignment="Left" Margin="0,0,0,6"/>
          <Border Background="#1B1B22" CornerRadius="8" Padding="10" Margin="2,22,2,0">
            <StackPanel><TextBlock Text="LOCAL-FIRST" Foreground="#FF6671" FontWeight="Bold" FontSize="11"/><TextBlock Text="Read-only checks. No token collection, uploads, or hidden downloads." Foreground="#A4A4AE" FontSize="11" TextWrapping="Wrap" Margin="0,5,0,0"/></StackPanel>
          </Border>
        </StackPanel>
      </DockPanel>
    </Border>
    <Border Grid.Column="1" Grid.Row="0" Background="#101016" BorderBrush="#292932" BorderThickness="0,0,0,1" Padding="22,12">
      <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
        <StackPanel VerticalAlignment="Center"><TextBlock x:Name="HeaderTitle" Text="Dashboard" FontSize="20" FontWeight="SemiBold"/><TextBlock Text="Local forensic workspace · Windows" Foreground="#858591" FontSize="11" Margin="0,3,0,0"/></StackPanel>
        <Border Grid.Column="1" Background="#17251E" BorderBrush="#315B40" BorderThickness="1" CornerRadius="20" Padding="12,6" VerticalAlignment="Center"><TextBlock Text="●  LOCAL MODE" Foreground="#7FE0A0" FontSize="10" FontWeight="Bold"/></Border>
      </Grid>
    </Border>
    <Grid Grid.Column="1" Grid.Row="1" Margin="22,18,22,18">
      <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="145"/></Grid.RowDefinitions>
      <StackPanel Grid.Row="0" Margin="0,0,0,14"><TextBlock x:Name="PageTitle" Text="Welcome back" FontSize="25" FontWeight="Bold"/><TextBlock x:Name="PageDescription" Text="Choose a module from the left to inspect local Minecraft and Windows artefacts." Foreground="#A1A1AC" FontSize="12" TextWrapping="Wrap" Margin="0,5,0,0"/></StackPanel>
      <Border Grid.Row="1" Background="#111117" BorderBrush="#30303A" BorderThickness="1" CornerRadius="10" Padding="12" Margin="0,0,0,12">
        <DockPanel LastChildFill="False"><StackPanel DockPanel.Dock="Left" Orientation="Horizontal"><Button x:Name="PrimaryAction" Content="Run scan" Background="#8E2634" BorderBrush="#D84B5B"/><Button x:Name="SecondaryAction" Content="Secondary action"/><Button x:Name="ExportAction" Content="Export CSV"/><Button x:Name="ClearAction" Content="Clear results"/></StackPanel><TextBlock x:Name="StatusText" DockPanel.Dock="Right" Text="READY" Foreground="#8FE0A8" VerticalAlignment="Center" FontWeight="Bold" FontSize="11"/></DockPanel>
      </Border>
      <Border Grid.Row="2" Background="#111117" BorderBrush="#30303A" BorderThickness="1" CornerRadius="10" Padding="8">
        <DataGrid x:Name="ResultsGrid" AutoGenerateColumns="True" IsReadOnly="True" CanUserSortColumns="True"/>
      </Border>
      <Border Grid.Row="3" Background="#111117" BorderBrush="#30303A" BorderThickness="1" CornerRadius="10" Padding="10" Margin="0,12,0,0">
        <DockPanel><TextBlock DockPanel.Dock="Top" Text="ACTIVITY LOG" Foreground="#FF6671" FontWeight="Bold" FontSize="10" Margin="2,0,0,7"/><TextBox x:Name="LogBox" Background="#0C0C11" Foreground="#BFC0C9" BorderThickness="0" FontFamily="Consolas" FontSize="11" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"/></DockPanel>
      </Border>
    </Grid>
  </Grid>
</Window>
'@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)
$names = 'HeaderTitle','PageTitle','PageDescription','PrimaryAction','SecondaryAction','ExportAction','ClearAction','StatusText','ResultsGrid','LogBox','NavDashboard','NavMinecraft','NavPrefetch','NavWindows','NavMacros','NavJava','NavModules','NavEvidence'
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
function Show-ModuleLibrary {
    $script:Findings.Clear()
    $rows=@(
      @('PrefetchView','PARTIAL','Basic .pf inventory is available. The repository main.cpp is currently a hello-world placeholder, not the advertised parser.'),
      @('MeowTools','EXCLUDED','General CTF/programmer utilities; not a Minecraft forensic scanner.'),
      @('MeowClientFucker','NOT INTEGRATED','README describes process-memory and DNS scanning, but the current Program.cs source is only a placeholder. No process-memory scanner is included.'),
      @('MeowDoomsdayFucker','NOT INTEGRATED','Repository exposes an executable-only, obfuscated scanner. AppleSS will not run an unreviewed binary.'),
      @('MeowResolver','PARTIAL','Read-only configuration checks are implemented in Windows Audit. No repair/removal actions are included.'),
      @('MeowModAnalyzer','SAFE EQUIVALENT','Local JAR inspection and string indicators are implemented. No external hash lookup APIs are contacted.'),
      @('MeowNovowareFucker','NOT INTEGRATED','Repository exposes an executable-only memory scanner and external JournalTrace launch. Not bundled.'),
      @('MacroDetector','SAFE EQUIVALENT','One-time local scan of selected profile files. No persistent file watcher or deletion monitoring.')
    )
    foreach ($r in $rows) { Add-Finding 'Module Library' 'INFO' $r[0] $r[1] $r[2] }
    Refresh-Grid; Write-Log 'Module review list loaded.'; Set-Status 'Reviewed'
}
function Set-Page([string]$Page) {
    $script:CurrentPage=$Page; $script:HeaderTitle.Text=$Page
    switch ($Page) {
      'Dashboard' { $script:PageTitle.Text='AppleSS Control Center'; $script:PageDescription.Text='Local-first Minecraft and Windows forensic checks. Select a scanner from the sidebar.'; $script:PrimaryAction.Content='Scan Java Runtime'; $script:SecondaryAction.Content='Run Windows Audit' }
      'Minecraft Mods' { $script:PageTitle.Text='Minecraft Mod Analyzer'; $script:PageDescription.Text='Inspect JAR names, class paths and embedded strings without launching or modifying mods.'; $script:PrimaryAction.Content='Analyze Mods Folder'; $script:SecondaryAction.Content='Choose Mods Folder' }
      'Prefetch Viewer' { $script:PageTitle.Text='Prefetch Viewer'; $script:PageDescription.Text='List .pf file metadata. This is a basic inventory, not a full PrefetchView++ parser.'; $script:PrimaryAction.Content='Inventory Prefetch'; $script:SecondaryAction.Content='Open Prefetch Folder' }
      'Windows Audit' { $script:PageTitle.Text='Windows Read-only Audit'; $script:PageDescription.Text='Review selected policy, hosts-file, Prefetch and event-log indicators. Nothing is repaired or changed.'; $script:PrimaryAction.Content='Run Read-only Audit'; $script:SecondaryAction.Content='Inventory Prefetch' }
      'Macro Profiles' { $script:PageTitle.Text='Peripheral Macro Profile Review'; $script:PageDescription.Text='One-time scan of Logitech, Razer, SteelSeries and Corsair profile files. Findings need human review.'; $script:PrimaryAction.Content='Scan Macro Profiles'; $script:SecondaryAction.Content='Choose Folder' }
      'Java Runtime' { $script:PageTitle.Text='Java Runtime Inventory'; $script:PageDescription.Text='Show Java process name, PID and start time only. No command lines, access tokens or process memory are read.'; $script:PrimaryAction.Content='Refresh Java Processes'; $script:SecondaryAction.Content='Clear Results' }
      'Module Library' { $script:PageTitle.Text='Module Library & Review'; $script:PageDescription.Text='See which submitted repositories have safe, working equivalents and which cannot be integrated.'; $script:PrimaryAction.Content='Review Module Status'; $script:SecondaryAction.Content='Export CSV' ; Show-ModuleLibrary }
      'Evidence & Reports' { $script:PageTitle.Text='Evidence & Reports'; $script:PageDescription.Text='Export the current result table to CSV. Reports stay on this PC unless you choose to share them.'; $script:PrimaryAction.Content='Export CSV'; $script:SecondaryAction.Content='Clear Results' }
    }
    Set-Status 'Ready'
}

$script:NavDashboard.Add_Click({ Set-Page 'Dashboard' })
$script:NavMinecraft.Add_Click({ Set-Page 'Minecraft Mods' })
$script:NavPrefetch.Add_Click({ Set-Page 'Prefetch Viewer' })
$script:NavWindows.Add_Click({ Set-Page 'Windows Audit' })
$script:NavMacros.Add_Click({ Set-Page 'Macro Profiles' })
$script:NavJava.Add_Click({ Set-Page 'Java Runtime' })
$script:NavModules.Add_Click({ Set-Page 'Module Library' })
$script:NavEvidence.Add_Click({ Set-Page 'Evidence & Reports' })
$script:PrimaryAction.Add_Click({
    switch ($script:CurrentPage) {
      'Dashboard' { Scan-JavaRuntime }
      'Minecraft Mods' { Scan-Mods }
      'Prefetch Viewer' { Scan-Prefetch }
      'Windows Audit' { Scan-WindowsAudit }
      'Macro Profiles' { Scan-MacroProfiles }
      'Java Runtime' { Scan-JavaRuntime }
      'Module Library' { Show-ModuleLibrary }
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
      'Module Library' { Export-Report }
      'Evidence & Reports' { Clear-Results }
    }
})
$script:ExportAction.Add_Click({ Export-Report })
$script:ClearAction.Add_Click({ Clear-Results })

Write-Log 'AppleSS initialized. Local-only mode enabled.'
Write-Log 'No network requests, token collection, external executable launch, or system modifications are performed.'
Set-Page 'Dashboard'
[void]$window.ShowDialog()
