'use strict';

(() => {
    const sidebar = document.getElementById('adminSidebar');
    sidebar.innerHTML = `
        <a href="./dashboard.html" class="dash-brand">
            <span class="dash-mark"><svg class="dash-icon" aria-hidden="true"><use href="../assets/images/store-icons.svg#plus"></use></svg></span>
            <span><strong>Mery Salud</strong><small>Administración</small></span>
        </a>

        <button class="dash-nav-toggle" type="button" aria-expanded="false" aria-controls="dashboardNav" id="dashboardMenu">
            <svg class="dash-icon" aria-hidden="true"><use href="../assets/images/store-icons.svg#menu"></use></svg> Menú
        </button>
        <nav class="dash-nav" id="dashboardNav" aria-label="Administración">
            <a href="./dashboard.html"><svg class="dash-icon" aria-hidden="true"><use href="../assets/images/store-icons.svg#heart-pulse"></use></svg> Resumen</a>
            <a href="./productos.html"><svg class="dash-icon" aria-hidden="true"><use href="../assets/images/store-icons.svg#package"></use></svg> Productos</a>
            <a href="./categorias.html"><svg class="dash-icon" aria-hidden="true"><use href="../assets/images/store-icons.svg?v=2#tag"></use></svg> Categorías</a>
            <a href="./pedidos.html"><svg class="dash-icon" aria-hidden="true"><use href="../assets/images/store-icons.svg#shopping-bag"></use></svg> Pedidos</a>
            <a href="./usuarios.html"><svg class="dash-icon" aria-hidden="true"><use href="../assets/images/store-icons.svg#user-round"></use></svg> Usuarios</a>
            <a href="./perfil.html"><svg class="dash-icon" aria-hidden="true"><use href="../assets/images/store-icons.svg#sliders-horizontal"></use></svg> Mi perfil</a>
            <button type="button" class="dash-signout" id="logoutBtn"><svg class="dash-icon" aria-hidden="true"><use href="../assets/images/store-icons.svg#arrow-right"></use></svg> Cerrar sesión</button>
        </nav>
    `;

    const nav = document.getElementById('dashboardNav');
    const currentPage = location.pathname.split('/').pop();
    for (const link of nav.querySelectorAll('a')) {
        if (link.getAttribute('href') === './' + currentPage) link.setAttribute('aria-current', 'page');
    }

    const menu = document.getElementById('dashboardMenu');
    menu.addEventListener('click', () => {
        menu.setAttribute('aria-expanded', String(menu.getAttribute('aria-expanded') !== 'true'));
    });
    sidebar.addEventListener('keydown', event => {
        if (event.key === 'Escape' && menu.getAttribute('aria-expanded') === 'true') {
            menu.setAttribute('aria-expanded', 'false');
            menu.focus();
        }
    });
})();
