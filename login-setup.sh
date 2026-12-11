if sudo test -s /var/lib/jenkins/secrets/initialAdminPassword; then
  echo "Initial setup password file: present"
else
  echo "Initial setup password file: absent"
fi

sudo python3 - <<'PY'
import xml.etree.ElementTree as ET

root = ET.parse("/var/lib/jenkins/config.xml").getroot()
realm = root.find("securityRealm")

print("Security enabled:", root.findtext("useSecurity"))
print(
    "Authentication type:",
    realm.get("class", "unknown") if realm is not None else "unknown"
)
PY

sudo ss -ltnp | grep -E ':(8080|8081|8082)([[:space:]]|$)' || true
sudo docker ps --format 'table {{.Names}}\t{{.Ports}}'
