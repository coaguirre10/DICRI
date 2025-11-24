import usuariosService from '../services/usuariosService.js';

/**
 * Controlador para gestión de usuarios
 */
class UsuariosController {
  /**
   * Listar todos los usuarios
   */
  async listar(req, res, next) {
    try {
      const result = await usuariosService.listarUsuarios();
      res.json(result);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Obtener usuario por ID
   */
  async obtenerPorId(req, res, next) {
    try {
      const idUsuario = parseInt(req.params.id);
      
      if (isNaN(idUsuario)) {
        return res.status(400).json({
          success: false,
          message: 'ID de usuario inválido'
        });
      }

      const result = await usuariosService.obtenerUsuario(idUsuario);
      res.json(result);
    } catch (error) {
      if (error.message === 'Usuario no encontrado') {
        return res.status(404).json({
          success: false,
          message: error.message
        });
      }
      next(error);
    }
  }

  /**
   * Crear nuevo usuario
   */
  async crear(req, res, next) {
    try {
      const { usuario, contrasena, nombre, apellido, email, telefono, idRol } = req.body;

      // Validaciones
      if (!usuario || !contrasena || !nombre || !apellido || !email || !idRol) {
        return res.status(400).json({
          success: false,
          message: 'Faltan campos requeridos: usuario, contrasena, nombre, apellido, email, idRol'
        });
      }

      // Validar formato de email
      const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
      if (!emailRegex.test(email)) {
        return res.status(400).json({
          success: false,
          message: 'Formato de email inválido'
        });
      }

      // Validar longitud de contraseña
      if (contrasena.length < 6) {
        return res.status(400).json({
          success: false,
          message: 'La contraseña debe tener al menos 6 caracteres'
        });
      }

      const result = await usuariosService.crearUsuario({
        usuario,
        contrasena,
        nombre,
        apellido,
        email,
        telefono,
        idRol
      });

      res.status(201).json(result);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Actualizar usuario
   */
  async actualizar(req, res, next) {
    try {
      const idUsuario = parseInt(req.params.id);
      
      if (isNaN(idUsuario)) {
        return res.status(400).json({
          success: false,
          message: 'ID de usuario inválido'
        });
      }

      const { nombre, apellido, email, telefono, idRol, contrasena } = req.body;

      // Validar que al menos un campo esté presente
      if (!nombre && !apellido && !email && !telefono && !idRol && !contrasena) {
        return res.status(400).json({
          success: false,
          message: 'Debe proporcionar al menos un campo para actualizar'
        });
      }

      // Validar formato de email si se proporciona
      if (email) {
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        if (!emailRegex.test(email)) {
          return res.status(400).json({
            success: false,
            message: 'Formato de email inválido'
          });
        }
      }

      // Validar longitud de contraseña si se proporciona
      if (contrasena && contrasena.length < 6) {
        return res.status(400).json({
          success: false,
          message: 'La contraseña debe tener al menos 6 caracteres'
        });
      }

      const result = await usuariosService.actualizarUsuario(idUsuario, {
        nombre,
        apellido,
        email,
        telefono,
        idRol,
        contrasena
      });

      res.json(result);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Eliminar (desactivar) usuario
   */
  async eliminar(req, res, next) {
    try {
      const idUsuario = parseInt(req.params.id);
      
      if (isNaN(idUsuario)) {
        return res.status(400).json({
          success: false,
          message: 'ID de usuario inválido'
        });
      }

      // No permitir que un usuario se elimine a sí mismo
      if (idUsuario === req.user.idUsuario) {
        return res.status(400).json({
          success: false,
          message: 'No puede eliminar su propio usuario'
        });
      }

      const result = await usuariosService.eliminarUsuario(
        idUsuario,
        req.user.idUsuario
      );

      res.json(result);
    } catch (error) {
      next(error);
    }
  }
}

export const usuariosController = new UsuariosController();
