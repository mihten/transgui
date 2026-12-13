function My-Download {
    param ([string]$Uri, [string]$OutFile)
    $webRequestParams = @{
        Uri = $Uri
        UserAgent = "Wget"
        MaximumRedirection = 10
        OutFile = $OutFile
    }
    if ( $PSVersionTable.PSVersion.Major -ge 7 )
    {
        $webRequestParams['MaximumRetryCount'] = 5;
    }
    Invoke-WebRequest @webRequestParams
}

# Target architecture: i386 (default, 32-bit) or x86_64 (64-bit), from $env:TRANSGUI_ARCH.
# x86_64 uses an i386-hosted FPC cross compiler (ppcrossx64) and the i386 Lazarus/lazbuild,
# called with lazbuild --cpu=x86_64 --os=win64.
$arch = $env:TRANSGUI_ARCH
if (-not $arch) { $arch = "i386" }
if ($arch -ne "i386" -and $arch -ne "x86_64") { throw "TRANSGUI_ARCH must be i386 or x86_64, got '$arch'" }

if ($arch -eq "x86_64") {
    $sdk_dir = "${HOME}\transgui_sdk64"
    $openssl_installer = "Win64OpenSSL_Light-3_5_10.exe"
    $openssl_dlls = "lib*-3-x64.dll"
    $lazbuild_target = @("--cpu=x86_64", "--os=win64")
} else {
    $sdk_dir = "${HOME}\transgui_sdk"
    $openssl_installer = "Win32OpenSSL_Light-3_5_10.exe"
    $openssl_dlls = "lib*-3.dll"
    $lazbuild_target = @()
}

$fpc322 = "${sdk_dir}\fpc-3.2.2"
$fpc324 = "${sdk_dir}\fpc-3.2.4-rc1"
$lazarus = "${sdk_dir}\lazarus"
$openssl = "${sdk_dir}\OpenSSL"

function FPC-Lazarus-Build-Install {
    mkdir "$sdk_dir"
    cd "$sdk_dir"

    My-Download -Uri "https://sourceforge.net/projects/freepascal/files/Win32/3.2.2/fpc-3.2.2.i386-win32.exe/download" -OutFile fpc-install.exe
    Start-Process -FilePath fpc-install.exe -Wait -ArgumentList "/sp-","/verysilent","/suppressmsgboxes","/norestart","/dir=${fpc322}"

    $env:Path = "${fpc322}\bin\i386-win32;" + $env:Path

    $fpc324_commit = '56baf314b5ebf4e5a44fe3e214914fa2e1b34adb'
    My-Download -Uri "https://gitlab.com/freepascal.org/fpc/source/-/archive/${fpc324_commit}/source-${fpc324_commit}.zip" -OutFile fpc-324-rc1.zip

    # we could use Expand-Archive but it takes an eternity and then some
    7z x fpc-324-rc1.zip

    cd "source-${fpc324_commit}"
    make all
    mkdir "$fpc324"
    make PREFIX=${fpc324} install

    if ($arch -eq "x86_64") {
        # i386-hosted cross compiler + RTL/packages for x86_64-win64, built with the new 3.2.4 ppc386
        $pp = "${fpc324}\bin\i386-win32\ppc386.exe"
        make clean all CPU_TARGET=x86_64 OS_TARGET=win64 PP=$pp
        make crossinstall CPU_TARGET=x86_64 OS_TARGET=win64 PP=$pp PREFIX=${fpc324} INSTALL_PREFIX=${fpc324}
        if (-not (Test-Path "${fpc324}\bin\i386-win32\ppcrossx64.exe")) { throw "ppcrossx64.exe was not installed" }
    }

    $env:Path = "${fpc324}\bin\i386-win32;" + $env:Path
    fpcmkcfg -d basepath=${fpc324} -o "${fpc324}\bin\i386-win32\fpc.cfg"

    cd "$sdk_dir"
    $lazarus_commit = 'cadda6230398688d6106fe37fb0673a9a2bf0cf3'
    My-Download -Uri "https://gitlab.com/dkk089/lazarus/-/archive/${lazarus_commit}/lazarus-${lazarus_commit}.zip" -OutFile lazarus-src.zip
    7z x lazarus-src.zip

    mv lazarus-${lazarus_commit} lazarus
    cd lazarus
    make bigide
    $env:Path = "${lazarus};" + $env:Path

    My-Download -Uri "https://slproweb.com/download/${openssl_installer}" -OutFile openssl-install.exe
    Start-Process -FilePath openssl-install.exe -Wait -ArgumentList "/sp-","/verysilent","/suppressmsgboxes","/norestart","/dir=${openssl}"
}

$repodir = Get-Location
$ErrorActionPreference = "Stop"

if (Test-Path -Path "$sdk_dir")
{
    $env:Path = "${lazarus};${fpc324}\bin\i386-win32;" + $env:Path
}
else
{
    FPC-Lazarus-Build-Install
}

cd $repodir

cd test
lazbuild --lazarusdir=${sdk_dir}\lazarus @lazbuild_target transguitest.lpi
units\transguitest.exe -a
if(!$?) { Exit $LASTEXITCODE }
cd ..

$build = git rev-list --abbrev-commit --max-count=1 HEAD
((Get-Content -path buildinfo.pas -Raw) -replace '@GIT_COMMIT@',${build}) | Set-Content -Path buildinfo.pas
lazbuild --build-mode=Release --lazarusdir=${sdk_dir}\lazarus @lazbuild_target transgui.lpi

mkdir Release
Copy-Item "units\transgui.exe" -Destination Release
Copy-Item lang Release -Recurse -Exclude '*.template'
Copy-Item "${openssl}\bin\${openssl_dlls}" Release

cd Release
7z a -t7z -m0=lzma -mx=9 -mfb=64 -md=32m -ms=on -sse transgui.7z *
certutil -hashfile transgui.7z SHA256
