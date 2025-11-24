import React, { useEffect, useMemo, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import api from '../services/api'
import './Dashboard.css'

const FALLBACK_EXPEDIENTES = [
  {
    id: 1,
    numeroExpediente: 'EXP-2025-001',
    titulo: 'Robo calificado zona 10',
    estado: 'En revisión',
    responsable: 'María López',
    fechaRegistro: '2025-11-17T09:15:00Z'
  },
  {
    id: 2,
    numeroExpediente: 'EXP-2025-002',
    titulo: 'Incendio intencional zona 18',
    estado: 'Aprobado',
    responsable: 'Jorge Pérez',
    fechaRegistro: '2025-11-10T17:30:00Z'
  },
  {
    id: 3,
    numeroExpediente: 'EXP-2025-003',
    titulo: 'Tráfico de evidencias digitales',
    estado: 'Pendiente de envío',
    responsable: 'Ana Morales',
    fechaRegistro: '2025-11-05T12:05:00Z'
  },
  {
    id: 4,
    numeroExpediente: 'EXP-2025-004',
    titulo: 'Hurto de vehículos zona 7',
    estado: 'En revisión',
    responsable: 'Carlos García',
    fechaRegistro: '2025-10-22T09:54:00Z'
  }
]

const FALLBACK_INDICIOS = [
  {
    id: 11,
    codigo: 'IND-2025-011',
    descripcion: 'Imágenes de cámaras de seguridad',
    cadenaCustodia: 'Custodia digital',
    estado: 'Resguardado',
    fechaRegistro: '2025-11-18T14:12:00Z'
  },
  {
    id: 12,
    codigo: 'IND-2025-012',
    descripcion: 'Restos de sustancia química',
    cadenaCustodia: 'Laboratorio forense',
    estado: 'En análisis',
    fechaRegistro: '2025-11-16T08:47:00Z'
  }
]

const buildSummary = (expedientes, indicios) => {
  const normalizeEstado = (value) => (value || '').toString().toLowerCase()

  const totalExpedientes = expedientes.length
  const enRevision = expedientes.filter((item) => normalizeEstado(item.estado || item.Estado).includes('revisión') || normalizeEstado(item.estado || item.Estado).includes('revision')).length
  const aprobados = expedientes.filter((item) => normalizeEstado(item.estado || item.Estado).includes('aprob')).length
  const rechazados = expedientes.filter((item) => normalizeEstado(item.estado || item.Estado).includes('rechaz')).length
  const activos = totalExpedientes - rechazados

  const nuevosEsteMes = expedientes.filter((item) => {
    const rawDate = item.fechaRegistro || item.FechaRegistro || item.fechaCreacion || item.FechaCreacion
    if (!rawDate) return false
    const created = new Date(rawDate)
    if (Number.isNaN(created.getTime())) return false
    const now = new Date()
    const diffMs = now - created
    const diffDays = diffMs / (1000 * 60 * 60 * 24)
    return diffDays <= 30
  }).length

  return {
    totalExpedientes,
    enRevision,
    aprobados,
    rechazados,
    activos,
    totalIndicios: indicios.length,
    nuevosEsteMes
  }
}

const formatDate = (value) => {
  if (!value) return 'Sin fecha'
  const parsed = new Date(value)
  if (Number.isNaN(parsed.getTime())) return 'Sin fecha'
  return parsed.toLocaleDateString('es-GT', { year: 'numeric', month: 'short', day: 'numeric' })
}

const Dashboard = () => {
  const navigate = useNavigate()
  const [summary, setSummary] = useState(buildSummary(FALLBACK_EXPEDIENTES, FALLBACK_INDICIOS))
  const [expedientes, setExpedientes] = useState(FALLBACK_EXPEDIENTES)
  const [indicios, setIndicios] = useState(FALLBACK_INDICIOS)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  const user = useMemo(() => {
    try {
      return JSON.parse(localStorage.getItem('user') || '{}')
    } catch (err) {
      console.error('No se pudo leer el usuario de la sesión', err)
      return {}
    }
  }, [])

  useEffect(() => {
    const fetchData = async () => {
      setLoading(true)
      setError('')
      try {
        const [expResponse, indResponse] = await Promise.all([
          api.get('/expedientes'),
          api.get('/indicios')
        ])

        const expData = expResponse.data?.data || []
        const indData = indResponse.data?.data || []

        setExpedientes(expData)
        setIndicios(indData)
        setSummary(buildSummary(expData, indData))
      } catch (err) {
        console.error('No se pudo obtener la información del tablero', err)
        setError('No se pudo conectar con el backend en tiempo real. Mostrando datos de demostración hasta restablecer la comunicación.')
        setSummary(buildSummary(FALLBACK_EXPEDIENTES, FALLBACK_INDICIOS))
        setExpedientes(FALLBACK_EXPEDIENTES)
        setIndicios(FALLBACK_INDICIOS)
      } finally {
        setLoading(false)
      }
    }

    fetchData()
  }, [])

  const handleLogout = () => {
    localStorage.removeItem('token')
    localStorage.removeItem('user')
    navigate('/login', { replace: true })
  }

  const quickActions = [
    {
      title: 'Nuevo expediente',
      description: 'Registra un expediente en minutos',
      action: () => window.alert('Funcionalidad disponible próximamente'),
      icon: '📁'
    },
    {
      title: 'Registrar indicio',
      description: 'Agrega evidencia y documenta la cadena de custodia',
      action: () => window.alert('Funcionalidad disponible próximamente'),
      icon: '🧪'
    },
    {
      title: 'Generar reporte',
      description: 'Exporta información clave para reuniones',
      action: () => window.alert('Funcionalidad disponible próximamente'),
      icon: '📊'
    }
  ]

  return (
    <div className="dashboard">
      <header className="dashboard-header">
        <div className="dashboard-header-content">
          <div className="dashboard-welcome">
            <p className="user-role">Bienvenido{user?.nombre ? ',' : ''}</p>
            <h1>{user?.nombre || 'Equipo DICRI'}</h1>
            <p>Panel de control y seguimiento de evidencias</p>
          </div>
          <button onClick={handleLogout} className="btn-logout">
            Cerrar sesión
          </button>
        </div>
      </header>

      <main className="dashboard-main">
        {error && (
          <div className="alert alert-warning">
            {error}
          </div>
        )}

        <section className="quick-actions">
          {quickActions.map((action) => (
            <button
              key={action.title}
              type="button"
              onClick={action.action}
              className="quick-action-card"
            >
              <span className="quick-action-icon">{action.icon}</span>
              <div className="quick-action-content">
                <div className="quick-action-title">{action.title}</div>
                <div className="quick-action-desc">{action.description}</div>
              </div>
            </button>
          ))}
        </section>

        <section className="summary-cards">
          <SummaryCard
            title="Expedientes totales"
            value={summary.totalExpedientes}
            helperText="Gestionados en el sistema"
          />
          <SummaryCard
            title="En revisión"
            value={summary.enRevision}
            helperText="Esperando validación"
            tone="warning"
          />
          <SummaryCard
            title="Aprobados"
            value={summary.aprobados}
            helperText="Listos para cierre"
            tone="success"
          />
          <SummaryCard
            title="Indicios registrados"
            value={summary.totalIndicios}
            helperText="Evidencias activas"
            tone="info"
          />
        </section>

        <section className="data-section">
          <div className="data-card">
            <div className="data-card-header">
              <div>
                <h2 className="data-card-title">Últimos expedientes</h2>
                <p className="data-card-subtitle">Monitorea los casos ingresados recientemente</p>
              </div>
              {loading && <div className="spinner" />}
            </div>
            <div>
              <table className="data-table">
                <thead>
                  <tr>
                    <th>Expediente</th>
                    <th>Título</th>
                    <th>Estado</th>
                    <th>Fecha</th>
                  </tr>
                </thead>
                <tbody>
                  {expedientes.slice(0, 5).map((item) => (
                    <tr key={item.id || item.IdExpediente || item.numeroExpediente}>
                      <td>
                        {item.numeroExpediente || item.NumeroExpediente || '—'}
                      </td>
                      <td>
                        {item.titulo || item.Titulo || 'Sin título'}
                        {item.responsable || item.TecnicoAsignado ? (
                          <span className="table-subtitle">
                            Responsable: {item.responsable || item.TecnicoAsignado}
                          </span>
                        ) : null}
                      </td>
                      <td>
                        <EstadoPill value={item.estado || item.Estado} />
                      </td>
                      <td>
                        {formatDate(item.fechaRegistro || item.FechaRegistro || item.fechaCreacion || item.FechaCreacion)}
                      </td>
                    </tr>
                  ))}
                  {expedientes.length === 0 && (
                    <tr>
                      <td colSpan={4} className="empty-state">
                        No hay expedientes disponibles en este momento.
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>
          </div>

          <div className="data-card">
            <div className="data-card-header">
              <div>
                <h2 className="data-card-title">Indicadores rápidos</h2>
                <p className="data-card-subtitle">Seguimiento de evidencias y movimientos recientes</p>
              </div>
              {loading && <div className="spinner" />}
            </div>
            <ul className="indicio-list">
              {indicios.slice(0, 5).map((item) => (
                <li key={item.id || item.IdIndicio || item.codigo} className="indicio-item">
                  <div className="indicio-header">
                    <div>
                      <p className="indicio-code">
                        {item.codigo || item.Codigo || 'IND-—'}
                      </p>
                      <p className="indicio-desc">
                        {item.descripcion || item.Descripcion || 'Sin descripción'}
                      </p>
                    </div>
                    <EstadoPill value={item.estado || item.Estado} size="sm" />
                  </div>
                  <p className="indicio-meta">
                    Registrado el {formatDate(item.fechaRegistro || item.FechaRegistro)}
                  </p>
                  {item.cadenaCustodia || item.CadenaCustodia ? (
                    <p className="indicio-meta">
                      Cadena de custodia: {item.cadenaCustodia || item.CadenaCustodia}
                    </p>
                  ) : null}
                </li>
              ))}
              {indicios.length === 0 && (
                <li className="empty-state">
                  Aún no se han registrado indicios.
                </li>
              )}
            </ul>
          </div>
        </section>
      </main>
    </div>
  )
}

const SummaryCard = ({ title, value, helperText, tone = 'default' }) => {
  return (
    <div className={`summary-card ${tone}`}>
      <p className="summary-card-title">{title}</p>
      <p className="summary-card-value">{value}</p>
      <p className="summary-card-helper">{helperText}</p>
    </div>
  )
}

const EstadoPill = ({ value, size = 'md' }) => {
  const normalized = (value || 'Sin estado').toString()
  const lower = normalized.toLowerCase()

  let tone = 'default'
  if (lower.includes('aprob')) tone = 'success'
  else if (lower.includes('rechaz')) tone = 'danger'
  else if (lower.includes('revisión') || lower.includes('revision')) tone = 'warning'

  return (
    <span className={`estado-pill ${tone}`}>
      {normalized}
    </span>
  )
}

export default Dashboard
