import { executeProcedure } from '../config/database.js';

class ReportesService {
  /**
   * Obtener métricas generales del dashboard
   * @returns {Promise<Object>} Métricas del sistema
   */
  async obtenerDashboard() {
    try {
      // Obtener todos los datos
      const expedientesResult = await executeProcedure('sp_ConsultarExpedientes', {});
      const indiciosResult = await executeProcedure('sp_ConsultarIndicios', {});
      const usuariosResult = await executeProcedure('sp_ConsultarUsuarios', {});

      const expedientes = expedientesResult.recordset || [];
      const indicios = indiciosResult.recordset || [];
      const usuarios = usuariosResult.recordset || [];

      // Agrupar expedientes por estado
      const porEstado = expedientes.reduce((acc, exp) => {
        const estado = exp.Estado || 'Sin Estado';
        acc[estado] = (acc[estado] || 0) + 1;
        return acc;
      }, {});

      return {
        success: true,
        data: {
          totalExpedientes: expedientes.length,
          totalIndicios: indicios.length,
          totalUsuarios: usuarios.filter(u => u.Activo).length,
          expedientesPorEstado: porEstado,
          resumen: {
            enBorrador: porEstado['Borrador'] || 0,
            enRevision: porEstado['En Revisión'] || 0,
            aprobados: porEstado['Aprobado'] || 0,
            rechazados: porEstado['Rechazado'] || 0
          }
        }
      };
    } catch (error) {
      throw error;
    }
  }

  /**
   * Obtener expedientes agrupados por estado
   * @returns {Promise<Object>} Expedientes por estado
   */
  async obtenerExpedientesPorEstado() {
    try {
      // Obtener todos los expedientes y agrupar manualmente
      const result = await executeProcedure('sp_ConsultarExpedientes', {});
      
      const expedientes = result.recordset || [];
      
      // Agrupar por estado
      const agrupados = expedientes.reduce((acc, exp) => {
        const estado = exp.Estado || 'Sin Estado';
        if (!acc[estado]) {
          acc[estado] = { Estado: estado, Total: 0, Expedientes: [] };
        }
        acc[estado].Total++;
        acc[estado].Expedientes.push({
          NumeroExpediente: exp.NumeroExpediente,
          Titulo: exp.Titulo
        });
        return acc;
      }, {});

      const data = Object.values(agrupados).map(({ Estado, Total }) => ({
        Estado,
        Total
      }));

      return {
        success: true,
        data: data,
        total: data.length
      };
    } catch (error) {
      throw error;
    }
  }

  /**
   * Obtener estadísticas de tipos de indicios
   * @returns {Promise<Object>} Estadísticas de indicios
   */
  async obtenerEstadisticasTiposIndicios() {
    try {
      const result = await executeProcedure('sp_ObtenerEstadisticasTiposIndicios', {});

      return {
        success: true,
        data: result.recordset || [],
        total: result.recordset ? result.recordset.length : 0
      };
    } catch (error) {
      throw error;
    }
  }

  /**
   * Obtener reporte mensual de expedientes
   * @param {number} anio - Año del reporte
   * @param {number} mes - Mes del reporte (1-12)
   * @returns {Promise<Object>} Reporte mensual
   */
  async obtenerReporteMensual(anio, mes) {
    try {
      const result = await executeProcedure('sp_ReporteMensual', {
        Anio: anio,
        Mes: mes
      });

      return {
        success: true,
        data: result.recordset || [],
        total: result.recordset ? result.recordset.length : 0
      };
    } catch (error) {
      throw error;
    }
  }

  /**
   * Obtener estadísticas de revisiones por coordinador
   * @returns {Promise<Object>} Estadísticas de revisiones
   */
  async obtenerEstadisticasRevisionesPorCoordinador() {
    try {
      const result = await executeProcedure('sp_EstadisticasRevisionesPorCoordinador', {});

      return {
        success: true,
        data: result.recordset || [],
        total: result.recordset ? result.recordset.length : 0
      };
    } catch (error) {
      throw error;
    }
  }

  /**
   * Obtener actividad reciente del sistema
   * @param {number} dias - Número de días hacia atrás (por defecto 7)
   * @returns {Promise<Object>} Actividad reciente
   */
  async obtenerActividadReciente(dias = 7) {
    try {
      // Esta es una consulta personalizada ya que no hay SP específico
      const expedientesResult = await executeProcedure('sp_ConsultarExpedientes', {});
      const indiciosResult = await executeProcedure('sp_ConsultarIndicios', {});

      const fechaLimite = new Date();
      fechaLimite.setDate(fechaLimite.getDate() - dias);

      const expedientesRecientes = expedientesResult.recordset?.filter(e => 
        new Date(e.FechaCreacion) >= fechaLimite
      ) || [];

      const indiciosRecientes = indiciosResult.recordset?.filter(i => 
        new Date(i.FechaRegistro) >= fechaLimite
      ) || [];

      return {
        success: true,
        data: {
          dias: dias,
          expedientesCreados: expedientesRecientes.length,
          indiciosRegistrados: indiciosRecientes.length,
          expedientes: expedientesRecientes.slice(0, 10),
          indicios: indiciosRecientes.slice(0, 10)
        }
      };
    } catch (error) {
      throw error;
    }
  }
}

export default new ReportesService();
