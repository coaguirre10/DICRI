import express from 'express';
import { indiciosController } from '../controllers/indiciosController.js';
import { verifyToken, verifyRoles } from '../middleware/auth.js';

const router = express.Router();

/**
 * @swagger
 * /indicios:
 *   get:
 *     summary: Listar indicios
 *     tags: [Indicios]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: idExpediente
 *         schema:
 *           type: integer
 *         description: Filtrar por ID del expediente
 *       - in: query
 *         name: estado
 *         schema:
 *           type: string
 *           enum: [En Custodia, En Análisis, Analizado, Devuelto]
 *         description: Filtrar por estado
 *       - in: query
 *         name: tipoIndicio
 *         schema:
 *           type: string
 *         description: Filtrar por tipo de indicio
 *     responses:
 *       200:
 *         description: Lista de indicios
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
 *                     $ref: '#/components/schemas/Indicio'
 *                 total:
 *                   type: integer
 *                   example: 10
 *       401:
 *         description: No autenticado
 */
router.get('/', verifyToken, indiciosController.listar);

/**
 * @swagger
 * /indicios/expediente/{idExpediente}:
 *   get:
 *     summary: Listar indicios de un expediente específico
 *     tags: [Indicios]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: idExpediente
 *         required: true
 *         schema:
 *           type: integer
 *         description: ID del expediente
 *     responses:
 *       200:
 *         description: Lista de indicios del expediente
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
 *                     $ref: '#/components/schemas/Indicio'
 *                 total:
 *                   type: integer
 *       400:
 *         description: ID inválido
 */
router.get('/expediente/:idExpediente', verifyToken, indiciosController.listarPorExpediente);

/**
 * @swagger
 * /indicios/{id}:
 *   get:
 *     summary: Obtener detalle de un indicio
 *     tags: [Indicios]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: ID del indicio
 *     responses:
 *       200:
 *         description: Detalle del indicio
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 data:
 *                   $ref: '#/components/schemas/Indicio'
 *       404:
 *         description: Indicio no encontrado
 */
router.get('/:id', verifyToken, indiciosController.obtenerPorId);

/**
 * @swagger
 * /indicios:
 *   post:
 *     summary: Crear nuevo indicio
 *     tags: [Indicios]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - descripcion
 *               - tipoIndicio
 *               - ubicacionHallazgo
 *               - idExpediente
 *             properties:
 *               descripcion:
 *                 type: string
 *                 example: Arma blanca tipo navaja encontrada en el lugar
 *               tipoIndicio:
 *                 type: string
 *                 example: Arma
 *               ubicacionHallazgo:
 *                 type: string
 *                 example: Cocina, debajo del fregadero
 *               fechaHallazgo:
 *                 type: string
 *                 format: date-time
 *                 example: 2025-11-23T10:30:00
 *               idExpediente:
 *                 type: integer
 *                 example: 1
 *     responses:
 *       201:
 *         description: Indicio creado exitosamente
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
 *                   example: Indicio creado exitosamente
 *                 data:
 *                   $ref: '#/components/schemas/Indicio'
 *       400:
 *         description: Datos inválidos
 */
router.post('/', verifyToken, indiciosController.crear);

/**
 * @swagger
 * /indicios/{id}:
 *   put:
 *     summary: Actualizar indicio
 *     tags: [Indicios]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: ID del indicio
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               descripcion:
 *                 type: string
 *               tipoIndicio:
 *                 type: string
 *               ubicacionHallazgo:
 *                 type: string
 *               fechaHallazgo:
 *                 type: string
 *                 format: date-time
 *               estado:
 *                 type: string
 *                 enum: [En Custodia, En Análisis, Analizado, Devuelto]
 *     responses:
 *       200:
 *         description: Indicio actualizado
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
 *                   example: Indicio actualizado exitosamente
 */
router.put('/:id', verifyToken, indiciosController.actualizar);

/**
 * @swagger
 * /indicios/{id}:
 *   delete:
 *     summary: Eliminar indicio
 *     tags: [Indicios]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: ID del indicio
 *     responses:
 *       200:
 *         description: Indicio eliminado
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
 *                   example: Indicio eliminado exitosamente
 */
router.delete('/:id', verifyToken, verifyRoles(['Administrador', 'Coordinador']), indiciosController.eliminar);

export default router;
