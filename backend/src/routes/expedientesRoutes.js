import express from 'express';
import { expedientesController } from '../controllers/expedientesController.js';
import { verifyToken, verifyRoles } from '../middleware/auth.js';

const router = express.Router();

/**
 * @swagger
 * /expedientes:
 *   get:
 *     summary: Listar expedientes
 *     tags: [Expedientes]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: estado
 *         schema:
 *           type: string
 *           enum: [Borrador, En Revisión, Aprobado, Rechazado, Cerrado]
 *         description: Filtrar por estado
 *       - in: query
 *         name: idCreador
 *         schema:
 *           type: integer
 *         description: Filtrar por ID del creador
 *       - in: query
 *         name: fechaInicio
 *         schema:
 *           type: string
 *           format: date
 *         description: Fecha inicio del rango
 *       - in: query
 *         name: fechaFin
 *         schema:
 *           type: string
 *           format: date
 *         description: Fecha fin del rango
 *     responses:
 *       200:
 *         description: Lista de expedientes
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 data:
 *                   type: array
 *                   items:
 *                     $ref: '#/components/schemas/Expediente'
 *                 total:
 *                   type: integer
 *                   example: 5
 *       401:
 *         description: No autenticado
 */
router.get('/', verifyToken, expedientesController.listar);

/**
 * @swagger
 * /expedientes/pendientes-revision:
 *   get:
 *     summary: Obtener expedientes pendientes de revisión
 *     tags: [Expedientes]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Lista de expedientes pendientes
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 data:
 *                   type: array
 *                   items:
 *                     $ref: '#/components/schemas/Expediente'
 *                 total:
 *                   type: integer
 */
router.get('/pendientes-revision', verifyToken, verifyRoles(['Coordinador', 'Administrador']), expedientesController.pendientesRevision);

/**
 * @swagger
 * /expedientes/{id}:
 *   get:
 *     summary: Obtener detalle de un expediente
 *     tags: [Expedientes]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: ID del expediente
 *     responses:
 *       200:
 *         description: Detalle del expediente
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 data:
 *                   $ref: '#/components/schemas/Expediente'
 *       404:
 *         description: Expediente no encontrado
 */
router.get('/:id', verifyToken, expedientesController.obtenerPorId);

/**
 * @swagger
 * /expedientes:
 *   post:
 *     summary: Crear nuevo expediente
 *     tags: [Expedientes]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - numeroExpediente
 *               - titulo
 *               - descripcion
 *             properties:
 *               numeroExpediente:
 *                 type: string
 *                 example: EXP-2025-001
 *               titulo:
 *                 type: string
 *                 example: Investigación de fraude electrónico
 *               descripcion:
 *                 type: string
 *                 example: Caso de suplantación de identidad en redes sociales
 *               fechaApertura:
 *                 type: string
 *                 format: date
 *                 example: 2025-11-23
 *     responses:
 *       201:
 *         description: Expediente creado exitosamente
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 message:
 *                   type: string
 *                   example: Expediente creado exitosamente
 *                 data:
 *                   $ref: '#/components/schemas/Expediente'
 *       400:
 *         description: Datos inválidos
 */
router.post('/', verifyToken, expedientesController.crear);

/**
 * @swagger
 * /expedientes/{id}:
 *   put:
 *     summary: Actualizar expediente
 *     tags: [Expedientes]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: ID del expediente
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               numeroExpediente:
 *                 type: string
 *               titulo:
 *                 type: string
 *               descripcion:
 *                 type: string
 *               fechaApertura:
 *                 type: string
 *                 format: date
 *     responses:
 *       200:
 *         description: Expediente actualizado
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 message:
 *                   type: string
 *                   example: Expediente actualizado exitosamente
 */
router.put('/:id', verifyToken, expedientesController.actualizar);

/**
 * @swagger
 * /expedientes/{id}:
 *   delete:
 *     summary: Eliminar expediente
 *     tags: [Expedientes]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: ID del expediente
 *     responses:
 *       200:
 *         description: Expediente eliminado
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 message:
 *                   type: string
 *                   example: Expediente eliminado exitosamente
 */
router.delete('/:id', verifyToken, verifyRoles(['Administrador']), expedientesController.eliminar);

/**
 * @swagger
 * /expedientes/{id}/enviar-revision:
 *   put:
 *     summary: Enviar expediente a revisión
 *     tags: [Expedientes]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: ID del expediente
 *     responses:
 *       200:
 *         description: Expediente enviado a revisión
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 message:
 *                   type: string
 *                   example: Expediente enviado a revisión exitosamente
 */
router.put('/:id/enviar-revision', verifyToken, expedientesController.enviarRevision);

/**
 * @swagger
 * /expedientes/{id}/aprobar:
 *   put:
 *     summary: Aprobar expediente
 *     tags: [Expedientes]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: ID del expediente
 *     requestBody:
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               comentarios:
 *                 type: string
 *                 example: Expediente revisado y aprobado
 *     responses:
 *       200:
 *         description: Expediente aprobado
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 message:
 *                   type: string
 *                   example: Expediente aprobado exitosamente
 */
router.put('/:id/aprobar', verifyToken, verifyRoles(['Coordinador', 'Administrador']), expedientesController.aprobar);

/**
 * @swagger
 * /expedientes/{id}/rechazar:
 *   put:
 *     summary: Rechazar expediente
 *     tags: [Expedientes]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: ID del expediente
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - comentarios
 *             properties:
 *               comentarios:
 *                 type: string
 *                 example: Falta documentación de respaldo
 *     responses:
 *       200:
 *         description: Expediente rechazado
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 message:
 *                   type: string
 *                   example: Expediente rechazado exitosamente
 *       400:
 *         description: Comentarios requeridos
 */
router.put('/:id/rechazar', verifyToken, verifyRoles(['Coordinador', 'Administrador']), expedientesController.rechazar);

export default router;
