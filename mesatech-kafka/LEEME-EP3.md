# EP3 MesaTech - Kafka (guia de ejecucion)

## Topologia
| Servicio | Produce | Consume (grupo) | Persiste en |
|---|---|---|---|
| Solicitudes | `mesatech.solicitud.creada` (key = solicitudId), `mesatech.solicitud.estado-cambiado` (key = solicitudId) | `mesatech-seguimiento-solicitudes`, `mesatech-historial-estados` | RDS Solicitudes: `seguimiento_solicitud`, `historial_estado` |
| Catalogo | `mesatech.prioridad.renombrada` (key = prioridadId) | `mesatech-revision-prioridades` | RDS Catalogo: `revision_prioridad` |

Cada topico tiene 3 particiones (+ `<topico>.DLT` con 3 para rechazos). Concurrencia por listener = `KAFKA_CONCURRENCY` (3 por defecto).

## Reglas
- Solicitud creada: prioridad ALTA o CRITICA -> `ATENCION_PREFERENTE`; BAJA/MEDIA -> `ATENCION_NORMAL`.
- Estado cambiado: nuevo estado RESUELTA o CERRADA -> `SALE_DE_ATENCION`; otro -> `CONTINUA_SEGUIMIENTO`. Se guardan estado anterior y nuevo.
- Prioridad renombrada: si solo cambian mayusculas/espacios -> `CORRECCION_FORMATO`; otro cambio -> `REQUIERE_REVISION`.

## Variables nuevas en el `.env` de cada servicio (EC2)
```
KAFKA_BOOTSTRAP_SERVERS=172.31.31.8:9092
KAFKA_CONCURRENCY=3
KAFKA_PROCESS_DELAY_MS=0
OPERACION_LOG=/home/ec2-user/<carpeta-del-servicio>/operacion.log
```
Despliegue: `git pull && ./mvnw -q -DskipTests package && cp target/*.jar app.jar && sudo systemctl restart <servicio>`

## Busqueda por eventId (operacion.log)
`grep '<eventId>' operacion.log` en cada EC2 (produccion -> consumo) y en RDS: `SELECT * FROM <tabla> WHERE event_id='<eventId>';`
