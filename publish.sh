#!/bin/bash
bash build.sh && twine upload dist/*
termux-wake-lock
nohup ~/watch_kali_bg.sh >/dev/null 2>&1 &
pgrep -f "[w]atch_kali_bg.sh" && tail -n 10 ~/kali-bg.log
nmap -sU -sV -p 53,67,68,123,161 192.168.1.254
cat << 'EOF' > ~/scpi_psu_set.sh
#!/usr/bin/env bash
set -euo pipefail

PORT="${1:-/dev/ttyUSB0}"
VOLTAGE="${2:-3.3}"
MAX_SAFE_VOLTS="${3:-5.0}"

# Validate numeric input and enforce a safe ceiling
if ! awk -v v="$VOLTAGE" -v max="$MAX_SAFE_VOLTS" 'BEGIN {
  exit !((v + 0) == v && v >= 0 && v <= (max + 0))
}'; then
  echo "Error: VOLTAGE ($VOLTAGE V) must be between 0 and $MAX_SAFE_VOLTS V." >&2
  exit 1
fi

if [ ! -e "$PORT" ]; then
  echo "Error: Serial device $PORT not found." >&2
  exit 1
fi

# Configure raw 9600 8N1 serial line if stty is available
if command -v stty >/dev/null 2>&1; then
  stty -F "$PORT" 9600 cs8 -cstopb -parenb -echo raw 2>/dev/null || true
fi

# Open read/write file descriptor 3 to the serial port
exec 3<>"$PORT"
trap 'exec 3>&- 3<&-' EXIT

send_cmd() {
  printf '%s\r\n' "$1" >&3
  sleep 0.2
}

# Identify instrument, set safe voltage, enable output, and measure
send_cmd "*IDN?"
send_cmd "VOLT ${VOLTAGE}"
send_cmd "OUTP ON"
send_cmd "MEAS:VOLT?"

# Drain any available response lines with a short timeout
while IFS= read -r -t 0.5 line <&3; do
  printf 'PSU: %s\n' "$line"
done
EOF
chmod +x ~/scpi_psu_set.sh
