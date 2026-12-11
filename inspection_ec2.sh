echo "=== OS ==="
grep -E '^(PRETTY_NAME|VERSION_ID)=' /etc/os-release
uname -m

echo "=== Resources ==="
nproc
free -h
df -h /

echo "=== Jenkins and Java ==="
sudo systemctl is-active jenkins || true
java -version 2>&1 | head -n 3

echo "=== Tools already present ==="
for tool in git docker ansible ansible-lint gitleaks semgrep pip-audit trivy; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '%-12s found at %s\n' "$tool" "$(command -v "$tool")"
  else
    printf '%-12s not found\n' "$tool"
  fi
done

echo "=== Service status ==="
sudo systemctl is-active docker 2>/dev/null || true
