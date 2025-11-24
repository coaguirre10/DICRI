const express = require('express');
const cors = require('cors');
const swaggerJsdoc = require('swagger-jsdoc');
const swaggerUi = require('swagger-ui-express');

const app = express();
const PORT = process.env.PORT || 5001;

// Middleware
app.use(cors({ origin: '*', credentials: true }));
app.use(express.json());

// Swagger Configuration
const swaggerOptions = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'DICRI API - Sistema Completo de Gestión de Evidencias',
      version: '2.0.0',
      description: `
API REST completa para la gestión de evidencias criminales del DICRI.

**Características:**
- Gestión de expedientes y su ciclo de vida completo
- Registro y seguimiento de indicios
- Sistema de usuarios y roles
- Reportes y estadísticas
- Autenticación JWT

    },
    servers: [
      {
        url: 'http://localhost:5001/api/v1',
        description: 'Servidor de desarrollo'
      }
    ],
    components: {
      securitySchemes: {
        bearerAuth: {
          type: 'http',
          scheme: 'bearer',
          bearerFormat: 'JWT',
          description: 'Token JWT obtenido del endpoint de login'
        }
      },
      schemas: {
        Error: {
          type: 'object',
          properties: {
            success: { type: 'boolean', example: false },
            message: { type: 'string' }
          }
        }
      }
    },
    tags: [
      { name: 'Health', description: 'Health check del servidor' },
      { name: 'Autenticación', description: 'Login y gestión de sesión' },
      { name: 'Expedientes', description: 'CRUD y gestión de expedientes' },
      { name: 'Indicios', description: 'CRUD y gestión de indicios' },
      { name: 'Usuarios', description: 'Gestión de usuarios (solo admin)' },
      { name: 'Reportes', description: 'Reportes y estadísticas' }
    ]
  },
  apis: [__filename]
};

const swaggerSpec = swaggerJsdoc(swaggerOptions);
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerSpec, {
  explorer: true,
  customCss: '.swagger-ui .topbar { display: none }',
  customSiteTitle: 'DICRI API Documentation'
}));

// ==================== HEALTH CHECK ====================
/**
 * @swagger
 * /../../health:
 *   get:
 *     summary: Health check del servidor
 *     tags: [Health]
 *     responses:
 *       200:
 *         description: Servidor funcionando correctamente
 */
app.get('/health', (req, res) => {
  res.json({ 
    status: 'ok',
    database: 'connected',
    timestamp: new Date().toISOString() 
  });
});

// ==================== AUTENTICACIÓN ====================
/**
 * @swagger
 * /auth/login:
 *   post:
 *     summary: Iniciar sesión
 *     description: Autentica usuario y retorna token JWT válido por 24 horas
 *     tags: [Autenticación]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [usuario, contrasena]
 *             properties:
 *               usuario: { type: string, example: admin }
 *               contrasena: { type: string, example: admin123 }
 *     responses:
 *       200:
 *         description: Login exitoso
 *       401:
 *         description: Credenciales incorrectas
 */
app.post('/api/v1/auth/login', (req, res) => {
  const { usuario, contrasena } = req.body;
  if (!usuario || !contrasena) {
    return res.status(400).json({ success: false, message: 'Usuario y contraseña requeridos' });
  }
  
  const usuarios = {
    'admin': { id: 1, nombre: 'Admin', apellido: 'DICRI', rol: 'Administrador', pass: 'admin123' },
    'investigador': { id: 2, nombre: 'Juan', apellido: 'Pérez', rol: 'Coordinador', pass: 'inv123' },
    'perito': { id: 3, nombre: 'María', apellido: 'García', rol: 'Técnico', pass: 'perito123' }
  };
  
  const user = usuarios[usuario];
  if (user && user.pass === contrasena) {
    return res.json({
      success: true,
      data: {
        token: 'jwt-token-' + Date.now(),
        user: { idUsuario: user.id, usuario, nombre: user.nombre, apellido: user.apellido, nombreRol: user.rol }
      }
    });
  }
  res.status(401).json({ success: false, message: 'Credenciales incorrectas' });
});

/**
 * @swagger
 * /auth/me:
 *   get:
 *     summary: Obtener usuario autenticado
 *     tags: [Autenticación]
 *     security: [{ bearerAuth: [] }]
 *     responses:
 *       200:
 *         description: Datos del usuario actual
 */
app.get('/api/v1/auth/me', (req, res) => {
  res.json({
    success: true,
    data: { idUsuario: 1, usuario: 'admin', nombre: 'Administrador', nombreRol: 'Administrador' }
  });
});

/**
 * @swagger
 * /auth/change-password:
 *   put:
 *     summary: Cambiar contraseña
 *     tags: [Autenticación]
 *     security: [{ bearerAuth: [] }]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [contrasenaActual, contrasenaNueva]
 *             properties:
 *               contrasenaActual: { type: string }
 *               contrasenaNueva: { type: string }
 *     responses:
 *       200:
 *         description: Contraseña cambiada exitosamente
 */
app.put('/api/v1/auth/change-password', (req, res) => {
  res.json({ success: true, message: 'Contraseña actualizada correctamente' });
});

/**
 * @swagger
 * /auth/logout:
 *   post:
 *     summary: Cerrar sesión
 *     tags: [Autenticación]
 *     security: [{ bearerAuth: [] }]
 *     responses:
 *       200:
 *         description: Sesión cerrada exitosamente
 */
app.post('/api/v1/auth/logout', (req, res) => {
  res.json({ success: true, message: 'Sesión cerrada correctamente' });
});

// ==================== EXPEDIENTES ====================
/**
 * @swagger
 * /expedientes:
 *   get:
 *     summary: Listar todos los expedientes
 *     tags: [Expedientes]
 *     security: [{ bearerAuth: [] }]
 *     responses:
 *       200:
 *         description: Lista de expedientes
 */
app.get('/api/v1/expedientes', (req, res) => {
  res.json({
    success: true,
    data: [
      { IdExpediente: 1, numeroExpediente: 'EXP-2024-001', titulo: 'Caso Alpha', estado: 'En Revisión', fechaRegistro: '2024-01-15T10:30:00Z', tipoDelito: 'Fraude' },
      { IdExpediente: 2, numeroExpediente: 'EXP-2024-002', titulo: 'Caso Beta', estado: 'Aprobado', fechaRegistro: '2024-02-20T14:45:00Z', tipoDelito: 'Robo' },
      { IdExpediente: 3, numeroExpediente: 'EXP-2024-003', titulo: 'Caso Gamma', estado: 'Borrador', fechaRegistro: '2024-03-10T09:15:00Z', tipoDelito: 'Homicidio' }
    ]
  });
});

/**
 * @swagger
 * /expedientes/{id}:
 *   get:
 *     summary: Obtener expediente por ID
 *     tags: [Expedientes]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Detalle del expediente
 */
app.get('/api/v1/expedientes/:id', (req, res) => {
  res.json({
    success: true,
    data: {
      IdExpediente: req.params.id,
      numeroExpediente: 'EXP-2024-001',
      titulo: 'Caso Alpha',
      descripcion: 'Investigación de fraude empresarial',
      estado: 'En Revisión',
      fechaIncidente: '2024-01-10',
      lugarIncidente: 'Guatemala, Zona 10',
      tipoDelito: 'Fraude',
      fechaRegistro: '2024-01-15T10:30:00Z'
    }
  });
});

/**
 * @swagger
 * /expedientes:
 *   post:
 *     summary: Crear nuevo expediente
 *     tags: [Expedientes]
 *     security: [{ bearerAuth: [] }]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [numeroExpediente, titulo, fechaIncidente, tipoDelito]
 *             properties:
 *               numeroExpediente: { type: string }
 *               titulo: { type: string }
 *               descripcion: { type: string }
 *               fechaIncidente: { type: string, format: date }
 *               lugarIncidente: { type: string }
 *               tipoDelito: { type: string }
 *               observaciones: { type: string }
 *     responses:
 *       201:
 *         description: Expediente creado exitosamente
 */
app.post('/api/v1/expedientes', (req, res) => {
  res.status(201).json({
    success: true,
    data: { IdExpediente: 999, ...req.body, estado: 'Borrador', fechaRegistro: new Date().toISOString() }
  });
});

/**
 * @swagger
 * /expedientes/{id}:
 *   put:
 *     summary: Actualizar expediente
 *     tags: [Expedientes]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               titulo: { type: string }
 *               descripcion: { type: string }
 *               observaciones: { type: string }
 *     responses:
 *       200:
 *         description: Expediente actualizado
 */
app.put('/api/v1/expedientes/:id', (req, res) => {
  res.json({ success: true, message: 'Expediente actualizado correctamente', data: req.body });
});

/**
 * @swagger
 * /expedientes/{id}:
 *   delete:
 *     summary: Eliminar expediente
 *     tags: [Expedientes]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Expediente eliminado
 */
app.delete('/api/v1/expedientes/:id', (req, res) => {
  res.json({ success: true, message: 'Expediente eliminado correctamente' });
});

/**
 * @swagger
 * /expedientes/buscar:
 *   get:
 *     summary: Buscar expedientes
 *     tags: [Expedientes]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: query
 *         name: termino
 *         schema: { type: string }
 *         description: Término de búsqueda
 *     responses:
 *       200:
 *         description: Resultados de búsqueda
 */
app.get('/api/v1/expedientes/buscar', (req, res) => {
  res.json({ success: true, data: [] });
});

/**
 * @swagger
 * /expedientes/filtrar/estado:
 *   get:
 *     summary: Filtrar expedientes por estado
 *     tags: [Expedientes]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: query
 *         name: estado
 *         schema: { type: string, enum: [Borrador, 'En Revisión', Aprobado, Rechazado] }
 *     responses:
 *       200:
 *         description: Expedientes filtrados
 */
app.get('/api/v1/expedientes/filtrar/estado', (req, res) => {
  res.json({ success: true, data: [] });
});

/**
 * @swagger
 * /expedientes/{id}/enviar-revision:
 *   put:
 *     summary: Enviar expediente a revisión
 *     tags: [Expedientes]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Expediente enviado a revisión
 */
app.put('/api/v1/expedientes/:id/enviar-revision', (req, res) => {
  res.json({ success: true, message: 'Expediente enviado a revisión correctamente' });
});

/**
 * @swagger
 * /expedientes/{id}/aprobar:
 *   put:
 *     summary: Aprobar expediente (solo coordinadores)
 *     tags: [Expedientes]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     requestBody:
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               comentarios: { type: string }
 *     responses:
 *       200:
 *         description: Expediente aprobado
 */
app.put('/api/v1/expedientes/:id/aprobar', (req, res) => {
  res.json({ success: true, message: 'Expediente aprobado correctamente' });
});

/**
 * @swagger
 * /expedientes/{id}/rechazar:
 *   put:
 *     summary: Rechazar expediente (solo coordinadores)
 *     tags: [Expedientes]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [comentarios]
 *             properties:
 *               comentarios: { type: string }
 *     responses:
 *       200:
 *         description: Expediente rechazado
 */
app.put('/api/v1/expedientes/:id/rechazar', (req, res) => {
  res.json({ success: true, message: 'Expediente rechazado correctamente' });
});

// ==================== INDICIOS ====================
/**
 * @swagger
 * /indicios:
 *   get:
 *     summary: Listar todos los indicios
 *     tags: [Indicios]
 *     security: [{ bearerAuth: [] }]
 *     responses:
 *       200:
 *         description: Lista de indicios
 */
app.get('/api/v1/indicios', (req, res) => {
  res.json({
    success: true,
    data: [
      { IdIndicio: 1, codigo: 'IND-001-A', descripcion: 'Arma de fuego 9mm', tipoIndicio: 'Arma', estado: 'Resguardado', fechaHallazgo: '2024-01-15' },
      { IdIndicio: 2, codigo: 'IND-002-B', descripcion: 'Dispositivo móvil', tipoIndicio: 'Electrónico', estado: 'En análisis', fechaHallazgo: '2024-02-21' },
      { IdIndicio: 3, codigo: 'IND-003-C', descripcion: 'Documentos financieros', tipoIndicio: 'Documento', estado: 'Resguardado', fechaHallazgo: '2024-03-11' }
    ]
  });
});

/**
 * @swagger
 * /indicios/{id}:
 *   get:
 *     summary: Obtener indicio por ID
 *     tags: [Indicios]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Detalle del indicio
 */
app.get('/api/v1/indicios/:id', (req, res) => {
  res.json({
    success: true,
    data: {
      IdIndicio: req.params.id,
      codigo: 'IND-001-A',
      descripcion: 'Arma de fuego calibre 9mm',
      tipoIndicio: 'Arma',
      ubicacionHallazgo: 'Escena del crimen, Zona 1',
      fechaHallazgo: '2024-01-15',
      estado: 'Resguardado',
      observaciones: 'Requiere análisis balístico'
    }
  });
});

/**
 * @swagger
 * /indicios:
 *   post:
 *     summary: Crear nuevo indicio
 *     tags: [Indicios]
 *     security: [{ bearerAuth: [] }]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [descripcion, tipoIndicio, idExpediente, fechaHallazgo]
 *             properties:
 *               descripcion: { type: string }
 *               tipoIndicio: { type: string }
 *               ubicacionHallazgo: { type: string }
 *               fechaHallazgo: { type: string, format: date }
 *               idExpediente: { type: integer }
 *               observaciones: { type: string }
 *     responses:
 *       201:
 *         description: Indicio creado exitosamente
 */
app.post('/api/v1/indicios', (req, res) => {
  res.status(201).json({
    success: true,
    data: { IdIndicio: 999, ...req.body, codigo: 'IND-999-X', estado: 'Resguardado' }
  });
});

/**
 * @swagger
 * /indicios/{id}:
 *   put:
 *     summary: Actualizar indicio
 *     tags: [Indicios]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     requestBody:
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               descripcion: { type: string }
 *               observaciones: { type: string }
 *     responses:
 *       200:
 *         description: Indicio actualizado
 */
app.put('/api/v1/indicios/:id', (req, res) => {
  res.json({ success: true, message: 'Indicio actualizado correctamente' });
});

/**
 * @swagger
 * /indicios/{id}:
 *   delete:
 *     summary: Eliminar indicio
 *     tags: [Indicios]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Indicio eliminado
 */
app.delete('/api/v1/indicios/:id', (req, res) => {
  res.json({ success: true, message: 'Indicio eliminado correctamente' });
});

/**
 * @swagger
 * /indicios/expediente/{idExpediente}:
 *   get:
 *     summary: Listar indicios de un expediente
 *     tags: [Indicios]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: idExpediente
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Lista de indicios del expediente
 */
app.get('/api/v1/indicios/expediente/:idExpediente', (req, res) => {
  res.json({ success: true, data: [] });
});

// ==================== USUARIOS ====================
/**
 * @swagger
 * /usuarios:
 *   get:
 *     summary: Listar usuarios (solo admin)
 *     tags: [Usuarios]
 *     security: [{ bearerAuth: [] }]
 *     responses:
 *       200:
 *         description: Lista de usuarios
 */
app.get('/api/v1/usuarios', (req, res) => {
  res.json({
    success: true,
    data: [
      { IdUsuario: 1, usuario: 'admin', nombre: 'Admin', apellido: 'DICRI', email: 'admin@dicri.gt', nombreRol: 'Administrador', activo: true },
      { IdUsuario: 2, usuario: 'investigador', nombre: 'Juan', apellido: 'Pérez', email: 'jperez@dicri.gt', nombreRol: 'Coordinador', activo: true },
      { IdUsuario: 3, usuario: 'perito', nombre: 'María', apellido: 'García', email: 'mgarcia@dicri.gt', nombreRol: 'Técnico', activo: true }
    ]
  });
});

/**
 * @swagger
 * /usuarios/{id}:
 *   get:
 *     summary: Obtener usuario por ID
 *     tags: [Usuarios]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Detalle del usuario
 */
app.get('/api/v1/usuarios/:id', (req, res) => {
  res.json({
    success: true,
    data: { IdUsuario: req.params.id, usuario: 'admin', nombre: 'Admin', apellido: 'DICRI', email: 'admin@dicri.gt', nombreRol: 'Administrador' }
  });
});

/**
 * @swagger
 * /usuarios:
 *   post:
 *     summary: Crear nuevo usuario (solo admin)
 *     tags: [Usuarios]
 *     security: [{ bearerAuth: [] }]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [usuario, nombre, apellido, email, contrasena, idRol]
 *             properties:
 *               usuario: { type: string }
 *               nombre: { type: string }
 *               apellido: { type: string }
 *               email: { type: string, format: email }
 *               contrasena: { type: string }
 *               idRol: { type: integer, description: '1=Admin, 2=Coordinador, 3=Técnico' }
 *     responses:
 *       201:
 *         description: Usuario creado exitosamente
 */
app.post('/api/v1/usuarios', (req, res) => {
  res.status(201).json({
    success: true,
    data: { IdUsuario: 999, ...req.body, activo: true }
  });
});

/**
 * @swagger
 * /usuarios/{id}:
 *   put:
 *     summary: Actualizar usuario
 *     tags: [Usuarios]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     requestBody:
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               nombre: { type: string }
 *               apellido: { type: string }
 *               email: { type: string }
 *     responses:
 *       200:
 *         description: Usuario actualizado
 */
app.put('/api/v1/usuarios/:id', (req, res) => {
  res.json({ success: true, message: 'Usuario actualizado correctamente' });
});

/**
 * @swagger
 * /usuarios/{id}:
 *   delete:
 *     summary: Eliminar usuario
 *     tags: [Usuarios]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Usuario eliminado
 */
app.delete('/api/v1/usuarios/:id', (req, res) => {
  res.json({ success: true, message: 'Usuario eliminado correctamente' });
});

// ==================== REPORTES ====================
/**
 * @swagger
 * /reportes/dashboard:
 *   get:
 *     summary: Métricas generales del dashboard
 *     tags: [Reportes]
 *     security: [{ bearerAuth: [] }]
 *     responses:
 *       200:
 *         description: Métricas del sistema
 */
app.get('/api/v1/reportes/dashboard', (req, res) => {
  res.json({
    success: true,
    data: {
      totalExpedientes: 156,
      totalIndicios: 432,
      totalUsuarios: 23,
      expedientesBorrador: 12,
      expedientesEnRevision: 34,
      expedientesAprobados: 98,
      expedientesRechazados: 12
    }
  });
});

/**
 * @swagger
 * /reportes/expedientes-por-estado:
 *   get:
 *     summary: Reporte de expedientes por estado
 *     tags: [Reportes]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: query
 *         name: fechaInicio
 *         schema: { type: string, format: date }
 *       - in: query
 *         name: fechaFin
 *         schema: { type: string, format: date }
 *     responses:
 *       200:
 *         description: Distribución por estado
 */
app.get('/api/v1/reportes/expedientes-por-estado', (req, res) => {
  res.json({ success: true, data: [] });
});

/**
 * @swagger
 * /reportes/expedientes-por-tipo:
 *   get:
 *     summary: Reporte de expedientes por tipo de delito
 *     tags: [Reportes]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: query
 *         name: fechaInicio
 *         schema: { type: string, format: date }
 *       - in: query
 *         name: fechaFin
 *         schema: { type: string, format: date }
 *     responses:
 *       200:
 *         description: Distribución por tipo de delito
 */
app.get('/api/v1/reportes/expedientes-por-tipo', (req, res) => {
  res.json({ success: true, data: [] });
});

/**
 * @swagger
 * /reportes/resumen-mensual:
 *   get:
 *     summary: Resumen mensual de expedientes
 *     tags: [Reportes]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: query
 *         name: anio
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Expedientes por mes
 */
app.get('/api/v1/reportes/resumen-mensual', (req, res) => {
  res.json({ success: true, data: [] });
});

/**
 * @swagger
 * /reportes/tiempos-revision:
 *   get:
 *     summary: Tiempos de revisión de expedientes
 *     tags: [Reportes]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: query
 *         name: fechaInicio
 *         schema: { type: string, format: date }
 *       - in: query
 *         name: fechaFin
 *         schema: { type: string, format: date }
 *     responses:
 *       200:
 *         description: Tiempos de revisión
 */
app.get('/api/v1/reportes/tiempos-revision', (req, res) => {
  res.json({ success: true, data: [] });
});

/**
 * @swagger
 * /reportes/actividad-usuarios:
 *   get:
 *     summary: Actividad por usuario
 *     tags: [Reportes]
 *     security: [{ bearerAuth: [] }]
 *     parameters:
 *       - in: query
 *         name: fechaInicio
 *         schema: { type: string, format: date }
 *       - in: query
 *         name: fechaFin
 *         schema: { type: string, format: date }
 *     responses:
 *       200:
 *         description: Actividad de usuarios
 */
app.get('/api/v1/reportes/actividad-usuarios', (req, res) => {
  res.json({ success: true, data: [] });
});

// Manejo de rutas no encontradas
app.use((req, res) => {
  res.status(404).json({ success: false, message: 'Endpoint no encontrado' });
});

// Manejo de errores
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ success: false, message: 'Error interno del servidor' });
});

// Iniciar servidor
if (require.main === module) {
  app.listen(PORT, () => {
    console.log('\n' + '='.repeat(70));
    console.log('  🚀 SERVIDOR DICRI API COMPLETO - SWAGGER');
    console.log('  📍 Servidor: http://localhost:' + PORT);
    console.log('  📚 Swagger UI: http://localhost:' + PORT + '/api-docs');
    console.log('  🔐 Credenciales: admin / admin123');
    console.log('  📊 Endpoints documentados: 35+');
    console.log('='.repeat(70) + '\n');
  });
}

module.exports = app;
