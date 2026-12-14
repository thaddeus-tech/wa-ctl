#!/usr/bin/env bash
set -uo pipefail

BOT_DIR="${BOT_DIR:-$HOME/myapp/myapp}"
[ -f "$BOT_DIR/bot.js" ] || BOT_DIR="$HOME/myapp"
[ -f "$BOT_DIR/bot.js" ] || { echo "❌ bot.js not found. Set: export BOT_DIR=~/path"; exit 1; }

PID_FILE="$BOT_DIR/.wa-ctl.pid"
LOG_FILE="$BOT_DIR/.wa-ctl.log"

running() { [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; }

case "${1:-status}" in
  start)
    running && { echo "⚠️ Already running"; exit 0; }
    command -v termux-wake-lock >/dev/null && termux-wake-lock
    cd "$BOT_DIR"
    nohup node bot.js >> "$LOG_FILE" 2>&1 &
    echo $! > "$PID_FILE"
    sleep 1
    running && echo "✅ Started (PID $(cat "$PID_FILE"))" || { echo "❌ Failed"; tail -n 10 "$LOG_FILE"; }
    ;;
  stop)
    if running; then kill "$(cat "$PID_FILE")" 2>/dev/null; sleep 1; kill -9 "$(cat "$PID_FILE")" 2>/dev/null; fi
    rm -f "$PID_FILE"
    command -v termux-wake-unlock >/dev/null && termux-wake-unlock
    echo "🛑 Stopped"
    ;;
  restart) "$0" stop; "$0" start ;;
  status)
    running && echo "🟢 Running (PID $(cat "$PID_FILE"))" || echo "🔴 Stopped"
    tail -n 10 "$LOG_FILE" 2>/dev/null || echo "(no logs)"
    ;;
  logs) tail -f "$LOG_FILE" ;;
  *) echo "Usage: ./wa-ctl.sh {start|stop|restart|status|logs}" ;;
esac
