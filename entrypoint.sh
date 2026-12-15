#!/usr/bin/env bash
set -Eeuo pipefail

: "${GITHUB_REPOSITORY:?Set GITHUB_REPOSITORY to owner/name}"
: "${GITHUB_TOKEN:?Set GITHUB_TOKEN in Railway}"

PORT="${PORT:-4096}"
DATA_DIR="${OPENCODE_DATA_DIR:-/data}"
REPO_DIR="${PROJECT_DIR:-${DATA_DIR}/repo}"
REPO_URL="https://github.com/${GITHUB_REPOSITORY}.git"

export HOME="${HOME:-${DATA_DIR}/home}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-${HOME}/.local/state}"
mkdir -p "${DATA_DIR}" "${HOME}" "${XDG_CONFIG_HOME}" "${XDG_DATA_HOME}" "${XDG_STATE_HOME}"

ASKPASS_FILE="${DATA_DIR}/.git-askpass"
cat > "${ASKPASS_FILE}" <<'ASKPASS'
#!/usr/bin/env bash
case "$1" in
  *Username*) printf '%s\n' "x-access-token" ;;
  *) printf '%s\n' "${GITHUB_TOKEN}" ;;
esac
ASKPASS
chmod 700 "${ASKPASS_FILE}"
export GIT_ASKPASS="${ASKPASS_FILE}"
export GIT_TERMINAL_PROMPT=0

git_auth() { git -c "http.extraheader=AUTHORIZATION: bearer ${GITHUB_TOKEN}" "$@"; }
if [[ ! -d "${REPO_DIR}/.git" ]]; then
  mkdir -p "$(dirname "${REPO_DIR}")"
  git_auth clone "${REPO_URL}" "${REPO_DIR}"
else
  git -C "${REPO_DIR}" remote set-url origin "${REPO_URL}"
fi
git -C "${REPO_DIR}" config user.name "${GIT_USER_NAME:-OpenCode on Railway}"
git -C "${REPO_DIR}" config user.email "${GIT_USER_EMAIL:-opencode@users.noreply.github.com}"
cd "${REPO_DIR}"
exec opencode serve --hostname 0.0.0.0 --port "${PORT}"
