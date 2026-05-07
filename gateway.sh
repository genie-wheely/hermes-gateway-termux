#!/data/data/com.termux/files/usr/bin/bash
# Hermes Gateway manager (runit via termux-services)
# Usage: ./gateway.sh {start|stop|restart|status|log}

export SVDIR="${PREFIX}/var/service"
SVC="hermes-gateway"

case "${1:-status}" in
  start)
    sv up "$SVC" 2>&1
    sleep 2
    hermes gateway status
    ;;
  stop)
    sv down "$SVC" 2>&1
    echo "Gateway stopped"
    ;;
  restart)
    sv restart "$SVC" 2>&1
    sleep 2
    hermes gateway status
    ;;
  status)
    sv status "$SVC" 2>&1
    echo "---"
    hermes gateway status
    ;;
  log)
    tail -50 ~/.hermes/logs/gateway.log
    ;;
  *)
    echo "Usage: ./gateway.sh {start|stop|restart|status|log}"
    ;;
esac
