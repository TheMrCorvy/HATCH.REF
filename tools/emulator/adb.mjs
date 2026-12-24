import { execFile } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join, resolve } from "node:path";
import { promisify } from "node:util";

const exec = promisify(execFile);
export const root = resolve(import.meta.dirname, "../..");
const mobile = join(root, "apps/mobile");
const windows = process.platform === "win32";
const properties = join(mobile, "android/local.properties");
const localSdk = existsSync(properties)
    ? readFileSync(properties, "utf8")
          .match(/^sdk\.dir=(.+)$/m)?.[1]
          .replace(/\\([\\:])/g, "$1")
    : null;

function sdkTool(folder, name) {
    const executable = windows ? name + ".exe" : name;
    const paths = [
        process.env.ANDROID_HOME,
        process.env.ANDROID_SDK_ROOT,
        localSdk,
        process.env.LOCALAPPDATA &&
            join(process.env.LOCALAPPDATA, "Android/Sdk"),
        join(homedir(), "Library/Android/sdk"),
        join(homedir(), "Android/Sdk"),
    ];
    for (const dir of paths.filter(Boolean)) {
        const file = join(dir, folder, executable);
        if (existsSync(file)) return file;
    }
    return executable;
}

export const emulator = sdkTool("emulator", "emulator");
const adbPath = sdkTool("platform-tools", "adb");

export async function run(file, args, timeout = 15000, encoding = "utf8") {
    try {
        const result = await exec(file, args, {
            cwd: mobile,
            windowsHide: true,
            timeout,
            encoding,
            maxBuffer: 32 * 1024 * 1024,
        });
        return encoding === "buffer" ? result.stdout : result.stdout.trim();
    } catch (error) {
        if (error.code === "ENOENT") {
            throw new Error(
                "Missing " + file + ". Check PATH and ANDROID_HOME."
            );
        }
        if (error.killed)
            throw new Error(file + " timed out after " + timeout + " ms.");
        throw new Error(
            String(error.stderr || error.stdout || error.message)
                .trim()
                .slice(-3000)
        );
    }
}

// Only fixed Flutter commands go through cmd.exe to run the Windows batch file.
export function flutter(args, timeout) {
    return windows
        ? run("cmd.exe", ["/d", "/c", "flutter.bat", ...args], timeout)
        : run("flutter", args, timeout);
}

export function adb(args, timeout, encoding) {
    return run(adbPath, args, timeout, encoding);
}

export function device(serial) {
    return (args, timeout, encoding) =>
        adb(["-s", serial, ...args], timeout, encoding);
}

export const app = "com.unixtamagotchi.tamagotchi_mobile";

export async function install(target) {
    await flutter(["build", "apk", "--debug"], 600000);
    const apk = join(mobile, "build/app/outputs/flutter-apk/app-debug.apk");
    const result = await target(["install", "-r", apk], 120000);
    if (!result.includes("Success")) throw new Error(result);
    return { apk };
}
