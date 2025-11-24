import swaggerJsdoc from 'swagger-jsdoc';

const options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'DICRI - API de Gestión de Evidencias',
      version: '1.0.0',
      description: 'API REST para el Sistema de Gestión de Evidencias de la DICRI. Permite gestionar expedientes, indicios, usuarios y generar reportes.',
      contact: {
        name: 'Equipo DICRI',
        email: 'soporte@dicri.gt',
      },
    },
    servers: [
      {
        url: 'http://localhost:5001/api/v1',
        description: 'Servidor de desarrollo',
      },
      {
        url: 'https://api.dicri.gt/api/v1',
        description: 'Servidor de producción',
      },
    ],
    components: {
      securitySchemes: {
        bearerAuth: {
          type: 'http',
          scheme: 'bearer',
          bearerFormat: 'JWT',
          description: 'Ingrese el token JWT obtenido del endpoint de login',
        },
      },
      schemas: {
        Error: {
          type: 'object',
          properties: {
            success: {
              type: 'boolean',
              example: false,
            },
            message: {
              type: 'string',
              example: 'Mensaje de error',
            },
            error: {
              type: 'string',
              example: 'Detalles del error',
            },
          },
        },
        Usuario: {
          type: 'object',
          properties: {
            idUsuario: {
              type: 'integer',
              example: 1,
            },
            usuario: {
              type: 'string',
              example: 'admin',
            },
            nombre: {
              type: 'string',
              example: 'Juan',
            },
            apellido: {
              type: 'string',
              example: 'Pérez',
            },
            email: {
              type: 'string',
              example: 'juan.perez@dicri.gt',
            },
            idRol: {
              type: 'integer',
              example: 1,
            },
            nombreRol: {
              type: 'string',
              example: 'Administrador',
            },
            activo: {
              type: 'boolean',
              example: true,
            },
            fechaCreacion: {
              type: 'string',
              format: 'date-time',
              example: '2024-01-15T10:30:00Z',
            },
          },
        },
        Expediente: {
          type: 'object',
          properties: {
            idExpediente: {
              type: 'integer',
              example: 1,
            },
            numeroExpediente: {
              type: 'string',
              example: 'EXP-2024-001',
            },
            titulo: {
              type: 'string',
              example: 'Caso de robo',
            },
            descripcion: {
              type: 'string',
              example: 'Descripción detallada del expediente',
            },
            fechaApertura: {
              type: 'string',
              format: 'date',
              example: '2024-01-15',
            },
            estado: {
              type: 'string',
              enum: ['Borrador', 'En Revisión', 'Aprobado', 'Rechazado', 'Cerrado'],
              example: 'Borrador',
            },
            idCreador: {
              type: 'integer',
              example: 1,
            },
            nombreCreador: {
              type: 'string',
              example: 'Juan Pérez',
            },
          },
        },
        Indicio: {
          type: 'object',
          properties: {
            idIndicio: {
              type: 'integer',
              example: 1,
            },
            descripcion: {
              type: 'string',
              example: 'Arma blanca encontrada en la escena',
            },
            tipoIndicio: {
              type: 'string',
              example: 'Arma',
            },
            ubicacionHallazgo: {
              type: 'string',
              example: 'Calle Principal #123',
            },
            fechaHallazgo: {
              type: 'string',
              format: 'date-time',
              example: '2024-01-15T14:30:00Z',
            },
            estado: {
              type: 'string',
              enum: ['En Custodia', 'En Análisis', 'Analizado', 'Devuelto'],
              example: 'En Custodia',
            },
            idExpediente: {
              type: 'integer',
              example: 1,
            },
          },
        },
      },
    },
    security: [
      {
        bearerAuth: [],
      },
    ],
  },
  apis: ['./src/routes/*.js'], // Path a los archivos de rutas
};

export const swaggerSpec = swaggerJsdoc(options);
