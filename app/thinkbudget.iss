; Installer for the thinking-budget builds: upstream's ollama.iss, unchanged,
; plus MLX fetched at install time.
;
; MLX cannot ride inside the installer. Upstream leaves it out too
; (ollama.iss excludes mlx_* and ships it as ollama-windows-amd64-mlx.zip),
; and it does not fit: measured at v0.40.24, everything else compresses to
; 1,554 MiB and MLX takes it to 2,305 MiB, over GitHub's 2,048 MiB per asset.
; Leaving it out the way upstream does would make every update REMOVE it,
; because ollama.iss deletes {app}\lib\ollama before installing. So after the
; files are in place this downloads the release's own MLX zip, checks it
; against the sha256 compiled in below, and unpacks it into {app}. A failed
; download leaves a working install without MLX and says why in the setup log.
;
; Built by .github/workflows/thinkbudget-release.yaml (windows-installer):
;   PKG_VERSION  numeric version, e.g. 0.40.24 or 0.40.17.1 for a respin
;   MLX_URL      the release's ollama-windows-amd64-mlx.zip
;   MLX_SHA256   its sha256
; Kept as a separate file so an upstream sync never conflicts on ollama.iss.

#define MlxUrl GetEnv("MLX_URL")
#define MlxSha256 GetEnv("MLX_SHA256")
#if MlxUrl == "" || MlxSha256 == ""
  #error MLX_URL and MLX_SHA256 must be set
#endif

; ollama.tb.iss is ollama.iss with the fork's identity in place of stock
; Ollama's: the AppId that scripts/thinkbudget-install.ps1 claims, publisher
; mann1x, the fork's URLs. The release job writes it just before compiling and
; fails unless each of those lines matched exactly once. Inno Setup refuses a
; [Setup] directive given twice, so the identity cannot be overridden here.
; Why it matters: the Microsoft Store, through winget, correlates an install
; by its Add/Remove Programs DisplayName and Publisher and replaced this series
; with stock Ollama once (2026-09-17). The install folder stays
; {localappdata}\Programs\Ollama. The job's smoke test checks the registry.
; Not set by ollama.iss, so it can be set here. Before the include: ollama.iss
; ends inside its [Code] section, where a ";" line is Pascal, not a comment.
[Setup]
UninstallDisplayName=Ollama think-budget

#include "ollama.tb.iss"

[Code]
const
  StockArpKey = 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{44E83376-CE68-45EB-8FC1-393500EB558C}_is1';

// A stock entry for this same folder is the one the Store matches. Back it up
// and remove it, as thinkbudget-install.ps1 does; one for another folder is
// another install and is left alone.
procedure RetireStockIdentity();
var
  Location, Backup: String;
  ResultCode: Integer;
begin
  if not RegQueryStringValue(HKCU, StockArpKey, 'InstallLocation', Location) then
    exit;
  if CompareText(RemoveBackslashUnlessRoot(Location), RemoveBackslashUnlessRoot(ExpandConstant('{app}'))) <> 0 then begin
    Log('stock ARP entry is for ' + Location + '; left alone');
    exit;
  end;
  ForceDirectories(ExpandConstant('{localappdata}\Ollama'));
  Backup := ExpandConstant('{localappdata}\Ollama\ollama-arp-stock-') + GetDateTimeString('yyyymmdd-hhnnss', #0, #0) + '.reg';
  if not Exec('reg.exe', 'export "HKCU\' + StockArpKey + '" "' + Backup + '" /y', '', SW_HIDE, ewWaitUntilTerminated, ResultCode) or (ResultCode <> 0) or not FileExists(Backup) then begin
    Log('could not back up the stock ARP entry; left in place');
    exit;
  end;
  if RegDeleteKeyIncludingSubkeys(HKCU, StockArpKey) then
    Log('stock ARP entry backed up to ' + Backup + ' and removed')
  else
    Log('could not remove the stock ARP entry');
end;

procedure InstallMLX();
var
  Zip, Dest, Params: String;
  ResultCode: Integer;
begin
  Dest := ExpandConstant('{app}');
  Log('MLX: downloading {#MlxUrl}');
  try
    DownloadTemporaryFile('{#MlxUrl}', 'ollama-windows-amd64-mlx.zip', '{#MlxSha256}', nil);
  except
    Log('MLX: not installed, the download failed: ' + GetExceptionMessage);
    exit;
  end;
  Zip := ExpandConstant('{tmp}\ollama-windows-amd64-mlx.zip');
  // tar.exe (bsdtar, in Windows since 1803) unpacks a zip far faster than
  // Expand-Archive; the latter is the fallback for older builds. The zip's
  // root is lib\ollama\..., so it unpacks straight into {app}.
  Params := '-NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference=''Stop''; ' +
    '$z=''' + Zip + '''; $d=''' + Dest + '''; ' +
    'if (Get-Command tar.exe -ErrorAction SilentlyContinue) { tar.exe -xf $z -C $d; exit $LASTEXITCODE } ' +
    'else { Expand-Archive -LiteralPath $z -DestinationPath $d -Force }"';
  if not Exec('powershell.exe', Params, '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
    Log('MLX: not installed, could not start powershell')
  else if ResultCode <> 0 then
    Log(Format('MLX: not installed, unpacking failed with exit code %d', [ResultCode]))
  else if not DirExists(Dest + '\lib\ollama\mlx_cuda_v13') then
    Log('MLX: unpacked, but lib\ollama\mlx_cuda_v13 is missing')
  else
    Log('MLX: installed into ' + Dest + '\lib\ollama');
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then begin
    RetireStockIdentity();
    InstallMLX();
  end;
end;
