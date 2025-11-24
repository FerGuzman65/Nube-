document.addEventListener('DOMContentLoaded', function() {
    // Elementos del DOM
    const btnSaludo = document.getElementById('btnSaludo');
    const statusDot = document.querySelector('.status-dot');
    const statusText = document.querySelector('#status span');

    // Función para actualizar el estado del servicio
    function actualizarEstadoServicio() {
        // Simulando verificación de estado
        const estados = [
            { estado: 'online', mensaje: 'Servicio en línea' },
            { estado: 'offline', mensaje: 'Servicio fuera de línea' }
        ];
        
        // Simular un estado aleatorio (en una aplicación real, esto sería una llamada a una API)
        const estadoActual = Math.random() > 0.2 ? estados[0] : estados[1];
        
        statusDot.className = 'status-dot';
        statusDot.classList.add(estadoActual.estado === 'online' ? 'online' : 'offline');
        statusText.textContent = estadoActual.mensaje;
    }

    // Evento para el botón de saludo
    if (btnSaludo) {
        btnSaludo.addEventListener('click', function() {
            alert('¡Gracias por usar LabSecure! Estamos aquí para ayudarte.');
        });
    }

    // Actualizar el estado del servicio al cargar la página
    actualizarEstadoServicio();

    // Actualizar el estado cada 30 segundos
    setInterval(actualizarEstadoServicio, 30000);

    // Navegación suave
    document.querySelectorAll('a[href^="#"]').forEach(anchor => {
        anchor.addEventListener('click', function (e) {
            e.preventDefault();
            
            const targetId = this.getAttribute('href');
            const targetElement = document.querySelector(targetId);
            
            if (targetElement) {
                // Actualizar clase activa en la navegación
                document.querySelectorAll('nav a').forEach(link => {
                    link.classList.remove('active');
                });
                this.classList.add('active');
                
                // Desplazamiento suave
                window.scrollTo({
                    top: targetElement.offsetTop - 80,
                    behavior: 'smooth'
                });
            }
        });
    });
});
