import sql from 'mssql';
import dotenv from 'dotenv';

dotenv.config();

// Configuración de la conexión a SQL Server
const config = {
  server: process.env.DB_SERVER || 'localhost',
  port: parseInt(process.env.DB_PORT) || 1433,
  database: process.env.DB_DATABASE || 'DICRI_DB',
  user: process.env.DB_USER || 'sa',
  password: process.env.DB_PASSWORD,
  options: {
    encrypt: process.env.DB_ENCRYPT === 'true',
    trustServerCertificate: process.env.DB_TRUST_SERVER_CERTIFICATE === 'true',
    enableArithAbort: true,
  },
  pool: {
    max: 10,
    min: 0,
    idleTimeoutMillis: 30000
  }
};

// Pool de conexiones
let pool = null;

/**
 * Obtiene el pool de conexiones a la base de datos
 * @returns {Promise<sql.ConnectionPool>}
 */
export const getPool = async () => {
  try {
    if (pool) {
      return pool;
    }

    pool = await sql.connect(config);
    console.log('✅ Conexión a SQL Server establecida correctamente');
    return pool;
  } catch (error) {
    console.error('❌ Error al conectar con SQL Server:', error.message);
    throw error;
  }
};

/**
 * Cierra el pool de conexiones
 */
export const closePool = async () => {
  try {
    if (pool) {
      await pool.close();
      pool = null;
      console.log('✅ Conexión a SQL Server cerrada');
    }
  } catch (error) {
    console.error('❌ Error al cerrar la conexión:', error.message);
    throw error;
  }
};

/**
 * Ejecuta un stored procedure
 * @param {string} procedureName - Nombre del stored procedure
 * @param {Object} params - Parámetros del stored procedure
 * @returns {Promise<any>}
 */
export const executeProcedure = async (procedureName, params = {}) => {
  try {
    const currentPool = await getPool();
    const request = currentPool.request();

    // Agregar parámetros
    Object.keys(params).forEach(key => {
      request.input(key, params[key]);
    });

    const result = await request.execute(procedureName);
    return result;
  } catch (error) {
    console.error(`❌ Error ejecutando SP ${procedureName}:`, error.message);
    throw error;
  }
};

/**
 * Ejecuta una consulta SQL
 * @param {string} query - Consulta SQL
 * @param {Object} params - Parámetros de la consulta
 * @returns {Promise<any>}
 */
export const executeQuery = async (query, params = {}) => {
  try {
    const currentPool = await getPool();
    const request = currentPool.request();

    // Agregar parámetros
    Object.keys(params).forEach(key => {
      request.input(key, params[key]);
    });

    const result = await request.query(query);
    return result;
  } catch (error) {
    console.error('❌ Error ejecutando query:', error.message);
    throw error;
  }
};

export default {
  getPool,
  closePool,
  executeProcedure,
  executeQuery,
  sql
};
