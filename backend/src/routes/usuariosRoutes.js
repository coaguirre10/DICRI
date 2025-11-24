import express from 'express';
import { usuariosController } from '../controllers/usuariosController.js';
import { verifyToken, verifyRoles } from '../middleware/auth.js';

const router = express.Router();

/**
 * @swagger
 * /usuarios:
 *   get:
 *     summary: Listar todos los usuarios
 *     tags: [Usuarios]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Lista de usuarios obtenida exitosamente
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
 *                     $ref: '#/components/schemas/Usuario'
 *                 total:
 *                   type: integer
 */
router.get('/', verifyToken, verifyRoles(['Administrador']), usuariosController.listar);

/**
 * @swagger
 * /usuarios/{id}:
 *   get:
 *     summary: Obtener usuario por ID
 *     tags: [Usuarios]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: ID del usuario
 *     responses:
 *       200:
 *         description: Usuario encontrado
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                 data:
 *                   $ref: '#/components/schemas/Usuario'
 *       404:
 *         description: Usuario no encontrado
 */
router.get('/:id', verifyToken, verifyRoles(['Administrador']), usuariosController.obtenerPorId);

/**
 * @swagger
 * /usuarios:
 *   post:
 *     summary: Crear nuevo usuario
 *     tags: [Usuarios]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - usuario
 *               - contrasena
 *               - nombre
 *               - apellido
 *               - email
 *               - idRol
 *             properties:
 *               usuario:
 *                 type: string
 *                 example: "jgarcia"
 *               contrasena:
 *                 type: string
 *                 example: "password123"
 *               nombre:
 *                 type: string
 *                 example: "Juan"
 *               apellido:
 *                 type: string
 *                 example: "García"
 *               email:
 *                 type: string
 *                 example: "jgarcia@dicri.gt"
 *               telefono:
 *                 type: string
 *                 example: "5555-1234"
 *               idRol:
 *                 type: integer
 *                 example: 3
 *     responses:
 *       201:
 *         description: Usuario creado exitosamente
 *       400:
 *         description: Datos inválidos o faltantes
 */
router.post('/', verifyToken, verifyRoles(['Administrador']), usuariosController.crear);

/**
 * @swagger
 * /usuarios/{id}:
 *   put:
 *     summary: Actualizar usuario
 *     tags: [Usuarios]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: ID del usuario
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               nombre:
 *                 type: string
 *               apellido:
 *                 type: string
 *               email:
 *                 type: string
 *               telefono:
 *                 type: string
 *               idRol:
 *                 type: integer
 *               contrasena:
 *                 type: string
 *                 description: Solo si se desea cambiar la contraseña
 *           example:
 *             nombre: "Juan Carlos"
 *             email: "jgarcia.updated@dicri.gt"
 *             telefono: "5555-5678"
 *     responses:
 *       200:
 *         description: Usuario actualizado exitosamente
 *       400:
 *         description: Datos inválidos
 *       404:
 *         description: Usuario no encontrado
 */
router.put('/:id', verifyToken, verifyRoles(['Administrador']), usuariosController.actualizar);

/**
 * @swagger
 * /usuarios/{id}:
 *   delete:
 *     summary: Eliminar (desactivar) usuario
 *     tags: [Usuarios]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: ID del usuario
 *     responses:
 *       200:
 *         description: Usuario desactivado exitosamente
 *       400:
 *         description: No puede eliminar su propio usuario
 *       404:
 *         description: Usuario no encontrado
 */
router.delete('/:id', verifyToken, verifyRoles(['Administrador']), usuariosController.eliminar);

/**
 * @swagger
 * components:
 *   schemas:
 *     Usuario:
 *       type: object
 *       properties:
 *         IdUsuario:
 *           type: integer
 *         Usuario:
 *           type: string
 *         Nombre:
 *           type: string
 *         Apellido:
 *           type: string
 *         Email:
 *           type: string
 *         Telefono:
 *           type: string
 *         IdRol:
 *           type: integer
 *         NombreRol:
 *           type: string
 *         Activo:
 *           type: boolean
 *         FechaCreacion:
 *           type: string
 *           format: date-time
 *         UltimoAcceso:
 *           type: string
 *           format: date-time
 */

export default router;
