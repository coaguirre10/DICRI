import React, { useEffect, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import api from '../services/api'
import './Login.css'

function Login() {
  const navigate = useNavigate()
  const [usuario, setUsuario] = useState('')
  const [contrasena, setContrasena] = useState('')
  const [error, setError] = useState('')
  const [loading, setLoading] = useState(false)
  const [success, setSuccess] = useState('')

  useEffect(() => {
    if (localStorage.getItem('token')) {
      navigate('/dashboard', { replace: true })
    }
  }, [navigate])

  const handleSubmit = async (e) => {
    e.preventDefault()
    setError('')
    setSuccess('')
    setLoading(true)

    try {
      const { data } = await api.post('/auth/login', { usuario, contrasena })
      const token = data?.data?.token
      const user = data?.data?.user

      if (!token || !user) {
        throw new Error('Respuesta inválida del servidor')
      }

      localStorage.setItem('token', token)
      localStorage.setItem('user', JSON.stringify(user))

      setSuccess('Sesión iniciada correctamente. Redirigiendo...')
      setTimeout(() => {
        navigate('/dashboard', { replace: true })
      }, 400)
    } catch (err) {
      console.error('Error en login:', err)
      const message = err.response?.data?.message || 'Error al conectar con el servidor'
      setError(message)
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="login-container">
      <div>
        <div className="login-card">
          <div className="login-header">
            <div className="login-logo">D</div>
            <h1 className="login-title">DICRI</h1>
            <p className="login-subtitle">Sistema de Gestión de Evidencias</p>
          </div>

          <form onSubmit={handleSubmit} className="login-form">
            {error && (
              <div className="alert alert-error">
                {error}
              </div>
            )}

            {success && (
              <div className="alert alert-success">
                {success}
              </div>
            )}

            <div className="form-group">
              <label className="form-label" htmlFor="usuario">
                Usuario
              </label>
              <input
                id="usuario"
                type="text"
                value={usuario}
                onChange={(e) => setUsuario(e.target.value)}
                required
                disabled={loading}
                autoComplete="username"
                className="form-input"
                placeholder="Ingresa tu usuario"
              />
            </div>

            <div className="form-group">
              <label className="form-label" htmlFor="contrasena">
                Contraseña
              </label>
              <input
                id="contrasena"
                type="password"
                value={contrasena}
                onChange={(e) => setContrasena(e.target.value)}
                required
                disabled={loading}
                autoComplete="current-password"
                className="form-input"
                placeholder="••••••••"
              />
            </div>

            <button
              type="submit"
              disabled={loading}
              className="btn-primary"
            >
              {loading ? 'Iniciando sesión…' : 'Iniciar sesión'}
            </button>
          </form>

          <div className="test-users">
            <p>💡 Usuarios de prueba</p>
            <ul>
              <li>• Admin: <code>admin / admin123</code></li>
              <li>• Coordinador: <code>jperez / coord123</code></li>
              <li>• Técnico: <code>mlopez / tecnico123</code></li>
            </ul>
          </div>
        </div>
        <p className="login-footer">
          © {new Date().getFullYear()} DICRI. Todos los derechos reservados.
        </p>
      </div>
    </div>
  )
}

export default Login
