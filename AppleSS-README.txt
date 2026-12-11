AppleSS v5 - creator-organized, local-first Minecraft / Windows forensic helper

INSTALL
1. Download AppleSS-v5.zip and extract it to a folder.
2. Double-click Install-AppleSS.cmd to copy AppleSS to %LOCALAPPDATA%\AppleSS and launch it.
3. Or double-click Start-AppleSS.cmd to run it from the extracted folder without installing.
4. Requires Windows 10/11, Windows PowerShell 5.1+, and WPF.

GUI / MODULE LIBRARY
- Clean dark red/charcoal desktop interface with sidebar navigation, status, results grid, and activity log.
- Module Library lists every supplied catalogue entry individually (one module per row), sorted alphabetically by creator and then module name.
- Search modules by creator, name, or description; filter by creator; open a selected module's source page in the browser using the button or double-click.
- Catalogue entries are references, not verified or bundled implementations. External executables and remote scripts are not automatically downloaded or run.

LOCAL MODULES
- Minecraft Mods: read-only JAR archive inspection; class-path and embedded-string indicators; SHA256 hash.
- Prefetch Viewer: basic .pf file inventory; not a full binary Prefetch parser.
- Windows Audit: read-only checks of selected Prefetch settings, policy values, hosts-file redirects, SysMain status, and recent log-clear events.
- Macro Profiles: one-time scan of selected peripheral-software profile files for macro-related fields; no background watcher.
- Java Runtime: process name, PID and start time only; does not read command lines or process memory.
- Evidence: export findings to CSV.

SAFETY / LIMITATIONS
- All scans are local and user-initiated. No results are uploaded.
- No Discord/Microsoft/Minecraft tokens, passwords, cookies, browser data, or clipboard contents are collected.
- No process-memory scanning, remote script execution, automatic external downloads, Defender exclusions, or system repairs.
- Catalogue entries that describe account enumeration, memory dumps, live agents, disk/RAM editing, Defender exclusions, or remote scripts are marked for restricted review and remain reference-only.
- A string match, policy setting, macro profile, or file timestamp is an indicator for review, not proof of cheating.
- Some earlier repository submissions were placeholders or executable-only; they are not represented as fully integrated scanners.

IMPORTANT
Do not run the uploaded CheesySSTool.ps1. Its obfuscated startup payload contained code that extracted Discord and Minecraft session tokens and sent them to a Discord webhook.
