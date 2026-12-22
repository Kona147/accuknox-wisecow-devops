cat <<'EOF' > scripts/backup.sh
#!/usr/bin/env bash
set -uo pipefail

SOURCE_DIR="${1:-/var/www/app}"
BACKUP_TYPE="s3"
S3_BUCKET="s3://your-backup-bucket/backups"
REMOTE_USER="ubuntu"
REMOTE_HOST="your-remote-server-ip"
REMOTE_DIR="/backups"

TMP_DIR="/tmp/backups"
LOG_FILE="./backup_report.log"
TIMESTAMP=$(date "+%Y-%m-%d_%H-%M-%S")
ARCHIVE_NAME="backup_${TIMESTAMP}.tar.gz"
ARCHIVE_PATH="${TMP_DIR}/${ARCHIVE_NAME}"

mkdir -p "$TMP_DIR"
log_report() {
  echo "[$(date "+%Y-%m-%d %H:%M:%S")] $1" | tee -a "$LOG_FILE"
}

log_report "START: Backup initiated for '${SOURCE_DIR}'"

if [[ ! -d "$SOURCE_DIR" ]]; then
  log_report "FAILURE: Source directory '${SOURCE_DIR}' does not exist."
  exit 1
fi

if tar -czf "$ARCHIVE_PATH" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"; then
  ARCHIVE_SIZE=$(du -h "$ARCHIVE_PATH" | awk '{print $1}')
  log_report "INFO: Archive created successfully (${ARCHIVE_NAME}, Size: ${ARCHIVE_SIZE})"
else
  log_report "FAILURE: Failed to create tar archive from '${SOURCE_DIR}'."
  exit 1
fi

UPLOAD_STATUS=1
if [[ "$BACKUP_TYPE" == "s3" ]]; then
  if command -v aws >/dev/null 2>&1; then
    aws s3 cp "$ARCHIVE_PATH" "${S3_BUCKET}/${ARCHIVE_NAME}" --only-show-errors
    UPLOAD_STATUS=$?
  else
    log_report "FAILURE: AWS CLI is not installed."
    exit 1
  fi
elif [[ "$BACKUP_TYPE" == "remote_ssh" ]]; then
  rsync -avz "$ARCHIVE_PATH" "${REMOTE_USER}@${REMOTE_HOST}:${REMOTE_DIR}/"
  UPLOAD_STATUS=$?
else
  log_report "FAILURE: Invalid BACKUP_TYPE '${BACKUP_TYPE}'."
  exit 1
fi

if [[ "$UPLOAD_STATUS" -eq 0 ]]; then
  log_report "SUCCESS: Backup uploaded successfully to ${BACKUP_TYPE}."
else
  log_report "FAILURE: Backup upload failed with exit code ${UPLOAD_STATUS}."
  exit 1
fi
EOF