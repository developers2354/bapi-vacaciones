# bapi-vacaciones (Process API)

Capa de **proceso** del módulo de Vacaciones, usado por Colaborapp y por la web de administración. Aquí viven las reglas de negocio: esta API combina lo que le devuelven las dos System APIs.

```
xapi-vacaciones (Experience) ──► bapi-vacaciones (Process) ──┬─► sapi-oracle     (Oracle HCM: ausencias, saldos, empleados)
                                                             └─► sapi-vacaciones (PostgreSQL: suplentes, días adicionales, jobs, notificaciones)
```

| Dato | Valor |
|---|---|
| Artefacto | `bapi-vacaciones` (mule-application, runtime 4.9.x, Java 17) |
| Especificación | `src/main/resources/api/bapi-vacaciones-v2.raml` |
| Base path | `/api/v1/*` |
| Consume | `sapi.oracle.*` y `sapi.vacaciones.*` (host, port, path) |
| Lo consume | `xapi-vacaciones` (repo `xapis-vacaciones`) |

## Recursos principales

| Recurso | Qué hace |
|---|---|
| `/employee/{workerNumber}`, `/employee/direct-reports`, `/employee/departments` | Datos del colaborador, de su equipo y de los departamentos |
| `/employee/{personId}/vacations/summary` | Resumen de días por periodo: otorgados, disfrutados y pendientes |
| `/employee/substitutes` | Alta, consulta, edición y baja de suplentes |
| `/employee/additional-days/*`, `/employee/{personId}/additional-days/history` | Días adicionales: log, outbox de reintento e historial |
| `/vacations` (post/patch), `/vacations/{absenceId}`, `/vacations/cancel` | Registrar, reagendar, eliminar y cancelar vacaciones |
| `/vacations/schedule`, `/vacations/details`, `/vacations/types` | Calendario, detalle y tipos de ausencia |
| `/vacations/action`, `/vacations/action/status/{jobId}` | Aprobar o rechazar (asíncrono, con jobs) y consultar el estatus |
| `/vacations/balance/add` | Agregar saldo |
| `/catalog/reasons`, `/notifications`, `/team/*`, `/workers/search` | Catálogos, notificaciones, equipo y búsqueda de colaboradores |

## Configuración

- `src/main/resources/config/common.yaml`: HTTP y TLS.
- `config/<env>-properties.yaml` y `config/secured/<env>-properties.yaml`: valores por ambiente. Los de `secured` van cifrados con Secure Properties.
- El ambiente se elige con la propiedad `mule.env`: `local`, `dev`, `qa` o `prod`.
- **Nunca** se versionan `config/secured/local-properties.yaml`, `config/secured/prod-properties.yaml` ni `settings.xml`; el `.gitignore` ya los excluye.

## Propiedades seguras (Runtime Manager)

Las credenciales **no están en el código**. Se configuran en Runtime Manager > aplicación > Settings > Properties, en cada ambiente; están declaradas en `mule-artifact.json` (`secureProperties`), así que Runtime Manager las oculta. Si falta alguna, la aplicación no arranca.

| Propiedad | Para qué |
|---|---|
| `mule.key` | Llave de Secure Properties (descifra `config/secured/<env>-properties.yaml`) |

También deben existir `mule.env` (`dev`, `qa` o `prod`) y `api.id` como hasta ahora.

### Ejecutar en local (Anypoint Studio / Code Builder)

En *Run Configurations > Arguments* agrega:

```
-M-Dmule.env=local -M-Dmule.key=<valor>
```

## Anypoint Studio y Java

- **Java 17**: el runtime 4.9 corre con Java 17. Las clases propias se compilan con `release 17`, y ninguna librería del artefacto requiere una versión mayor (verificado en el bytecode).
- **Runtime 4.9.0 EE**: `app.runtime` y `minMuleVersion` quedan en 4.9.0, que es el runtime que trae Anypoint Studio 7.21. En CloudHub la aplicación corre en el runtime que tenga configurado en Runtime Manager.
- **Conectores compatibles con 4.9.0**: `mule-http-connector` 1.11.3 y `mule-sockets-connector` 1.2.7. Las versiones 1.12.x de http y 1.2.9 de sockets declaran soporte para Java 25 (`JavaVersion.JAVA_25`), y el runtime 4.9.0 no despliega la aplicación con ellas (`EnumConstantNotPresentException`). Sube estos conectores solo cuando Studio y CloudHub tengan un runtime que conozca Java 25.

### Importar en Studio

1. *File > Import > Anypoint Studio > Anypoint Studio project from File System* y selecciona la carpeta del proyecto. `.project` y `.classpath` ya vienen versionados.
2. Server Runtime: **Mule Server 4.9.0 EE**. JRE: **JavaSE-17**, el JDK que trae Studio.
3. En *Run Configurations > Arguments* agrega las propiedades de la sección anterior (`-M-Dmule.env=local -M-Dmule.key=...`).

## Compilar

1. Copia `settings.xml.template` a `~/.m2/settings.xml` y completa tus credenciales de Anypoint.
2. Ejecuta `mvn clean package -DskipTests`. Genera `target/bapi-vacaciones-<versión>-mule-application.jar`.

## Ramas

`task/*` → `feature/*` → `team/team-tyd` → `develop` → `QA` → `release/*` → `master`, siempre por Pull Request.

## Historia

Hasta noviembre de 2026, este proyecto estaba en la carpeta `bapi-vacaciones-v2/` del repo `xapis-vacaciones` (commit `7cf0673`). El historial anterior se conserva en ese repo, en la rama `task/task-respaldo-monorepo`.
