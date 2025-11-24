import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import dotenv from 'dotenv';
// import swaggerUi from 'swagger-ui-express';
// import { swaggerSpec } from './config/swagger.js';
import { getPool, closePool } from './config/database.js';
import { errorHandler, notFound } from './middleware/errorHandler.js';

// Rutas
import authRoutes from './routes/authRoutes.js';
import expedientesRoutes from './routes/expedientesRoutes.js';
import indiciosRoutes from './routes/indiciosRoutes.js';
import usuariosRoutes from './routes/usuariosRoutes.js';
import reportesRoutes from './routes/reportesRoutes.js';

// Cargar variables de entorno
dotenv.config();

// Crear aplicación Express
const app = express();
const PORT = process.env.PORT || 5001;

// Middleware
app.use(helmet());
app.use(cors({
  origin: process.env.CORS_ORIGIN || 'http://localhost:3000',
  credentials: true
}));
app.use(morgan('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Ruta de bienvenida
app.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'API DICRI - Sistema de Gestión de Evidencias',
    version: '1.0.0',
    endpoints: {
      api: process.env.API_PREFIX,
      docs: '/api-docs',
      health: '/health'
    }
  });
});

// Health check
app.get('/health', async (req, res) => {
  try {
    await getPool();
    res.json({
      success: true,
      status: 'healthy',
      database: 'connected',
      timestamp: new Date().toISOString()
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      status: 'unhealthy',
      database: 'disconnected',
      error: error.message,
      timestamp: new Date().toISOString()
    });
  }
});

// Documentación Swagger - TEMPORALMENTE DESHABILITADO
// app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerSpec, {
//   customCss: '.swagger-ui .topbar { display: none }',
//   customSiteTitle: 'DICRI API Documentation'
// }));

// Rutas de la API
const API_PREFIX = process.env.API_PREFIX || '/api/v1';
app.use(`${API_PREFIX}/auth`, authRoutes);
app.use(`${API_PREFIX}/expedientes`, expedientesRoutes);
app.use(`${API_PREFIX}/indicios`, indiciosRoutes);
app.use(`${API_PREFIX}/usuarios`, usuariosRoutes);
app.use(`${API_PREFIX}/reportes`, reportesRoutes);

// Manejo de errores
app.use(notFound);
app.use(errorHandler);

// Iniciar servidor
const server = app.listen(PORT, async () => {
  console.log('');
  console.log('=============================================');
  console.log('  DICRI - API de Gestión de Evidencias');
  console.log('=============================================');
  console.log('');
  console.log(`✅ Servidor corriendo en: http://localhost:${PORT}`);
  console.log(`✅ Health Check: http://localhost:${PORT}/health`);
  console.log(`✅ API Base URL: http://localhost:${PORT}${API_PREFIX}`);
  console.log('');
  
  try {
    await getPool();
    console.log('✅ Conexión a SQL Server establecida correctamente');
  } catch (error) {
    console.error('❌ Error conectando a la base de datos:', error.message);
  }
  
  console.log('');
  console.log('Presiona Ctrl+C para detener el servidor');
  console.log('');
});

// Manejo de cierre graceful
process.on('SIGTERM', async () => {
  console.log('SIGTERM recibido. Cerrando servidor...');
  server.close(async () => {
    console.log('Servidor HTTP cerrado');
    await closePool();
    process.exit(0);
  });
});

process.on('SIGINT', async () => {
  console.log('SIGINT recibido. Cerrando servidor...');
  server.close(async () => {
    console.log('Servidor HTTP cerrado');
    await closePool();
    process.exit(0);
  });
});

export default app;
