const request = require('supertest');
const app = require('../server-express.cjs');

describe('DICRI API - Tests de Endpoints', () => {
  
  describe('GET /health', () => {
    it('debería retornar status ok', async () => {
      const response = await request(app)
        .get('/health')
        .expect('Content-Type', /json/)
        .expect(200);

      expect(response.body).toHaveProperty('status', 'ok');
      expect(response.body).toHaveProperty('timestamp');
    });
  });

  describe('POST /api/v1/auth/login', () => {
    it('debería autenticar usuario admin correctamente', async () => {
      const response = await request(app)
        .post('/api/v1/auth/login')
        .send({ usuario: 'admin', contrasena: 'admin123' })
        .expect('Content-Type', /json/)
        .expect(200);

      expect(response.body).toHaveProperty('success', true);
      expect(response.body.data).toHaveProperty('token');
      expect(response.body.data.user).toHaveProperty('id', 1);
      expect(response.body.data.user).toHaveProperty('usuario', 'admin');
      expect(response.body.data.user).toHaveProperty('nombre', 'Administrador');
      expect(response.body.data.user).toHaveProperty('rol', 'Administrador');
    });

    it('debería autenticar usuario investigador correctamente', async () => {
      const response = await request(app)
        .post('/api/v1/auth/login')
        .send({ usuario: 'investigador', contrasena: 'inv123' })
        .expect(200);

      expect(response.body.success).toBe(true);
      expect(response.body.data.user.usuario).toBe('investigador');
      expect(response.body.data.user.rol).toBe('Investigador');
    });

    it('debería rechazar credenciales incorrectas', async () => {
      const response = await request(app)
        .post('/api/v1/auth/login')
        .send({ usuario: 'admin', contrasena: 'wrongpassword' })
        .expect(401);

      expect(response.body).toHaveProperty('success', false);
      expect(response.body).toHaveProperty('message', 'Credenciales incorrectas');
    });

    it('debería rechazar usuario inexistente', async () => {
      const response = await request(app)
        .post('/api/v1/auth/login')
        .send({ usuario: 'noexiste', contrasena: 'password' })
        .expect(401);

      expect(response.body.success).toBe(false);
    });

    it('debería validar campos requeridos', async () => {
      const response = await request(app)
        .post('/api/v1/auth/login')
        .send({ usuario: 'admin' })
        .expect(400);

      expect(response.body.success).toBe(false);
      expect(response.body.message).toContain('requeridos');
    });

    it('debería validar body vacío', async () => {
      const response = await request(app)
        .post('/api/v1/auth/login')
        .send({})
        .expect(400);

      expect(response.body.success).toBe(false);
    });
  });

  describe('GET /api/v1/expedientes', () => {
    it('debería retornar lista de expedientes', async () => {
      const response = await request(app)
        .get('/api/v1/expedientes')
        .expect('Content-Type', /json/)
        .expect(200);

      expect(response.body).toHaveProperty('success', true);
      expect(response.body).toHaveProperty('data');
      expect(Array.isArray(response.body.data)).toBe(true);
      expect(response.body.data.length).toBeGreaterThan(0);
    });

    it('debería retornar expedientes con estructura correcta', async () => {
      const response = await request(app)
        .get('/api/v1/expedientes')
        .expect(200);

      const expediente = response.body.data[0];
      expect(expediente).toHaveProperty('id');
      expect(expediente).toHaveProperty('numeroExpediente');
      expect(expediente).toHaveProperty('titulo');
      expect(expediente).toHaveProperty('estado');
      expect(expediente).toHaveProperty('fechaRegistro');
    });

    it('debería retornar al menos 3 expedientes de prueba', async () => {
      const response = await request(app)
        .get('/api/v1/expedientes')
        .expect(200);

      expect(response.body.data.length).toBeGreaterThanOrEqual(3);
    });
  });

  describe('GET /api/v1/indicios', () => {
    it('debería retornar lista de indicios', async () => {
      const response = await request(app)
        .get('/api/v1/indicios')
        .expect('Content-Type', /json/)
        .expect(200);

      expect(response.body).toHaveProperty('success', true);
      expect(response.body).toHaveProperty('data');
      expect(Array.isArray(response.body.data)).toBe(true);
      expect(response.body.data.length).toBeGreaterThan(0);
    });

    it('debería retornar indicios con estructura correcta', async () => {
      const response = await request(app)
        .get('/api/v1/indicios')
        .expect(200);

      const indicio = response.body.data[0];
      expect(indicio).toHaveProperty('id');
      expect(indicio).toHaveProperty('codigo');
      expect(indicio).toHaveProperty('descripcion');
      expect(indicio).toHaveProperty('estado');
      expect(indicio).toHaveProperty('fechaRegistro');
    });

    it('debería retornar indicios con códigos únicos', async () => {
      const response = await request(app)
        .get('/api/v1/indicios')
        .expect(200);

      const codigos = response.body.data.map(i => i.codigo);
      const codigosUnicos = new Set(codigos);
      expect(codigos.length).toBe(codigosUnicos.size);
    });
  });

  describe('Rutas no existentes', () => {
    it('debería retornar 404 para rutas inexistentes', async () => {
      const response = await request(app)
        .get('/api/v1/ruta-inexistente')
        .expect(404);

      expect(response.body).toHaveProperty('success', false);
      expect(response.body.message).toContain('no encontrado');
    });
  });
});
