import { executeProcedure } from '../config/database.js';
import bcrypt from 'bcryptjs';

class UsuariosService {
  /**
   * Listar todos los usuarios
   * @returns {Promise<Object>} Lista de usuarios
   */
  async listarUsuarios() {
    try {
      const result = await executeProcedure('sp_ConsultarUsuarios', {});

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
   * Obtener usuario por ID
   * @param {number} idUsuario - ID del usuario
   * @returns {Promise<Object>} Usuario encontrado
   */
  async obtenerUsuario(idUsuario) {
    try {
      const result = await executeProcedure('sp_ConsultarUsuarios', {});
      
      const usuario = result.recordset?.find(u => u.IdUsuario === idUsuario);
      
      if (!usuario) {
        throw new Error('Usuario no encontrado');
      }

      // No retornar la contraseña
      delete usuario.Contrasena;

      return {
        success: true,
        data: usuario
      };
    } catch (error) {
      throw error;
    }
  }

  /**
   * Crear nuevo usuario
   * @param {Object} usuario - Datos del usuario
   * @returns {Promise<Object>} Usuario creado
   */
  async crearUsuario(usuario) {
    try {
      // Encriptar contraseña
      const hashedPassword = await bcrypt.hash(usuario.contrasena, 10);

      const result = await executeProcedure('sp_InsertarUsuario', {
        Usuario: usuario.usuario,
        Contrasena: hashedPassword,
        Nombre: usuario.nombre,
        Apellido: usuario.apellido,
        Email: usuario.email,
        Telefono: usuario.telefono || null,
        IdRol: usuario.idRol
      });

      if (!result.recordset || result.recordset.length === 0) {
        throw new Error('Error al crear usuario');
      }

      return {
        success: true,
        message: 'Usuario creado exitosamente',
        data: result.recordset[0]
      };
    } catch (error) {
      throw error;
    }
  }

  /**
   * Actualizar usuario
   * @param {number} idUsuario - ID del usuario
   * @param {Object} datos - Datos a actualizar
   * @returns {Promise<Object>} Usuario actualizado
   */
  async actualizarUsuario(idUsuario, datos) {
    try {
      // Obtener datos actuales del usuario
      const usuarioActual = await this.obtenerUsuario(idUsuario);
      const current = usuarioActual.data;

      const params = {
        IdUsuario: idUsuario,
        Nombre: datos.nombre || current.Nombre,
        Apellido: datos.apellido || current.Apellido,
        Email: datos.email || current.Email,
        Telefono: datos.telefono !== undefined ? datos.telefono : current.Telefono,
        IdRol: datos.idRol || current.IdRol,
        Activo: datos.activo !== undefined ? datos.activo : current.Activo
      };

      const result = await executeProcedure('sp_ActualizarUsuario', params);

      if (!result.recordset || result.recordset.length === 0) {
        throw new Error('Error al actualizar usuario');
      }

      return {
        success: true,
        message: 'Usuario actualizado exitosamente',
        data: result.recordset[0]
      };
    } catch (error) {
      throw error;
    }
  }

  /**
   * Eliminar (desactivar) usuario
   * @param {number} idUsuario - ID del usuario
   * @param {number} idUsuarioEliminador - ID del usuario que realiza la eliminación
   * @returns {Promise<Object>} Confirmación
   */
  async eliminarUsuario(idUsuario, idUsuarioEliminador) {
    try {
      await executeProcedure('sp_EliminarUsuario', {
        IdUsuario: idUsuario
      });

      return {
        success: true,
        message: 'Usuario desactivado exitosamente'
      };
    } catch (error) {
      throw error;
    }
  }
}

export default new UsuariosService();
