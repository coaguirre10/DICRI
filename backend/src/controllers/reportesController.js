import reportesService from '../services/reportesService.js';

/**
 * Controlador para reportes y estadísticas
 */
class ReportesController {
  /**
   * Obtener métricas del dashboard
   */
  async obtenerDashboard(req, res, next) {
    try {
      const result = await reportesService.obtenerDashboard();
      res.json(result);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Obtener expedientes agrupados por estado
   */
  async obtenerExpedientesPorEstado(req, res, next) {
    try {
      const result = await reportesService.obtenerExpedientesPorEstado();
      res.json(result);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Obtener estadísticas de tipos de indicios
   */
  async obtenerEstadisticasTiposIndicios(req, res, next) {
    try {
      const result = await reportesService.obtenerEstadisticasTiposIndicios();
      res.json(result);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Obtener reporte mensual
   */
  async obtenerReporteMensual(req, res, next) {
    try {
      const anio = parseInt(req.query.anio);
      const mes = parseInt(req.query.mes);

      // Validaciones
      if (!anio || !mes) {
        return res.status(400).json({
          success: false,
          message: 'Los parámetros anio y mes son requeridos'
        });
      }

      if (isNaN(anio) || isNaN(mes)) {
        return res.status(400).json({
          success: false,
          message: 'Los parámetros anio y mes deben ser números válidos'
        });
      }

      if (mes < 1 || mes > 12) {
        return res.status(400).json({
          success: false,
          message: 'El mes debe estar entre 1 y 12'
        });
      }

      if (anio < 2000 || anio > 2100) {
        return res.status(400).json({
          success: false,
          message: 'El año debe estar entre 2000 y 2100'
        });
      }

      const result = await reportesService.obtenerReporteMensual(anio, mes);
      res.json(result);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Obtener estadísticas de revisiones por coordinador
   */
  async obtenerEstadisticasRevisiones(req, res, next) {
    try {
      const result = await reportesService.obtenerEstadisticasRevisionesPorCoordinador();
      res.json(result);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Obtener actividad reciente
   */
  async obtenerActividadReciente(req, res, next) {
    try {
      const dias = req.query.dias ? parseInt(req.query.dias) : 7;

      if (isNaN(dias) || dias < 1 || dias > 365) {
        return res.status(400).json({
          success: false,
          message: 'El parámetro dias debe ser un número entre 1 y 365'
        });
      }

      const result = await reportesService.obtenerActividadReciente(dias);
      res.json(result);
    } catch (error) {
      next(error);
    }
  }
}

export const reportesController = new ReportesController();
