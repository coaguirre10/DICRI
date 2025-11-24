import { expedientesService } from '../services/expedientesService.js';

class ExpedientesController {
  async listar(req, res, next) {
    try {
      const filtros = {
        idExpediente: req.query.idExpediente,
        estado: req.query.estado,
        idCreador: req.query.idCreador,
        fechaInicio: req.query.fechaInicio,
        fechaFin: req.query.fechaFin
      };
      const result = await expedientesService.listarExpedientes(filtros);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async obtenerPorId(req, res, next) {
    try {
      const idExpediente = parseInt(req.params.id);
      if (isNaN(idExpediente)) {
        return res.status(400).json({
          success: false,
          message: 'ID de expediente inválido'
        });
      }
      const result = await expedientesService.obtenerExpediente(idExpediente);
      res.status(200).json(result);
    } catch (error) {
      if (error.message === 'Expediente no encontrado') {
        return res.status(404).json({
          success: false,
          message: error.message
        });
      }
      next(error);
    }
  }

  async crear(req, res, next) {
    try {
      const { numeroExpediente, titulo, descripcion, fechaIncidente, lugarIncidente, tipoDelito, observaciones } = req.body;
      if (!numeroExpediente || !titulo || !descripcion) {
        return res.status(400).json({
          success: false,
          message: 'Número de expediente, título y descripción son requeridos'
        });
      }
      const expediente = {
        numeroExpediente,
        titulo,
        descripcion,
        fechaIncidente: fechaIncidente || new Date(),
        lugarIncidente: lugarIncidente || 'No especificado',
        tipoDelito: tipoDelito || 'General',
        observaciones: observaciones || null,
        idTecnicoRegistro: req.user.idUsuario
      };
      const result = await expedientesService.crearExpediente(expediente);
      res.status(201).json(result);
    } catch (error) {
      next(error);
    }
  }

  async actualizar(req, res, next) {
    try {
      const idExpediente = parseInt(req.params.id);
      if (isNaN(idExpediente)) {
        return res.status(400).json({
          success: false,
          message: 'ID de expediente inválido'
        });
      }
      const { numeroExpediente, titulo, descripcion, fechaApertura } = req.body;
      const datos = {
        numeroExpediente,
        titulo,
        descripcion,
        fechaApertura
      };
      const result = await expedientesService.actualizarExpediente(idExpediente, datos);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async eliminar(req, res, next) {
    try {
      const idExpediente = parseInt(req.params.id);
      if (isNaN(idExpediente)) {
        return res.status(400).json({
          success: false,
          message: 'ID de expediente inválido'
        });
      }
      const result = await expedientesService.eliminarExpediente(idExpediente);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async enviarRevision(req, res, next) {
    try {
      const idExpediente = parseInt(req.params.id);
      if (isNaN(idExpediente)) {
        return res.status(400).json({
          success: false,
          message: 'ID de expediente inválido'
        });
      }
      const result = await expedientesService.enviarARevision(idExpediente, req.user.idUsuario);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async aprobar(req, res, next) {
    try {
      const idExpediente = parseInt(req.params.id);
      if (isNaN(idExpediente)) {
        return res.status(400).json({
          success: false,
          message: 'ID de expediente inválido'
        });
      }
      const { comentarios } = req.body;
      const result = await expedientesService.aprobarExpediente(idExpediente, req.user.idUsuario, comentarios);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async rechazar(req, res, next) {
    try {
      const idExpediente = parseInt(req.params.id);
      if (isNaN(idExpediente)) {
        return res.status(400).json({
          success: false,
          message: 'ID de expediente inválido'
        });
      }
      const { comentarios } = req.body;
      if (!comentarios) {
        return res.status(400).json({
          success: false,
          message: 'Los comentarios son requeridos para rechazar un expediente'
        });
      }
      const result = await expedientesService.rechazarExpediente(idExpediente, req.user.idUsuario, comentarios);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async pendientesRevision(req, res, next) {
    try {
      const result = await expedientesService.obtenerPendientesRevision();
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }
}

export const expedientesController = new ExpedientesController();
