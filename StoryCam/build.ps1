$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
Set-Location $PSScriptRoot
$work = "..\.android-build"
$tools = "$work\android-15"
$platform = "$work\android-35\android.jar"
$jdk = 'D:\bin'
New-Item -ItemType Directory -Force "$work\classes" | Out-Null
& "$jdk\javac.exe" -encoding UTF-8 -source 8 -target 8 -bootclasspath "$platform;$tools\core-lambda-stubs.jar" -d "$work\classes" Main.java
& "$jdk\jar.exe" cf "$work\app.jar" -C "$work\classes" .
& "$jdk\java.exe" -cp "$tools\lib\d8.jar" com.android.tools.r8.D8 --min-api 26 --lib $platform --output $work "$work\app.jar"
& "$tools\aapt.exe" package -f -M AndroidManifest.xml -I $platform -A assets -F "$work\base.apk"
& "$jdk\jar.exe" uf "$work\base.apk" -C $work classes.dex
& "$tools\zipalign.exe" -f 4 "$work\base.apk" "$work\aligned.apk"
if (!(Test-Path "$work\demo.jks")) {
    & "$jdk\keytool.exe" -genkeypair -keystore "$work\demo.jks" -storepass android -alias demo -dname "CN=StoryCam Demo" -keyalg RSA -validity 3650
}
& "$jdk\java.exe" -jar "$tools\lib\apksigner.jar" sign --ks "$work\demo.jks" --ks-pass pass:android --v4-signing-enabled false --out ..\StoryCam.apk "$work\aligned.apk"
& "$jdk\java.exe" -jar "$tools\lib\apksigner.jar" verify --verbose ..\StoryCam.apk


