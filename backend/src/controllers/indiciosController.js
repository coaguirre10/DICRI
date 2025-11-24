import { indiciosService } from '../services/indiciosService.js';

/**
 * Controlador de indicios
 */
class IndiciosController {
  /**
   * Listar indicios
   * GET /api/v1/indicios
   */
  async listar(req, res, next) {
    try {
      const filtros = {
        idExpediente: req.query.idExpediente,
        estado: req.query.estado,
        tipoIndicio: req.query.tipoIndicio
      };

      const result = await indiciosService.listarIndicios(filtros);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Listar indicios por expediente
   * GET /api/v1/indicios/expediente/:idExpediente
   */
  async listarPorExpediente(req, res, next) {
    try {
      const idExpediente = parseInt(req.params.idExpediente);

      if (isNaN(idExpediente)) {
        return res.status(400).json({
          success: false,
          message: 'ID de expediente inválido'
        });
      }

      const result = await indiciosService.listarIndiciosPorExpediente(idExpediente);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Obtener indicio por ID
   * GET /api/v1/indicios/:id
   */
  async obtenerPorId(req, res, next) {
    try {
      const idIndicio = parseInt(req.params.id);

      if (isNaN(idIndicio)) {
        return res.status(400).json({
          success: false,
          message: 'ID de indicio inválido'
        });
      }

      const result = await indiciosService.obtenerIndicio(idIndicio);
      res.status(200).json(result);
    } catch (error) {
      if (error.message === 'Indicio no encontrado') {
        return res.status(404).json({
          success: false,
          message: error.message
        });
      }
      next(error);
    }
  }

  /**
   * Crear indicio
   * POST /api/v1/indicios
   */
  async crear(req, res, next) {
    try {
      const { 
        descripcion, 
        tipoIndicio, 
        ubicacionHallazgo, 
        fechaHallazgo, 
        idExpediente 
      } = req.body;

      // Validaciones
      if (!descripcion || !tipoIndicio || !ubicacionHallazgo || !idExpediente) {
        return res.status(400).json({
          success: false,
          message: 'Descripción, tipo de indicio, ubicación y expediente son requeridos'
        });
      }

      const indicio = {
        descripcion,
        tipoIndicio,
        ubicacionHallazgo,
        fechaHallazgo: fechaHallazgo || new Date().toISOString(),
        idExpediente,
        idTecnicoRegistro: req.user.idUsuario
      };

      const result = await indiciosService.crearIndicio(indicio);
      res.status(201).json(result);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Actualizar indicio
   * PUT /api/v1/indicios/:id
   */
  async actualizar(req, res, next) {
    try {
      const idIndicio = parseInt(req.params.id);

      if (isNaN(idIndicio)) {
        return res.status(400).json({
          success: false,
          message: 'ID de indicio inválido'
        });
      }

      const { 
        descripcion, 
        tipoIndicio, 
        ubicacionHallazgo, 
        fechaHallazgo,
        estado
      } = req.body;

      const datos = {
        descripcion,
        tipoIndicio,
        ubicacionHallazgo,
        fechaHallazgo,
        estado
      };

      const result = await indiciosService.actualizarIndicio(idIndicio, datos);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Eliminar indicio
   * DELETE /api/v1/indicios/:id
   */
  async eliminar(req, res, next) {
    try {
      const idIndicio = parseInt(req.params.id);

      if (isNaN(idIndicio)) {
        return res.status(400).json({
          success: false,
          message: 'ID de indicio inválido'
        });
      }

      const result = await indiciosService.eliminarIndicio(idIndicio, req.user.idUsuario);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }
}

export const indiciosController = new IndiciosController();
