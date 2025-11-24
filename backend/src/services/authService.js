import bcrypt from 'bcryptjs';
import { executeProcedure, executeQuery } from '../config/database.js';
import { generateToken } from '../middleware/auth.js';

/**
 * Servicio de autenticación de usuarios
 */
class AuthService {
  /**
   * Login de usuario
   * @param {string} usuario - Nombre de usuario
   * @param {string} contrasena - Contraseña
   * @returns {Promise<Object>} Usuario y token
   */
  async login(usuario, contrasena) {
    try {
      // Buscar usuario en la base de datos con su contraseña hasheada
      const result = await executeQuery(`
        SELECT 
          U.IdUsuario,
          U.Usuario,
          U.Nombre,
          U.Apellido,
          U.Email,
          U.Contrasena,
          U.Activo,
          U.IdRol,
          R.NombreRol
        FROM Usuarios U
        INNER JOIN Roles R ON U.IdRol = R.IdRol
        WHERE U.Usuario = @Usuario
      `, {
        Usuario: usuario
      });

      if (!result.recordset || result.recordset.length === 0) {
        throw new Error('Usuario o contraseña incorrectos');
      }

      const user = result.recordset[0];

      // Verificar si el usuario está activo
      if (!user.Activo) {
        throw new Error('Usuario inactivo');
      }

      // Verificar contraseña con bcrypt
      const passwordMatch = await bcrypt.compare(contrasena, user.Contrasena);
      if (!passwordMatch) {
        throw new Error('Usuario o contraseña incorrectos');
      }

      // Generar token JWT
      const token = generateToken({
        idUsuario: user.IdUsuario,
        usuario: user.Usuario,
        nombre: user.Nombre,
        apellido: user.Apellido,
        email: user.Email,
        idRol: user.IdRol,
        nombreRol: user.NombreRol
      });

      // Retornar usuario sin la contraseña
      return {
        success: true,
        message: 'Login exitoso',
        data: {
          user: {
            idUsuario: user.IdUsuario,
            usuario: user.Usuario,
            nombre: user.Nombre,
            apellido: user.Apellido,
            email: user.Email,
            idRol: user.IdRol,
            nombreRol: user.NombreRol
          },
          token
        }
      };
    } catch (error) {
      throw error;
    }
  }

  /**
   * Obtener información del usuario actual
   * @param {number} idUsuario - ID del usuario
   * @returns {Promise<Object>} Información del usuario
   */
  async getCurrentUser(idUsuario) {
    try {
      const result = await executeProcedure('sp_ConsultarUsuarios', {
        IdUsuario: idUsuario
      });

      if (!result.recordset || result.recordset.length === 0) {
        throw new Error('Usuario no encontrado');
      }

      const user = result.recordset[0];

      return {
        success: true,
        data: {
          idUsuario: user.IdUsuario,
          usuario: user.Usuario,
          nombre: user.Nombre,
          apellido: user.Apellido,
          email: user.Email,
          idRol: user.IdRol,
          nombreRol: user.NombreRol,
          activo: user.Activo,
          fechaCreacion: user.FechaCreacion
        }
      };
    } catch (error) {
      throw error;
    }
  }

  /**
   * Cambiar contraseña del usuario
   * @param {number} idUsuario - ID del usuario
   * @param {string} contrasenaActual - Contraseña actual
   * @param {string} contrasenaNueva - Nueva contraseña
   * @returns {Promise<Object>} Resultado de la operación
   */
  async changePassword(idUsuario, contrasenaActual, contrasenaNueva) {
    try {
      const result = await executeProcedure('sp_CambiarContrasenaUsuario', {
        IdUsuario: idUsuario,
        ContrasenaActual: contrasenaActual,
        ContrasenaNueva: contrasenaNueva
      });

      return {
        success: true,
        message: 'Contraseña actualizada exitosamente'
      };
    } catch (error) {
      throw error;
    }
  }
}

export const authService = new AuthService();
