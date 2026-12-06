#!/usr/bin/env bash
# Reporte de consumer lag por grupo y particion + total del grupo. Ejecutar EN LA EC2 DE KAFKA.
# Uso: ./lag-report.sh                (los 3 grupos)    |   ./lag-report.sh mesatech-seguimiento-solicitudes
GRUPOS=${1:-"mesatech-seguimiento-solicitudes mesatech-historial-estados mesatech-revision-prioridades"}
for G in $GRUPOS; do
  echo "=== $(date -u +%Y-%m-%dT%H:%M:%SZ)  grupo=$G ==="
  docker exec mesatech-kafka /opt/kafka/bin/kafka-consumer-groups.sh --bootstrap-server localhost:9092 --describe --group "$G" 2>/dev/null \
  | awk -v g="$G" 'NR==1 || /TOPIC/ {print; next} NF>=6 && $3 ~ /^[0-9]+$/ {print; lag+=$6} END {printf "TOTAL LAG grupo %s = %d\n\n", g, lag}'
done
