#!/usr/bin/env bash
set -euo pipefail

workspace_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_dir="${workspace_root}/temp/headlessmc-test"
packwiz_url="http://127.0.0.1:8080/pack.toml"
installer_jar="${PACKWIZ_INSTALLER_BOOTSTRAP_JAR:-${workspace_root}/packwiz-installer-bootstrap.jar}"
headlessmc="${HEADLESSMC_BIN:-headlessmc}"
world_name="${HEADLESSMC_TEST_WORLD:-PackwizHeadlessTest}"
timeout_seconds="${HEADLESSMC_TEST_TIMEOUT_SECONDS:-900}"
hmc_manifest="${test_dir}/hmc-pack.toml"
latest_log="${test_dir}/logs/latest.log"
launcher_log="${test_dir}/headlessmc-launch.log"
launcher_pid=""

fail() {
  printf 'Headless modpack test: %s\n' "$*" >&2
  exit 1
}

if [[ ! -f "${installer_jar}" ]]; then
  fail "packwiz-installer-bootstrap.jar not found. Set PACKWIZ_INSTALLER_BOOTSTRAP_JAR or place it at ${workspace_root}/packwiz-installer-bootstrap.jar."
fi

if ! command -v "${headlessmc}" >/dev/null 2>&1 && [[ ! -x "${headlessmc}" ]]; then
  fail "HeadlessMC executable '${headlessmc}' not found. Set HEADLESSMC_BIN or add it to PATH."
fi

if ! command -v java >/dev/null 2>&1; then
  fail "Java executable not found on PATH."
fi

if ! command -v setsid >/dev/null 2>&1; then
  fail "setsid is required to stop the headless client after the world-load check."
fi

if [[ ! "${world_name}" =~ ^[A-Za-z0-9._-]+$ ]]; then
  fail "HEADLESSMC_TEST_WORLD must contain only letters, numbers, dots, underscores, and hyphens."
fi

if [[ ! "${timeout_seconds}" =~ ^[1-9][0-9]*$ ]]; then
  fail "HEADLESSMC_TEST_TIMEOUT_SECONDS must be a positive integer."
fi

minecraft_version="$(sed -nE 's/^minecraft = "([^"]+)"$/\1/p' "${workspace_root}/pack.toml")"
neoforge_version="$(sed -nE 's/^neoforge = "([^"]+)"$/\1/p' "${workspace_root}/pack.toml")"
if [[ -z "${minecraft_version}" || -z "${neoforge_version}" ]]; then
  fail "Could not read the Minecraft and NeoForge versions from pack.toml."
fi

if [[ "${neoforge_version}" == "${minecraft_version}."* ]]; then
  hmc_neoforge_build="${neoforge_version#"${minecraft_version}."}"
elif [[ "${minecraft_version}" == 1.* && "${neoforge_version}" == "${minecraft_version#1.}."* ]]; then
  hmc_neoforge_build="${neoforge_version#"${minecraft_version#1.}."}"
elif [[ "${neoforge_version}" == "${minecraft_version}-"* ]]; then
  hmc_neoforge_build="${neoforge_version#"${minecraft_version}-"}"
else
  fail "Cannot map NeoForge ${neoforge_version} to a HeadlessMC build for Minecraft ${minecraft_version}."
fi

if ! curl --fail --silent --show-error --max-time 5 "${packwiz_url}" >/dev/null; then
  fail "packwiz serve is not responding at ${packwiz_url}."
fi

mkdir -p "${test_dir}"
cp "${workspace_root}/pack.toml" "${test_dir}/pack.toml"
if ! awk -v full="${neoforge_version}" -v build="${hmc_neoforge_build}" '
  BEGIN {
    expected = "neoforge = \"" full "\""
    replacement = "neoforge = \"" build "\""
  }
  $0 == expected {
    $0 = replacement
    matches++
  }
  { print }
  END { if (matches != 1) exit 1 }
' "${workspace_root}/pack.toml" >"${hmc_manifest}"; then
  fail "Could not create a HeadlessMC-compatible pack manifest."
fi

printf 'Installing the current client pack from %s\n' "${packwiz_url}"
(
  cd "${test_dir}"
  java -jar "${installer_jar}" -g -s client "${packwiz_url}"
)
printf 'HeadlessMC NeoForge build: %s (pack version %s)\n' "${hmc_neoforge_build}" "${neoforge_version}"

if [[ ! -f "${test_dir}/saves/${world_name}/level.dat" ]]; then
  fail "test world '${world_name}' is missing. Launch ${hmc_manifest} once with HeadlessMC in GUI mode, create that world, and rerun this task."
fi

mkdir -p "${test_dir}/logs"
rm -f "${latest_log}" "${launcher_log}"

terminate_launcher() {
  if [[ -n "${launcher_pid}" ]] && kill -0 -- "-${launcher_pid}" 2>/dev/null; then
    kill -TERM -- "-${launcher_pid}" 2>/dev/null || true
    for _ in {1..10}; do
      if ! kill -0 -- "-${launcher_pid}" 2>/dev/null; then
        break
      fi
      sleep 1
    done
    if kill -0 -- "-${launcher_pid}" 2>/dev/null; then
      kill -KILL -- "-${launcher_pid}" 2>/dev/null || true
    fi
  fi

  if [[ -n "${launcher_pid}" ]]; then
    wait "${launcher_pid}" 2>/dev/null || true
  fi
}

trap terminate_launcher EXIT INT TERM

printf 'Launching HeadlessMC and waiting for world "%s" to load (timeout: %ss)\n' "${world_name}" "${timeout_seconds}"
setsid "${headlessmc}" launch --packwiz "${hmc_manifest}" client neoforge \
  --headless --game "--quickPlaySingleplayer ${world_name}" \
  >"${launcher_log}" 2>&1 &
launcher_pid=$!

deadline=$((SECONDS + timeout_seconds))
while (( SECONDS < deadline )); do
  if [[ -f "${latest_log}" ]] && grep -Fq 'For help, type "help"' "${latest_log}"; then
    printf 'PASS: Minecraft loaded world "%s".\n' "${world_name}"
    exit 0
  fi

  if ! kill -0 -- "-${launcher_pid}" 2>/dev/null; then
    wait "${launcher_pid}" || status=$?
    status="${status:-0}"
    tail -n 80 "${launcher_log}" >&2 || true
    fail "HeadlessMC exited before the world loaded (exit code ${status})."
  fi

  sleep 2
done

tail -n 80 "${launcher_log}" >&2 || true
tail -n 80 "${latest_log}" >&2 || true
fail "world '${world_name}' did not load within ${timeout_seconds} seconds."
