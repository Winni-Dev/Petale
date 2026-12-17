// import React from 'react'
// import ReactDOM from 'react-dom/client'
// import { BrowserRouter } from 'react-router-dom'
// import { Toaster } from 'sonner'
// import App from './App.tsx'
// import './style/globals.css'

// ReactDOM.createRoot(document.getElementById('root')!).render(
//   <React.StrictMode>
//     <BrowserRouter>
//       <App />
//       <Toaster 
//         position="top-right"
//         duration={4000}
//         richColors
//         closeButton
//       />
//     </BrowserRouter>
//   </React.StrictMode>
// )


import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App'
import './index.css'
import { MAINTENANCE, MaintenancePage } from './maintenance'

if (MAINTENANCE) {
  document.title = '503 Service Unavailable'
  document.body.className = ''
  document.body.style.background = '#000'
  document.querySelector('meta[name="theme-color"]')?.setAttribute('content', '#000000')
}

ReactDOM.createRoot(document.getElementById('root')!).render(
  MAINTENANCE ? (
    <MaintenancePage />
  ) : (
    <React.StrictMode>
      <App />
    </React.StrictMode>
  ),
)