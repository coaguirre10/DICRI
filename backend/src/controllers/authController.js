import { authService } from '../services/authService.js';

/**
 * Controlador de autenticación
 */
class AuthController {
  /**
   * Login de usuario
   * POST /api/v1/auth/login
   */
  async login(req, res, next) {
    try {
      const { usuario, contrasena } = req.body;

      // Validar campos requeridos
      if (!usuario || !contrasena) {
        return res.status(400).json({
          success: false,
          message: 'Usuario y contraseña son requeridos'
        });
      }

      const result = await authService.login(usuario, contrasena);
      
      res.status(200).json(result);
    } catch (error) {
      if (error.message === 'Usuario o contraseña incorrectos' || 
          error.message === 'Usuario inactivo') {
        return res.status(401).json({
          success: false,
          message: error.message
        });
      }
      
      next(error);
    }
  }

  /**
   * Obtener usuario actual
   * GET /api/v1/auth/me
   */
  async getCurrentUser(req, res, next) {
    try {
      const result = await authService.getCurrentUser(req.user.idUsuario);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Cambiar contraseña
   * POST /api/v1/auth/change-password
   */
  async changePassword(req, res, next) {
    try {
      const { contrasenaActual, contrasenaNueva } = req.body;

      if (!contrasenaActual || !contrasenaNueva) {
        return res.status(400).json({
          success: false,
          message: 'Contraseña actual y nueva son requeridas'
        });
      }

      if (contrasenaNueva.length < 6) {
        return res.status(400).json({
          success: false,
          message: 'La contraseña debe tener al menos 6 caracteres'
        });
      }

      const result = await authService.changePassword(
        req.user.idUsuario,
        contrasenaActual,
        contrasenaNueva
      );

      res.status(200).json(result);
    } catch (error) {
      if (error.message === 'Contraseña actual incorrecta') {
        return res.status(401).json({
          success: false,
          message: error.message
        });
      }
      next(error);
    }
  }

  /**
   * Logout de usuario
   * POST /api/v1/auth/logout
   */
  async logout(req, res) {
    // En un sistema con JWT stateless, el logout se maneja en el cliente
    // eliminando el token. Aquí solo confirmamos la acción.
    res.status(200).json({
      success: true,
      message: 'Logout exitoso'
    });
  }
}

export const authController = new AuthController();
