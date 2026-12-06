#!/usr/bin/env bash
# Asignacion REAL de particiones a los miembros del grupo (evidencia de concurrencia). EC2 de Kafka.
G=${1:-mesatech-seguimiento-solicitudes}
docker exec mesatech-kafka /opt/kafka/bin/kafka-consumer-groups.sh --bootstrap-server localhost:9092 --describe --group "$G" --members --verbose
