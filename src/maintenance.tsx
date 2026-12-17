// Mode maintenance : passer MAINTENANCE à true puis pousser sur main
// pour que tout le site affiche la page noire « 503 » à la place de l'application.
export const MAINTENANCE = true

function requestId() {
  const hex = '0123456789abcdef'
  let id = ''
  for (let i = 0; i < 16; i++) id += hex[Math.floor(Math.random() * 16)]
  return id
}

export function MaintenancePage() {
  const id = requestId()
  const now = new Date().toUTCString()
  return (
    <div
      style={{
        minHeight: '100vh',
        background: '#000',
        color: '#d4d4d4',
        fontFamily: 'Menlo, Consolas, "Liberation Mono", monospace',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        padding: '24px',
        boxSizing: 'border-box',
      }}
    >
      <div style={{ maxWidth: 560, width: '100%' }}>
        <h1 style={{ fontSize: 64, fontWeight: 700, color: '#fff', margin: 0, letterSpacing: -2 }}>503</h1>
        <p style={{ fontSize: 18, color: '#fff', margin: '8px 0 24px' }}>Service Unavailable</p>
        <p style={{ fontSize: 14, lineHeight: 1.7, margin: '0 0 12px' }}>
          The server is temporarily unable to service your request due to maintenance downtime or capacity
          problems. Please try again later.
        </p>
        <p style={{ fontSize: 14, lineHeight: 1.7, margin: 0, color: '#8a8a8a' }}>
          Le serveur est temporairement indisponible pour cause de maintenance. Veuillez réessayer plus tard.
        </p>
        <hr style={{ border: 0, borderTop: '1px solid #262626', margin: '28px 0 16px' }} />
        <p style={{ fontSize: 12, color: '#6b6b6b', margin: 0, lineHeight: 1.8 }}>
          Code: SERVICE_UNAVAILABLE
          <br />
          ID: {id}
          <br />
          {now}
        </p>
      </div>
    </div>
  )
}
