#!/usr/bin/env python3
"""Build local testing artifacts for Little Driver on macOS. Does not publish."""
import datetime
import fcntl
import os
from pathlib import Path
import plistlib
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / "dist"
APK = ROOT / "build/app/outputs/flutter-apk/app-release.apk"
IPA = ROOT / "build/ios/ipa/little_driver.ipa"
ANDROID_ID = "com.littlewheel.little_driver"
IOS_ID = "com.littlewheel.littleDriver"
TEAM = "D76FYB6A7W"


def require(ok, message):
    if not ok:
        raise RuntimeError(message)


def prop(path, key):
    if path.is_file():
        for line in path.read_text().splitlines():
            k, _, value = line.partition("=")
            if key == k.strip():
                return value.strip()
    return ""


def run(*args, capture=False):
    return subprocess.run(args, cwd=ROOT, check=True, text=True,
                          stdout=subprocess.PIPE if capture else None).stdout


def setup():
    local = ROOT / "android/local.properties"
    sdk = os.getenv("FLUTTER_ROOT") or prop(local, "flutter.sdk")
    flutter = str(Path(sdk) / "bin/flutter") if sdk else shutil.which("flutter")
    require(flutter and Path(flutter).is_file(), "请设置 FLUTTER_ROOT 或在 PATH 中配置 Flutter。")
    cache = Path(flutter).resolve().parents[2] / "pub-cache"
    if cache.is_dir():
        os.environ.setdefault("PUB_CACHE", str(cache))
    os.environ["FLUTTER_SUPPRESS_ANALYTICS"] = "true"
    java = prop(ROOT / "android/gradle.properties", "org.gradle.java.home")
    if java and Path(java, "bin/java").is_file():
        os.environ["JAVA_HOME"] = java
    android = (prop(local, "sdk.dir") or os.getenv("ANDROID_HOME")
               or os.getenv("ANDROID_SDK_ROOT") or Path.home() / "Library/Android/sdk")
    tools = [p for p in (Path(android) / "build-tools").glob("*")
             if re.fullmatch(r"\d+\.\d+\.\d+", p.name)
             and (p / "aapt").is_file() and (p / "apksigner").is_file()]
    require(tools, "缺少 Android SDK Build Tools。")
    return flutter, max(tools, key=lambda p: tuple(map(int, p.name.split("."))))


def check_apk(tools, version, build):
    run(tools / "apksigner", "verify", APK)
    manifest = run(tools / "aapt", "dump", "badging", APK, capture=True)
    package = dict(re.findall(r"(\w+)='([^']+)'", manifest.splitlines()[0]))
    require((package.get("name"), package.get("versionName"), package.get("versionCode"))
            == (ANDROID_ID, version, build), "APK 包名或版本与项目不符。")


def check_ipa(version, build, work):
    run("/usr/bin/ditto", "-x", "-k", IPA, work)
    app = work / "Payload/Runner.app"
    run("/usr/bin/codesign", "--verify", "--deep", "--strict", app)
    info = plistlib.loads((app / "Info.plist").read_bytes())
    require((info["CFBundleIdentifier"], info["CFBundleShortVersionString"],
             info["CFBundleVersion"]) == (IOS_ID, version, build), "IPA 包名或版本与项目不符。")
    xml = run("/usr/bin/security", "cms", "-D", "-i", app / "embedded.mobileprovision",
              capture=True)
    profile = plistlib.loads(xml.encode())
    rights = profile["Entitlements"]
    require(TEAM in profile["TeamIdentifier"]
            and rights["application-identifier"] == f"{TEAM}.{IOS_ID}"
            and not rights.get("get-task-allow")
            and profile.get("ProvisionedDevices"), "请检查 iOS Ad Hoc 签名团队和测试设备。")
    require(profile["ExpirationDate"] > datetime.datetime.utcnow(), "iOS 描述文件已过期。")
    print("iOS 签名验证通过，描述文件包含", len(profile["ProvisionedDevices"]), "台设备。")


def artifact_stamp(path):
    if path.is_file():
        info = path.stat()
        return info.st_ino, info.st_mtime_ns, info.st_size
    return None


def build_ipa(flutter, options):
    # Flutter can exit successfully after archiving even if IPA export failed.
    before = artifact_stamp(IPA)
    run(flutter, "build", "ipa", *options, "--export-method", "ad-hoc")
    after = artifact_stamp(IPA)
    require(after and after != before, "本次未导出新 IPA，请检查 Xcode 导出日志。")


def main():
    DIST.mkdir(exist_ok=True)
    with (DIST / ".package.lock").open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            raise RuntimeError("已有打包任务正在进行。") from None
        match = re.fullmatch(r"(\d+\.\d+\.\d+)\+(\d+)", prop_version())
        require(match, "请设置 pubspec.yaml 中的 version，例如 1.3.0+5。")
        version, build = match.groups()
        flutter, tools = setup()
        print(f"正在打包小小司机 {version} (Build {build})", flush=True)
        run(flutter, "pub", "get", "--offline")
        options = ["--release", "--no-pub", f"--build-name={version}", f"--build-number={build}"]
        run(flutter, "build", "apk", *options)
        check_apk(tools, version, build)
        build_ipa(flutter, options)
        with tempfile.TemporaryDirectory(dir=DIST) as tmp:
            work = Path(tmp)
            check_ipa(version, build, work)
            # Publish local copies only after both builds and signatures pass.
            for source, platform in [(APK, "android"), (IPA, "ios")]:
                for tag in [f"v{version}+{build}", platform]:
                    dest = DIST / f"little-driver-{tag}{source.suffix}"
                    staged = work / dest.name
                    shutil.copy2(source, staged)
                    staged.replace(dest)
                    print(dest)
        print("两个安装包已保存到本机。")


def prop_version():
    for line in (ROOT / "pubspec.yaml").read_text().splitlines():
        if line.startswith("version:"):
            return line.partition(":")[2].partition("#")[0].strip()
    return ""


if __name__ == "__main__":
    try:
        main()
    except (OSError, RuntimeError, subprocess.CalledProcessError, KeyError) as error:
        sys.exit(f"打包失败：{error}")
