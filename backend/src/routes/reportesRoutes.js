import express from 'express';
import { reportesController } from '../controllers/reportesController.js';
import { verifyToken, verifyRoles } from '../middleware/auth.js';

const router = express.Router();

/**
 * @swagger
 * /reportes/dashboard:
 *   get:
 *     summary: Obtener métricas generales del dashboard
 *     tags: [Reportes]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Métricas obtenidas exitosamente
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                 data:
 *                   type: object
 *                   properties:
 *                     totalExpedientes:
 *                       type: integer
 *                     totalIndicios:
 *                       type: integer
 *                     totalUsuarios:
 *                       type: integer
 */
router.get('/dashboard', verifyToken, verifyRoles(['Coordinador', 'Administrador']), reportesController.obtenerDashboard);

/**
 * @swagger
 * /reportes/expedientes-por-estado:
 *   get:
 *     summary: Obtener expedientes agrupados por estado
 *     tags: [Reportes]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Expedientes por estado obtenidos exitosamente
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                 data:
 *                   type: array
 *                   items:
 *                     type: object
 *                     properties:
 *                       Estado:
 *                         type: string
 *                       Cantidad:
 *                         type: integer
 */
router.get('/expedientes-por-estado', verifyToken, verifyRoles(['Coordinador', 'Administrador']), reportesController.obtenerExpedientesPorEstado);

/**
 * @swagger
 * /reportes/tipos-indicios:
 *   get:
 *     summary: Obtener estadísticas de tipos de indicios
 *     tags: [Reportes]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Estadísticas obtenidas exitosamente
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                 data:
 *                   type: array
 *                   items:
 *                     type: object
 *                     properties:
 *                       TipoIndicio:
 *                         type: string
 *                       Cantidad:
 *                         type: integer
 *                       Porcentaje:
 *                         type: number
 */
router.get('/tipos-indicios', verifyToken, verifyRoles(['Coordinador', 'Administrador']), reportesController.obtenerEstadisticasTiposIndicios);

/**
 * @swagger
 * /reportes/mensual:
 *   get:
 *     summary: Obtener reporte mensual de expedientes
 *     tags: [Reportes]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: anio
 *         required: true
 *         schema:
 *           type: integer
 *         description: Año del reporte
 *         example: 2025
 *       - in: query
 *         name: mes
 *         required: true
 *         schema:
 *           type: integer
 *           minimum: 1
 *           maximum: 12
 *         description: Mes del reporte (1-12)
 *         example: 11
 *     responses:
 *       200:
 *         description: Reporte mensual obtenido exitosamente
 *       400:
 *         description: Parámetros inválidos
 */
router.get('/mensual', verifyToken, verifyRoles(['Coordinador', 'Administrador']), reportesController.obtenerReporteMensual);

/**
 * @swagger
 * /reportes/revisiones-coordinadores:
 *   get:
 *     summary: Obtener estadísticas de revisiones por coordinador
 *     tags: [Reportes]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Estadísticas obtenidas exitosamente
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                 data:
 *                   type: array
 *                   items:
 *                     type: object
 *                     properties:
 *                       Coordinador:
 *                         type: string
 *                       TotalRevisiones:
 *                         type: integer
 *                       Aprobadas:
 *                         type: integer
 *                       Rechazadas:
 *                         type: integer
 */
router.get('/revisiones-coordinadores', verifyToken, verifyRoles(['Coordinador', 'Administrador']), reportesController.obtenerEstadisticasRevisiones);

/**
 * @swagger
 * /reportes/actividad-reciente:
 *   get:
 *     summary: Obtener actividad reciente del sistema
 *     tags: [Reportes]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: dias
 *         schema:
 *           type: integer
 *           default: 7
 *         description: Número de días hacia atrás (1-365)
 *     responses:
 *       200:
 *         description: Actividad reciente obtenida exitosamente
 */
router.get('/actividad-reciente', verifyToken, verifyRoles(['Coordinador', 'Administrador']), reportesController.obtenerActividadReciente);

export default router;
