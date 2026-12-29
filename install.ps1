# MT-notify installer (ASCII-only source on purpose).
# Usage:  powershell -NoProfile -ExecutionPolicy Bypass -File install.ps1 [-SkillsDir <dir>]
# -SkillsDir defaults to $env:DSH_HOME\skills when DSH_HOME is set.
param(
  [string]$SkillsDir = ''
)
$ErrorActionPreference = 'Stop'

if (-not $SkillsDir) {
  if ($env:DSH_HOME) { $SkillsDir = Join-Path $env:DSH_HOME 'skills' }
}
if (-not $SkillsDir) {
  Write-Host 'No -SkillsDir given and DSH_HOME is not set.'
  Write-Host 'Re-run with:  -SkillsDir "<your dsh home>\skills"'
  exit 1
}

$src = $PSScriptRoot
$dst = Join-Path $SkillsDir 'MT-notify'
New-Item -ItemType Directory -Force -Path $dst | Out-Null
foreach ($f in 'dsh_toast.ps1','launch_toast.vbs','SKILL.md') {
  Copy-Item -Force -LiteralPath (Join-Path $src $f) -Destination (Join-Path $dst $f)
}
Write-Host "Installed skill files to: $dst"

# --- 1. Start Menu shortcut (wscript launcher, fully hidden window) ---
$lnkPath = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\DSH Notify.lnk'
$wsh = New-Object -ComObject WScript.Shell
$lnk = $wsh.CreateShortcut($lnkPath)
$lnk.TargetPath = "$env:SystemRoot\System32\wscript.exe"
$lnk.Arguments  = '"' + (Join-Path $dst 'launch_toast.vbs') + '"'
$lnk.WorkingDirectory = $dst
$lnk.Save()
Write-Host "Shortcut created: $lnkPath"

# --- 2. Put AppUserModelID "DSH Notify" on the shortcut (required for toasts) ---
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace MTNotify {
  [StructLayout(LayoutKind.Sequential)]
  public struct PropertyKey { public Guid fmtid; public int pid;
    public PropertyKey(Guid g, int p) { fmtid = g; pid = p; } }
  [StructLayout(LayoutKind.Explicit, Size = 24)]
  public struct PropVariant {
    [FieldOffset(0)] public ushort vt;
    [FieldOffset(8)] public IntPtr pointerValue;
    public static PropVariant FromString(string s) {
      PropVariant pv = new PropVariant();
      pv.vt = 31; // VT_LPWSTR
      pv.pointerValue = Marshal.StringToCoTaskMemUni(s);
      return pv; }
    public void Clear() {
      if (vt == 31 && pointerValue != IntPtr.Zero) {
        Marshal.FreeCoTaskMem(pointerValue);
        pointerValue = IntPtr.Zero;
        vt = 0; } } }
  [ComImport, Guid("886d8eeb-8cf2-4446-8d02-cdba1dbdcf99"),
   InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  public interface IPropertyStore {
    void GetCount(out int count);
    void GetAt(int prop, out PropertyKey key);
    void GetValue(ref PropertyKey key, out PropVariant value);
    void SetValue(ref PropertyKey key, ref PropVariant value);
    void Commit(); }
  public class Helper {
    public static void SetAppId(string lnkPath, string appId) {
      Type t = Type.GetTypeFromCLSID(new Guid("00021401-0000-0000-C000-000000000046"));
      object link = Activator.CreateInstance(t);
      System.Runtime.InteropServices.ComTypes.IPersistFile pf =
        (System.Runtime.InteropServices.ComTypes.IPersistFile)link;
      pf.Load(lnkPath, 2); // STGM_READWRITE - read-only load makes Save fail with STG_E_ACCESSDENIED
      IPropertyStore ps = (IPropertyStore)link;
      // PKEY_AppUserModel_ID {9F4C2855-9F98-11D0-A51D-00A0C9061BF7}, pid 5
      PropertyKey key = new PropertyKey(new Guid("9F4C2855-9F98-11D0-A51D-00A0C9061BF7"), 5);
      PropVariant pv = PropVariant.FromString(appId);
      try {
        ps.SetValue(ref key, ref pv);
        ps.Commit();
        pf.Save(lnkPath, false);
      } finally {
        pv.Clear();
      }
    } }
}
'@
[MTNotify.Helper]::SetAppId($lnkPath, 'DSH Notify')
Write-Host 'AppUserModelID "DSH Notify" written to shortcut.'

# --- 3. Test toast ---
$msgFile = Join-Path $dst 'msg.txt'
$lines = @('MT-notify installed','Toast test OK - notifications are ready.')
[System.IO.File]::WriteAllLines($msgFile, $lines, (New-Object System.Text.UTF8Encoding $false))
Start-Process $lnkPath
Write-Host 'Test toast fired (bottom-right). Done.'
