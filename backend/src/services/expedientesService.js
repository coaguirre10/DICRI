import { executeProcedure } from '../config/database.js';

class ExpedientesService {
  async listarExpedientes(filtros = {}) {
    try {
      const result = await executeProcedure('sp_ConsultarExpedientes', {});
      return {
        success: true,
        data: result.recordset || [],
        total: result.recordset ? result.recordset.length : 0
      };
    } catch (error) {
      throw error;
    }
  }

  async obtenerExpediente(idExpediente) {
    try {
      const result = await executeProcedure('sp_ConsultarDetalleExpediente', {
        IdExpediente: idExpediente
      });
      if (!result.recordset || result.recordset.length === 0) {
        throw new Error('Expediente no encontrado');
      }
      return {
        success: true,
        data: result.recordset[0]
      };
    } catch (error) {
      throw error;
    }
  }

  async crearExpediente(expediente) {
    try {
      const result = await executeProcedure('sp_InsertarExpediente', {
        NumeroExpediente: expediente.numeroExpediente,
        Titulo: expediente.titulo,
        Descripcion: expediente.descripcion,
        FechaIncidente: expediente.fechaIncidente || new Date(),
        LugarIncidente: expediente.lugarIncidente || 'No especificado',
        TipoDelito: expediente.tipoDelito || 'General',
        IdTecnicoRegistro: expediente.idTecnicoRegistro,
        Observaciones: expediente.observaciones || null
      });
      if (!result.recordset || result.recordset.length === 0) {
        throw new Error('Error al crear expediente');
      }
      return {
        success: true,
        message: 'Expediente creado exitosamente',
        data: result.recordset[0]
      };
    } catch (error) {
      throw error;
    }
  }

  async actualizarExpediente(idExpediente, datos) {
    try {
      const result = await executeProcedure('sp_ActualizarExpediente', {
        IdExpediente: idExpediente,
        NumeroExpediente: datos.numeroExpediente,
        Titulo: datos.titulo,
        Descripcion: datos.descripcion,
        FechaApertura: datos.fechaApertura
      });
      return {
        success: true,
        message: 'Expediente actualizado exitosamente',
        data: result.recordset && result.recordset.length > 0 ? result.recordset[0] : null
      };
    } catch (error) {
      throw error;
    }
  }

  async eliminarExpediente(idExpediente) {
    try {
      await executeProcedure('sp_EliminarExpediente', {
        IdExpediente: idExpediente
      });
      return {
        success: true,
        message: 'Expediente eliminado exitosamente'
      };
    } catch (error) {
      throw error;
    }
  }

  async enviarARevision(idExpediente, idUsuario) {
    try {
      await executeProcedure('sp_EnviarExpedienteARevision', {
        IdExpediente: idExpediente,
        IdTecnico: idUsuario
      });
      return {
        success: true,
        message: 'Expediente enviado a revisión exitosamente'
      };
    } catch (error) {
      throw error;
    }
  }

  async aprobarExpediente(idExpediente, idRevisor, comentarios) {
    try {
      await executeProcedure('sp_AprobarExpediente', {
        IdExpediente: idExpediente,
        IdCoordinador: idRevisor,
        Observaciones: comentarios || null
      });
      return {
        success: true,
        message: 'Expediente aprobado exitosamente'
      };
    } catch (error) {
      throw error;
    }
  }

  async rechazarExpediente(idExpediente, idRevisor, comentarios) {
    try {
      await executeProcedure('sp_RechazarExpediente', {
        IdExpediente: idExpediente,
        IdCoordinador: idRevisor,
        Justificacion: comentarios
      });
      return {
        success: true,
        message: 'Expediente rechazado exitosamente'
      };
    } catch (error) {
      throw error;
    }
  }

  async obtenerPendientesRevision() {
    try {
      const result = await executeProcedure('sp_ConsultarExpedientesPendientesRevision', {});
      return {
        success: true,
        data: result.recordset || [],
        total: result.recordset ? result.recordset.length : 0
      };
    } catch (error) {
      throw error;
    }
  }
}

export const expedientesService = new ExpedientesService();
