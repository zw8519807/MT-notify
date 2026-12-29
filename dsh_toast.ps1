param(
  [string]$Title = 'DSH Task Reminder',
  [string]$Message = ''
)
# ASCII-ONLY on purpose: PowerShell 5.1 reads BOM-less ps1 as ANSI(GBK) and
# mojibake can swallow newlines and break code. Keep this file pure ASCII.
# Toast must be shown by a process with an AppUserModelID, so this script is
# always launched via Start Menu shortcut "DSH Notify.lnk" (the AppID lives
# on the shortcut). Running it directly fails with "no package identity".
# Custom text: write msg.txt next to this script (line 1 = title, rest =
# body), then launch the shortcut. The script adopts the file content and
# deletes it. msg.txt must be UTF-8; it is read with -Encoding UTF8.
$msgFile = Join-Path $PSScriptRoot 'msg.txt'
if (Test-Path -LiteralPath $msgFile) {
  $raw = @(Get-Content -LiteralPath $msgFile -Encoding UTF8)
  if ($raw.Count -ge 1 -and $raw[0]) { $Title = [string]$raw[0] }
  if ($raw.Count -ge 2) { $Message = ($raw[1..($raw.Count-1)] -join ' ') }
  Remove-Item -LiteralPath $msgFile -Force -ErrorAction SilentlyContinue
}
[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
$template = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02)
$texts = $template.GetElementsByTagName('text')
$texts.Item(0).AppendChild($template.CreateTextNode($Title)) | Out-Null
$texts.Item(1).AppendChild($template.CreateTextNode($Message)) | Out-Null
$toast = [Windows.UI.Notifications.ToastNotification]::new($template)
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier('DSH Notify').Show($toast)
Start-Sleep -Seconds 2
