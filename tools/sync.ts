// sync <release>: saves your work, then switches to the material the trainer has just released.
import { spawnSync } from "node:child_process";
import { cpSync, existsSync, mkdirSync, mkdtempSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { t } from "./i18n.ts";

const LIVE_REPO = "https://github.com/SouthshoreTrading/AITrainingSession";
const RELEASES = ["start", "stage2", "stage3", "stage4", "stage5", "stage6", "solution"];

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const release = (process.argv[2] ?? "").toLowerCase();

if (!RELEASES.includes(release)) {
  console.log(release ? t("UNKNOWN_RELEASE", { release }) : t("WHICH_RELEASE"));
  console.log(t("VALID_NAMES", { names: RELEASES.join(", ") }));
  console.log("FAIL");
  process.exit(1);
}
const branch = release === "start" ? "main" : release;
const stamp = new Date().toTimeString().slice(0, 5).replace(":", "");

function git(args: string[], quiet = false) {
  // LC_ALL=C keeps Git's own error messages in English, so they can be recognised below.
  const result = spawnSync("git", args, { cwd: root, encoding: "utf8", env: { ...process.env, LC_ALL: "C" } });
  if (!quiet && result.stderr && result.status !== 0) process.stderr.write(result.stderr);
  return { ok: result.status === 0, out: (result.stdout ?? "").trim(), err: (result.stderr ?? "").trim() };
}

function runCheck(): never {
  const check = spawnSync(process.execPath, ["--disable-warning=ExperimentalWarning", join(root, "tools", "check.ts")], {
    cwd: root,
    stdio: "inherit",
  });
  process.exit(check.status ?? 1);
}

// Check for a repository first: on macOS, calling a missing git opens an installer dialog.
const hasGit =
  existsSync(join(root, ".git")) && spawnSync("git", ["--version"], { encoding: "utf8" }).status === 0;

if (hasGit) {
  const current = git(["rev-parse", "--abbrev-ref", "HEAD"], true).out;
  const before = git(["rev-parse", "HEAD"], true).out;

  if (git(["status", "--porcelain"], true).out) {
    const identity = git(["config", "user.email"], true).out
      ? []
      : ["-c", "user.name=Workshop participant", "-c", "user.email=participant@workshop.invalid"];
    git(["add", "-A"]);
    const saved = git([...identity, "commit", "-q", "-m", t("COMMIT_MESSAGE", { release })]);
    if (!saved.ok) {
      console.log(t("SAVE_FAILED"));
      process.exit(1);
    }
    console.log(t("WORK_SAVED", { branch: current }));
  }

  const fetched = git(["fetch", "-q", "origin", `+refs/heads/${branch}:refs/remotes/origin/${branch}`], true);
  if (!fetched.ok) {
    if (/couldn't find remote ref|not our ref/i.test(fetched.err)) {
      console.log(t("NOT_RELEASED", { release }));
    } else {
      console.log(`${t("CANT_REACH_REPO")}\n${fetched.err}`);
    }
    process.exit(1);
  }

  if (current === branch) {
    const backup = `${branch}-before-sync-${stamp}`;
    git(["branch", "-f", backup, "HEAD"]);
    console.log(t("PREVIOUS_KEPT", { branch, backup }));
  }
  if (!git(["switch", "-q", "-C", branch, `origin/${branch}`]).ok) {
    console.log(t("SWITCH_FAILED"));
    process.exit(1);
  }

  console.log(`\n${t("NOW_ON", { branch })}`);
  console.log(git(["diff", "--name-status", before, "HEAD"], true).out || t("NOTHING_CHANGED"));
  console.log("");
  runCheck();
}

// No Git: download the release as an archive instead (macOS and Linux without developer tools).
const archiveUrl = `${LIVE_REPO}/archive/refs/heads/${branch}.tar.gz`;
const response = await fetch(archiveUrl);
if (response.status === 404) {
  console.log(t("NOT_RELEASED", { release }));
  process.exit(1);
}
if (!response.ok) {
  console.log(t("DOWNLOAD_FAILED", { url: archiveUrl, status: response.status }));
  process.exit(1);
}

const backup = join(root, "backups", stamp);
mkdirSync(backup, { recursive: true });
const skip = new Set([".tools", "backups", ".git"]);
for (const entry of readdirSync(root)) {
  if (!skip.has(entry)) cpSync(join(root, entry), join(backup, entry), { recursive: true });
}
console.log(t("FILES_COPIED", { stamp }));

const temp = mkdtempSync(join(tmpdir(), "sync-"));
const archive = join(temp, "release.tar.gz");
writeFileSync(archive, Buffer.from(await response.arrayBuffer()));
const untar = spawnSync("tar", ["-xzf", archive, "-C", temp], { stdio: "inherit" });
if (untar.status !== 0) {
  console.log(t("UNPACK_FAILED"));
  process.exit(1);
}
const unpacked = readdirSync(temp).find((name) => name !== "release.tar.gz");
if (!unpacked) {
  console.log(t("ARCHIVE_EMPTY"));
  process.exit(1);
}
cpSync(join(temp, unpacked), root, { recursive: true, force: true });
rmSync(temp, { recursive: true, force: true });
console.log(`\n${t("NOW_ON_DOWNLOADED", { branch })}\n`);
runCheck();
