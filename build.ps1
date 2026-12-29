# Builds the Windows app and the command line version into build\.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$env:PATH = "$env:LOCALAPPDATA\Programs\Blood\bin;$env:LOCALAPPDATA\Programs\LLVM\bin;$env:PATH"

# Link the Visual C++ runtime in, so that the programs run on a PC without it. The linker takes the first
# vcruntime.lib it finds, so put the static library first under that name.
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$static = if (Test-Path $vswhere) { & $vswhere -products * -latest -find 'VC\Tools\MSVC\*\lib\x64\libvcruntime.lib' | Select-Object -Last 1 }
if ($static) {
    New-Item -ItemType Directory -Force build\vcrt | Out-Null
    Copy-Item $static build\vcrt\vcruntime.lib
    $env:LINK = "/libpath:`"$PSScriptRoot\build\vcrt`""
} else { Write-Warning 'libvcruntime.lib not found: the programs will need the Visual C++ Redistributable.' }

blood build globin.main.main --release -o build/globin.exe
if ($LASTEXITCODE) { exit $LASTEXITCODE }
blood build globin.cli.main --release -o build/globin-cli.exe
if ($LASTEXITCODE) { exit $LASTEXITCODE }

# Put the icon into globin.exe. Blood has no way to add resources.
Add-Type -Namespace Globin -Name Res -MemberDefinition @'
[DllImport("kernel32", CharSet = CharSet.Unicode, SetLastError = true)] public static extern IntPtr BeginUpdateResourceW(string file, bool clear);
[DllImport("kernel32", SetLastError = true)] public static extern bool UpdateResourceW(IntPtr h, IntPtr type, IntPtr name, ushort lang, byte[] data, uint len);
[DllImport("kernel32", SetLastError = true)] public static extern bool EndUpdateResourceW(IntPtr h, bool discard);
'@
$file = Join-Path $PSScriptRoot 'build\globin.exe'
$ico = [IO.File]::ReadAllBytes((Join-Path $PSScriptRoot 'assets\globin.ico'))
$count = [BitConverter]::ToUInt16($ico, 4)
$h = [Globin.Res]::BeginUpdateResourceW($file, $false)
if ($h -eq [IntPtr]::Zero) { throw 'cannot open globin.exe to add the icon' }
# An .ico file lists its images by file offset; in a program each is a resource listed by number.
$group = [Collections.Generic.List[byte]]::new([byte[]]$ico[0..5])
for ($i = 0; $i -lt $count; $i++) {
    $at = 6 + 16 * $i
    $len = [BitConverter]::ToUInt32($ico, $at + 8)
    $from = [BitConverter]::ToUInt32($ico, $at + 12)
    $group.AddRange([byte[]]$ico[$at..($at + 11)])
    $group.AddRange([BitConverter]::GetBytes([uint16]($i + 1)))
    if (-not [Globin.Res]::UpdateResourceW($h, 3, $i + 1, 1033, [byte[]]$ico[$from..($from + $len - 1)], $len)) { throw 'cannot add an icon image' }
}
if (-not [Globin.Res]::UpdateResourceW($h, 14, 1, 1033, $group.ToArray(), $group.Count)) { throw 'cannot add the icon' }
if (-not [Globin.Res]::EndUpdateResourceW($h, $false)) { throw 'cannot save the icon' }

# Mark globin.exe as a window program, so that Windows does not open a console next to it.
$b = [IO.File]::ReadAllBytes($file)
$pe = [BitConverter]::ToInt32($b, 0x3C)
if ([BitConverter]::ToUInt32($b, $pe) -ne 0x4550) { throw 'globin.exe is not a Windows program' }
$b[$pe + 0x5C] = 2
[IO.File]::WriteAllBytes($file, $b)
'built build\globin.exe and build\globin-cli.exe'
