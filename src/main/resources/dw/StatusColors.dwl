%dw 2.0

/**
 * StatusColors — Mapping de estatus de Oracle HCM a colores y constantes visuales.
 * Uso: import lookupColor, COLOR_MARCA from dw::StatusColors
 *
 * Colores completamente hardcoded en este archivo.
 * Ya no se consulta la tabla cat_estatus_colores de PostgreSQL.
 */

// Constantes de color hardcoded
var COLOR_MARCA       = "#00CCFF"
var COLOR_GERENTE     = "#000000"
var COLOR_COLABORADOR = "#0000FF"

// Tabla de colores hardcoded por idu_estatus
var COLORS = [
    { "idu_estatus": 1, "nom_estatus": "Pendiente",  "des_color": "#FFA500", "des_colorletra": "#000000" },
    { "idu_estatus": 2, "nom_estatus": "Autorizada", "des_color": "#008000", "des_colorletra": "#FFFFFF" },
    { "idu_estatus": 3, "nom_estatus": "Rechazada",  "des_color": "#FF0000", "des_colorletra": "#FFFFFF" },
    { "idu_estatus": 4, "nom_estatus": "Cancelada",  "des_color": "#808080", "des_colorletra": "#FFFFFF" },
    { "idu_estatus": 5, "nom_estatus": "Completada", "des_color": "#008000", "des_colorletra": "#FFFFFF" },
    { "idu_estatus": 8, "nom_estatus": "En proceso", "des_color": "#008000", "des_colorletra": "#FFFFFF" }
]

// Mapping de absenceDispStatus de Oracle → idu_estatus
// Oracle puede retornar en distintos formatos: UPPERCASE, Capitalized, español
var oracleStatusMap = {
  // Submitted / Pendiente
  "Submitted":   1,
  "SUBMITTED":   1,
  "Enviada":     1,
  "ENVIADA":     1,
  // In Process / Awaiting / Pendiente
  "In Process":  1,
  "En proceso":  1,
  "AWAITING":    1,
  "Awaiting":    1,
  // In Progress (Oracle puede retornar este valor)
  "INPROGRESS":  2,
  "InProgress":  2,
  "In Progress": 1,
  // Scheduled = Aprobado/Autorizado
  "SCHEDULED":   2,
  "Scheduled":   2,
  // Approved
  "Approved":    2,
  "APPROVED":    2,
  "Aprobada":    2,
  "APROBADA":    2,
  // Rejected / Denied
  "Rejected":    3,
  "REJECTED":    3,
  "Rechazada":   3,
  "RECHAZADA":   3,
  "Denied":      3,
  "DENIED":      3,
  // Cancelled
  "Cancelled":   4,
  "CANCELLED":   4,
  "Canceled":    4,
  "CANCELED":    4,
  "Cancelada":   4,
  "CANCELADA":   4,
  // Completed
  "Completed":   5,
  "COMPLETED":   5,
  "Completada":  5,
  "COMPLETADA":  5,
  // Edited → tratamos como Pendiente
  "Edited":      1,
  "EDITED":      1,
  "Editada":     1,
  "EDITADA":     1,
  // Expired → tratamos como Cancelada
  "Expired":     4,
  "EXPIRED":     4,
  "Expirada":    4,
  "EXPIRADA":    4
}

// Default cuando no hay match
var DEFAULT_STATUS_ID = 8

/**
 * Busca el color correspondiente a un estatus de Oracle.
 * Completamente hardcoded, sin consulta a BD.
 * @param oracleStatus - El valor de absenceDispStatus de Oracle HCM
 * @return Objeto con idu_estatus, nom_estatus, des_color, des_colorletra
 */
fun lookupColor(oracleStatus: String) = do {
    var statusId = oracleStatusMap[oracleStatus] default DEFAULT_STATUS_ID
    var matched  = (COLORS filter ($.idu_estatus == statusId))[0]
    ---
    if (matched != null) matched
    else {
        "idu_estatus":    statusId,
        "nom_estatus":    oracleStatus default "Desconocido",
        "des_color":      COLOR_COLABORADOR,
        "des_colorletra": "#FFFFFF"
    }
}
