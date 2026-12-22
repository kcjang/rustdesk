# Add the payload to the packer template as RCDATA "RDPKG". usage: inject.ps1 template.exe package.bin out.exe
param([string]$Template,[string]$Package,[string]$Out)
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
public static class Res {
  [DllImport("kernel32", CharSet=CharSet.Unicode, SetLastError=true)] public static extern IntPtr BeginUpdateResource(string f, bool del);
  [DllImport("kernel32", CharSet=CharSet.Unicode, SetLastError=true)] public static extern bool UpdateResource(IntPtr h, IntPtr type, string name, ushort lang, byte[] data, uint size);
  [DllImport("kernel32", SetLastError=true)] public static extern bool EndUpdateResource(IntPtr h, bool discard);
}
'@
Copy-Item -LiteralPath $Template -Destination $Out -Force
$b = [IO.File]::ReadAllBytes($Package)
$h = [Res]::BeginUpdateResource($Out, $false)
if ($h -eq [IntPtr]::Zero) { throw 'BeginUpdateResource failed' }
if (-not [Res]::UpdateResource($h, [IntPtr]10, 'RDPKG', 1033, $b, $b.Length)) { throw "UpdateResource failed $([Runtime.InteropServices.Marshal]::GetLastWin32Error())" }
if (-not [Res]::EndUpdateResource($h, $false)) { throw "EndUpdateResource failed $([Runtime.InteropServices.Marshal]::GetLastWin32Error())" }
"[OK] $Out $((Get-Item -LiteralPath $Out).Length) bytes"
