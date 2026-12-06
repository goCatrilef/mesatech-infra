#!/usr/bin/env bash
# Publica un archivo .json como UN evento, con key. Sirve para probar el JSON valido e invalido por topico.
# Uso:  ./enviar-json.sh <topico> <key> <archivo.json>
# Ej.:  ./enviar-json.sh mesatech.solicitud.creada 501 ejemplos/solicitud-creada.invalido.json
set -euo pipefail
T=$1; K=$2; F=$3
printf '%s|%s\n' "$K" "$(tr -d '\n\r' < "$F")" | docker exec -i mesatech-kafka /opt/kafka/bin/kafka-console-producer.sh \
  --bootstrap-server localhost:9092 --topic "$T" --property parse.key=true --property key.separator='|'
echo "enviado a $T key=$K ($F)"
