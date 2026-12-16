# Final project: registers the deep link  narxoz://store/product/<id>
# in AndroidManifest.xml (intent-filter) and Info.plist (URL scheme).
# Run from the Flutter project root. Safe to run twice.

$utf8 = New-Object System.Text.UTF8Encoding $false

# ---------------- Android ----------------
$manifest = "android\app\src\main\AndroidManifest.xml"
if (Test-Path $manifest) {
  $path = (Resolve-Path $manifest).Path
  $text = [System.IO.File]::ReadAllText($path)
  if ($text.Contains('android:scheme="narxoz"')) {
    Write-Host "Android: deep link already present, skipped."
  } else {
    $filter = @'
            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="narxoz" android:host="store" />
            </intent-filter>

'@
    $idx = $text.IndexOf("</activity>")
    if ($idx -ge 0) {
      $text = $text.Insert($idx, $filter)
      [System.IO.File]::WriteAllText($path, $text, $utf8)
      Write-Host "Android: deep link intent-filter added."
    } else {
      Write-Host "Android: </activity> not found, add the intent-filter by hand."
    }
  }
} else {
  Write-Host "Android: $manifest not found (run from the project root)."
}

# ---------------- iOS ----------------
$plist = "ios\Runner\Info.plist"
if (Test-Path $plist) {
  $path = (Resolve-Path $plist).Path
  $text = [System.IO.File]::ReadAllText($path)
  if ($text.Contains("<string>narxoz</string>")) {
    Write-Host "iOS: URL scheme already present, skipped."
  } else {
    $keys = @'
	<key>CFBundleURLTypes</key>
	<array>
		<dict>
			<key>CFBundleURLName</key>
			<string>kz.narxoz.solestore</string>
			<key>CFBundleURLSchemes</key>
			<array>
				<string>narxoz</string>
			</array>
		</dict>
	</array>

'@
    $idx = $text.LastIndexOf("</dict>")
    if ($idx -ge 0) {
      $text = $text.Insert($idx, $keys)
      [System.IO.File]::WriteAllText($path, $text, $utf8)
      Write-Host "iOS: URL scheme added."
    } else {
      Write-Host "iOS: </dict> not found, add the keys by hand."
    }
  }
} else {
  Write-Host "iOS: $plist not found."
}
