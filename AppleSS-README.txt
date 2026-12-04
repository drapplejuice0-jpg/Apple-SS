AppleSS v3 - local-first Minecraft / Windows forensic helper

INSTALL
1. Download AppleSS-v3.zip and extract it to a folder.
2. Double-click Install-AppleSS.cmd to copy AppleSS to %LOCALAPPDATA%\AppleSS and launch it.
3. Or double-click Start-AppleSS.cmd to run it from the extracted folder without installing.
4. The app opens as a Windows desktop GUI. It requires Windows PowerShell 5.1+ and WPF components available on Windows 10/11.

FEATURES
- Minecraft Mods: read-only JAR archive inspection; class-path and embedded-string indicators; SHA256 hash. The Modrinth profiles folder is selected by default when it exists; otherwise choose a mods folder. The scan searches the selected folder recursively.
- Prefetch Viewer: basic .pf file inventory (filename, size, last-write time, read-only flag); not a full binary Prefetch parser.
- Windows Audit: read-only checks of selected Prefetch settings, policy values, hosts-file redirects, SysMain status, and recent log-clear events.
- Macro Profiles: one-time scan of selected peripheral-software profile files for macro-related fields; no background watcher.
- Java Runtime: process name, PID and start time only; does not read command lines or process memory.
- Module Library: explains which submitted repositories are implemented, partial, or excluded.
- Evidence: export findings to CSV.

SAFETY / LIMITATIONS
- All scans are local and user-initiated. No results are uploaded.
- No Discord/Microsoft/Minecraft tokens, passwords, cookies, browser data, or clipboard contents are collected.
- No process memory scanning, remote script execution, automatic external downloads, or system repairs.
- A string match, policy setting, macro profile, or file timestamp is an indicator for review, not proof of cheating.
- MeowClientFucker, MeowDoomsdayFucker and MeowNovowareFucker are not bundled because their described memory scanners / binary-only components were not independently reviewed for safe integration.
- PrefetchView repository's current main.cpp is a hello-world placeholder; AppleSS therefore offers only a basic .pf inventory.
- MeowTools is a general CTF/programmer utility collection, not a Minecraft scanner.

IMPORTANT
Do not run the uploaded CheesySSTool.ps1. Its obfuscated startup payload contains code that extracts Discord session tokens and a Minecraft access token and sends them to a Discord webhook.
