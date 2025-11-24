import { executeProcedure } from '../config/database.js';

class IndiciosService {
  async listarIndicios(filtros = {}) {
    try {
      const result = await executeProcedure('sp_ConsultarIndicios', {});
      return {
        success: true,
        data: result.recordset || [],
        total: result.recordset ? result.recordset.length : 0
      };
    } catch (error) {
      throw error;
    }
  }

  async listarIndiciosPorExpediente(idExpediente) {
    try {
      const result = await executeProcedure('sp_ConsultarIndiciosPorExpediente', {
        IdExpediente: idExpediente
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

  async obtenerIndicio(idIndicio) {
    try {
      const result = await executeProcedure('sp_ConsultarIndicios', {});
      const indicio = result.recordset?.find(i => i.IdIndicio === idIndicio);
      if (!indicio) {
        throw new Error('Indicio no encontrado');
      }
      return {
        success: true,
        data: indicio
      };
    } catch (error) {
      throw error;
    }
  }

  async crearIndicio(indicio) {
    try {
      const countResult = await executeProcedure('sp_ConsultarIndiciosPorExpediente', {
        IdExpediente: indicio.idExpediente
      });
      const count = countResult.recordset ? countResult.recordset.length : 0;
      const numeroIndicio = `IND-${String(count + 1).padStart(3, '0')}`;
      const result = await executeProcedure('sp_InsertarIndicio', {
        IdExpediente: indicio.idExpediente,
        NumeroIndicio: numeroIndicio,
        TipoIndicio: indicio.tipoIndicio,
        Descripcion: indicio.descripcion,
        Color: indicio.color || null,
        Tamano: indicio.tamano || null,
        Peso: indicio.peso || null,
        UnidadPeso: indicio.unidadPeso || 'kg',
        UbicacionHallazgo: indicio.ubicacionHallazgo,
        CoordenadasGPS: indicio.coordenadasGPS || null,
        EstadoConservacion: indicio.estadoConservacion || null,
        IdTecnicoRegistro: indicio.idTecnicoRegistro,
        FechaRecoleccion: indicio.fechaHallazgo || new Date(),
        Observaciones: indicio.observaciones || null,
        RutaFotografia: indicio.rutaFotografia || null
      });
      if (!result.recordset || result.recordset.length === 0) {
        throw new Error('Error al crear indicio');
      }
      return {
        success: true,
        message: 'Indicio creado exitosamente',
        data: result.recordset[0]
      };
    } catch (error) {
      throw error;
    }
  }

  async actualizarIndicio(idIndicio, datos) {
    try {
      const indicioActual = await this.obtenerIndicio(idIndicio);
      if (!indicioActual.success) {
        throw new Error('Indicio no encontrado');
      }
      const indicio = indicioActual.data;
      const result = await executeProcedure('sp_ActualizarIndicio', {
        IdIndicio: idIndicio,
        TipoIndicio: datos.tipoIndicio || indicio.TipoIndicio,
        Descripcion: datos.descripcion || indicio.Descripcion,
        Color: datos.color !== undefined ? datos.color : indicio.Color,
        Tamano: datos.tamano !== undefined ? datos.tamano : indicio.Tamano,
        Peso: datos.peso !== undefined ? datos.peso : indicio.Peso,
        UnidadPeso: datos.unidadPeso || indicio.UnidadPeso,
        UbicacionHallazgo: datos.ubicacionHallazgo || indicio.UbicacionHallazgo,
        CoordenadasGPS: datos.coordenadasGPS !== undefined ? datos.coordenadasGPS : indicio.CoordenadasGPS,
        EstadoConservacion: datos.estadoConservacion !== undefined ? datos.estadoConservacion : indicio.EstadoConservacion,
        FechaRecoleccion: datos.fechaHallazgo || indicio.FechaRecoleccion,
        Observaciones: datos.observaciones !== undefined ? datos.observaciones : indicio.Observaciones,
        RutaFotografia: datos.rutaFotografia !== undefined ? datos.rutaFotografia : indicio.RutaFotografia
      });
      return {
        success: true,
        message: 'Indicio actualizado exitosamente',
        data: result.recordset && result.recordset.length > 0 ? result.recordset[0] : null
      };
    } catch (error) {
      throw error;
    }
  }

  async eliminarIndicio(idIndicio, idUsuario) {
    try {
      await executeProcedure('sp_EliminarIndicio', {
        IdIndicio: idIndicio,
        IdUsuario: idUsuario
      });
      return {
        success: true,
        message: 'Indicio eliminado exitosamente'
      };
    } catch (error) {
      throw error;
    }
  }
}

export const indiciosService = new IndiciosService();
