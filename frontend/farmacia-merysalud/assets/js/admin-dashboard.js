
'use strict';

(() => {
    const get = id => document.getElementById(id);
    const states = {
        PENDIENTE: ['Pendientes', 'Pendiente', 'pending'],
        PROCESANDO: ['En proceso', 'En proceso', 'processing'],
        ENVIADO: ['Enviados', 'Enviado', 'sent'],
        ENTREGADO: ['Entregados', 'Entregado', 'delivered'],
        CANCELADO: ['Cancelados', 'Cancelado', 'cancelled']
    };
    const number = new Intl.NumberFormat('es-PE');
    const money = new Intl.NumberFormat('es-PE', { style: 'currency', currency: 'PEN' });
    const shortDate = new Intl.DateTimeFormat('es-PE', { dateStyle: 'medium' });
    const dateField = get('reporteFecha');
    const refresh = get('refreshDashboard');
    const dashboardStatus = get('dashboardStatus');
    const chart = get('estadoPedidosChart');
    const stockList = get('lowStockProducts');
    const stockButtons = [...document.querySelectorAll('[data-stock]')];
    const expiryButtons = [...document.querySelectorAll('[data-expiry]')];
    const expiryList = get('expiryProducts');
    const history = get('reportesRecientesSection');
    const historyList = get('reportesRecientesTable');
    const daily = get('btnGenerarDiario');
    const weekly = get('btnGenerarSemanal');

    let dashboard;
    let selectedOrder = '';
    let orderSegments = [];
    let selectedStock = 'low';
    let selectedExpiry = 'expired';
    let dashboardLoading = false;
    let exporting = false;
    let historyVersion = 0;

    function element(tag, className, content) {
        const node = document.createElement(tag);
        if (className) node.className = className;
        if (content !== undefined) node.textContent = content;
        return node;
    }

    function icon(name) {
        const namespace = 'http://www.w3.org/2000/svg';
        const svg = document.createElementNS(namespace, 'svg');
        svg.classList.add('dash-icon');
        svg.setAttribute('aria-hidden', 'true');
        const use = document.createElementNS(namespace, 'use');
        use.setAttribute('href', '../assets/images/store-icons.svg#' + name);
        svg.append(use);
        return svg;
    }

    function emptyTable(message) {
        const row = document.createElement('tr');
        const cell = element('td', 'dash-empty', message);
        cell.colSpan = 4;
        row.append(cell);
        get('recentOrdersTable').replaceChildren(row);
    }

    function initDate() {
        const now = new Date();
        const timeZone = 'America/Lima';
        get('dashboardDate').textContent = new Intl.DateTimeFormat('es-PE', {
            weekday: 'long', day: 'numeric', month: 'long', timeZone
        }).format(now);
        const parts = new Intl.DateTimeFormat('en', {
            year: 'numeric', month: '2-digit', day: '2-digit', timeZone
        }).formatToParts(now);
        const date = Object.fromEntries(parts.map(({ type, value }) => [type, value]));
        dateField.value = date.year + '-' + date.month + '-' + date.day;
    }

    function describeDate(value) {
        if (!value) return '—';
        const date = Array.isArray(value)
            ? new Date(value[0], value[1] - 1, value[2], value[3] || 0, value[4] || 0)
            : new Date(value);
        return Number.isNaN(date.getTime()) ? '—' : shortDate.format(date);
    }

    function renderMetrics() {
        const stats = dashboard.stats;
        const values = {
            pedidosPendientes: stats.pedidosPorEstado?.PENDIENTE ?? 0,
            totalPedidos: stats.totalPedidos,
            totalProductos: stats.totalProductos,
            totalUsuarios: stats.totalUsuarios
        };
        for (const [id, value] of Object.entries(values)) {
            get(id).textContent = Number.isFinite(value) ? number.format(value) : '—';
        }
    }

    function renderChart() {
        const counts = dashboard.stats.pedidosPorEstado ?? {};
        const total = Object.keys(states).reduce((sum, key) => sum + (counts[key] ?? 0), 0);

        const donut = element('div', 'dash-donut');
        const ring = element('div', 'dash-donut-ring');
        ring.setAttribute('aria-hidden', 'true');
        ring.dataset.hasOrders = String(total > 0);
        const center = element('div', 'dash-donut-center');
        center.append(element('strong', '', number.format(total)), element('span', '', total === 1 ? 'pedido' : 'pedidos'));
        donut.append(ring, center);

        const legend = element('div', 'dash-donut-legend');
        let cumulativeCount = 0;
        orderSegments = [];
        for (const [status, [label, , tone]] of Object.entries(states)) {
            const count = counts[status] ?? 0;
            if (count > 0) {
                const start = cumulativeCount / total;
                cumulativeCount += count;
                orderSegments.push({ status, tone, start, end: cumulativeCount / total });
            }

            const button = element('button', 'dash-chart-row dash-state-' + tone);
            button.type = 'button';
            button.dataset.order = status;
            button.setAttribute('aria-controls', 'recentOrdersTable');
            button.setAttribute('aria-pressed', String(selectedOrder === status));
            const key = element('span', 'dash-donut-key');
            key.setAttribute('aria-hidden', 'true');
            button.append(key, element('span', '', label), element('b', '', number.format(count)));
            legend.append(button);
        }

        chart.replaceChildren(donut, legend);
        paintDonut();
    }

    function paintDonut() {
        const ring = chart.querySelector('.dash-donut-ring');
        if (!ring || !orderSegments.length) return;
        const hasSelectedSegment = orderSegments.some(segment => segment.status === selectedOrder);
        const stops = orderSegments.map(({ status, tone, start, end }) => {
            const base = 'var(--dash-order-' + tone + ')';
            const color = hasSelectedSegment && status !== selectedOrder
                ? 'color-mix(in srgb, ' + base + ' 34%, white)'
                : base;
            return color + ' ' + (start * 100) + '% ' + (end * 100) + '%';
        });
        ring.style.setProperty('--dash-donut-background', 'conic-gradient(' + stops.join(', ') + ')');
    }

    function getDonutStatus(event, ring) {
        const bounds = ring.getBoundingClientRect();
        const radius = bounds.width / 2;
        const x = event.clientX - bounds.left - radius;
        const y = event.clientY - bounds.top - radius;
        const distance = Math.hypot(x, y);
        if (distance < 0.62 * radius || distance > radius) return '';
        const angle = (Math.atan2(x, -y) / (2 * Math.PI) + 1) % 1;
        return orderSegments.find(segment => angle < segment.end)?.status ?? '';
    }

    function selectOrder(status) {
        selectedOrder = status;
        for (const button of chart.querySelectorAll('[data-order]')) {
            button.setAttribute('aria-pressed', String(button.dataset.order === status));
        }
        get('clearOrderFilter').hidden = !status;
        paintDonut();
        renderOrders();
    }

    function renderOrders() {
        get('recentOrdersLabel').textContent = selectedOrder ? states[selectedOrder][0] + ' · últimos 10 pedidos' : 'Últimos 10 pedidos';
        if (!dashboard) return;
        const recent = dashboard.recentOrders ?? [];
        const orders = selectedOrder ? recent.filter(order => order.status === selectedOrder) : recent;
        if (!orders.length) {
            emptyTable(selectedOrder ? 'No hay pedidos recientes en este estado.' : 'Todavía no hay pedidos registrados.');
            return;
        }

        get('recentOrdersTable').replaceChildren(...orders.map(order => {
            const row = document.createElement('tr');
            const orderCell = document.createElement('td');
            const link = element('a', 'dash-order-link', order.numeroPedido || '#' + order.id);
            link.href = './pedidos.html?pedido=' + encodeURIComponent(order.id);
            orderCell.append(link, element('span', 'dash-order-date', describeDate(order.createdAt)));

            const [, label, tone] = states[order.status] ?? ['', order.status || '—', 'unknown'];
            const state = document.createElement('td');
            state.append(element('span', 'dash-pill dash-state-' + tone, label));

            row.append(orderCell, element('td', '', order.user?.username ?? order.userName ?? '—'), state,
                element('td', '', Number.isFinite(order.totalAmount) ? money.format(order.totalAmount) : '—'));
            return row;
        }));
    }

    function productThumbnail(product) {
        const visual = element('span', 'dash-stock-image');
        const imagePath = getStoreProductImage(product.imageUrl, '../');
        const img = document.createElement('img');
        img.alt = '';
        img.loading = 'lazy';
        function showArtwork() {
            img.alt = 'Imagen de referencia';
            img.src = productArtwork(product, true);
        }
        if (imagePath) {
            img.addEventListener('error', showArtwork, { once: true });
            img.src = imagePath;
        } else showArtwork();
        visual.append(img);
        return visual;
    }

    function renderInventory() {
        get('stockInventoryLink').href = './productos.html?stock=' + selectedStock;
        for (const button of stockButtons) button.setAttribute('aria-pressed', String(button.dataset.stock === selectedStock));
        if (!dashboard) return;

        const items = dashboard.lowStockProducts ?? [];
        const low = items.filter(product => product.stock > 0 && product.stock < 10);
        const out = items.filter(product => product.stock === 0);
        get('dashLowCount').textContent = number.format(low.length);
        get('dashOutCount').textContent = number.format(out.length);
        const products = selectedStock === 'low' ? low : out;
        if (!products.length) {
            const message = selectedStock === 'low' ? 'No hay productos con 1 a 9 unidades.' : 'No hay productos agotados.';
            stockList.replaceChildren(element('li', 'dash-empty', message));
            return;
        }

        stockList.replaceChildren(...products.map(product => {
            const item = document.createElement('li');
            const link = element('a', 'dash-stock-item');
            link.href = './productos.html?' + new URLSearchParams({ stock: selectedStock, search: product.sku || product.name });
            const description = document.createElement('span');
            description.append(element('strong', 'dash-stock-name', product.name),
                element('span', 'dash-stock-category', product.categoria || ''));
            const quantity = product.stock === 1 ? '1 unidad' : number.format(product.stock) + ' unidades';
            const tone = product.stock === 0 ? 'cancelled' : 'pending';
            link.append(productThumbnail(product), description, element('span', 'dash-pill dash-state-' + tone, quantity));
            item.append(link);
            return item;
        }));
    }

    function renderExpiryAlerts() {
        get('expiryInventoryLink').href = './productos.html?expiry=' + selectedExpiry;
        for (const button of expiryButtons) {
            button.setAttribute('aria-pressed', String(button.dataset.expiry === selectedExpiry));
        }
        if (!dashboard) return;
        if (!Array.isArray(dashboard.productExpiryAlerts)) {
            expiryList.replaceChildren(element('li', 'dash-empty', 'Las alertas de caducidad no están disponibles.'));
            return;
        }
        const range = productDates.expiryRange();
        const groups = { soon: [], expired: [] };
        for (const product of dashboard.productExpiryAlerts) {
            const status = productDates.expiryStatus(product.fechaCaducidad, range);
            if (status) groups[status].push(product);
        }
        get('dashExpirySoon').textContent = number.format(groups.soon.length);
        get('dashExpiryExpired').textContent = number.format(groups.expired.length);
        get('dashExpiryTestNote').hidden = !dashboard.hasTestExpiryDates;

        const expired = selectedExpiry === 'expired';
        const products = groups[selectedExpiry];
        if (!products.length) {
            const message = expired ? 'No hay productos caducados.' : 'No hay productos que caduquen en los próximos 30 días.';
            expiryList.replaceChildren(element('li', 'dash-empty', message));
            return;
        }

        products.sort((a, b) => Number(a.fechaCaducidadDePrueba) - Number(b.fechaCaducidadDePrueba)
            || productDates.dateValue(a.fechaCaducidad).localeCompare(productDates.dateValue(b.fechaCaducidad)));
        expiryList.replaceChildren(...products.map(product => {
            const item = element('li');
            const link = element('a', 'dash-expiry-item');
            link.href = './productos.html?' + new URLSearchParams({ expiry: selectedExpiry, search: product.sku || product.name });
            const name = element('span', 'dash-expiry-name', product.name);
            if (product.fechaCaducidadDePrueba) name.append(element('span', 'dash-pill', 'Prueba'));
            const isoDate = productDates.dateValue(product.fechaCaducidad);
            const tone = expired ? 'dash-state-cancelled' : 'dash-state-pending';
            const date = element('time', 'dash-pill ' + tone, isoDate.split('-').reverse().join('/'));
            date.dateTime = isoDate;
            link.append(productThumbnail(product), name, date);
            item.append(link);
            return item;
        }));
    }

    async function loadDashboard() {
        if (dashboardLoading) return;
        dashboardLoading = true;
        refresh.setAttribute('aria-disabled', 'true');
        refresh.textContent = 'Actualizando…';
        dashboardStatus.hidden = true;
        try {
            dashboard = await DashboardAPI.getDashboardData();
            renderMetrics();
            renderChart();
            renderInventory();
            renderExpiryAlerts();
            renderOrders();
        } catch {
            dashboardStatus.textContent = 'No pudimos actualizar el panel. Usa «Actualizar datos» para reintentar.';
            dashboardStatus.hidden = false;
            if (!dashboard) {
                chart.replaceChildren(element('p', 'dash-empty', 'Estados no disponibles.'));
                stockList.replaceChildren(element('li', 'dash-empty', 'Inventario no disponible.'));
                expiryList.replaceChildren(element('li', 'dash-empty', 'Caducidad no disponible.'));
                emptyTable('Pedidos no disponibles.');
            }
        } finally {
            dashboardLoading = false;
            refresh.removeAttribute('aria-disabled');
            refresh.textContent = 'Actualizar datos';
        }
    }

    function reportFeedback(message, error = false) {
        const status = get('reportStatus');
        status.textContent = message;
        status.dataset.error = String(error);
        status.hidden = !message;
    }

    async function exportReport(button, action) {
        if (exporting) return;
        exporting = true;
        const label = button.textContent;
        daily.disabled = true;
        weekly.disabled = true;
        button.textContent = 'Descargando…';
        reportFeedback('');
        try {
            await action();
            reportFeedback('Archivo Excel descargado.');
        } catch {
            reportFeedback('No se pudo descargar el reporte. Inténtalo de nuevo.', true);
        } finally {
            exporting = false;
            daily.disabled = false;
            weekly.disabled = false;
            button.textContent = label;
        }
    }

    function reportRange(date) {
        const monday = new Date(date + 'T00:00:00Z');
        monday.setUTCDate(monday.getUTCDate() - (monday.getUTCDay() + 6) % 7);
        const sunday = new Date(monday);
        sunday.setUTCDate(sunday.getUTCDate() + 6);
        return [monday.toISOString().slice(0, 10), sunday.toISOString().slice(0, 10)];
    }

    async function loadReportHistory() {
        const version = ++historyVersion;
        historyList.replaceChildren(element('p', 'dash-empty', 'Cargando historial…'));
        try {
            const { reportes = [] } = await ReporteAPI.getUltimosReportes(10);
            if (version !== historyVersion) return;
            if (!reportes.length) {
                historyList.replaceChildren(element('p', 'dash-empty', 'Todavía no hay reportes semanales.'));
                return;
            }

            historyList.replaceChildren(...reportes.map(report => {
                const row = document.createElement('div');
                const label = describeDate(report.semanaInicio) + ' – ' + describeDate(report.semanaFin);
                const button = element('button', 'dash-button dash-history-download', 'Descargar Excel');
                button.type = 'button';
                button.setAttribute('aria-label', 'Descargar Excel del ' + label);
                button.addEventListener('click', () => exportReport(button, () => ReporteAPI.exportarReporteSemanal(report.reporteId)));
                row.append(element('span', '', label), button);
                return row;
            }));
        } catch {
            if (version === historyVersion) historyList.replaceChildren(element('p', 'dash-empty', 'No se pudo cargar el historial. Ciérralo y ábrelo para reintentar.'));
        }
    }

    const user = dataStore.getCurrentUser();
    if (!localStorage.getItem('accessToken') || !user) {
        location.replace('../login.html');
        return;
    }
    if (user.rol !== 'ADMIN') {
        location.replace('../index.html');
        return;
    }

    get('adminName').textContent = user.nombre || user.username || 'Mi perfil';
    initDate();

    get('logoutBtn').addEventListener('click', () => App.confirmAction('¿Deseas cerrar sesión?', () => {
        dataStore.logout();
        sessionStorage.removeItem('adminUser');
        location.href = '../login.html';
    }));
    get('pendingOrdersLink').addEventListener('click', () => selectOrder('PENDIENTE'));
    get('clearOrderFilter').addEventListener('click', () => {
        const previous = chart.querySelector('[aria-pressed="true"]');
        selectOrder('');
        previous?.focus();
    });
    chart.addEventListener('click', event => {
        const ring = event.target.closest('.dash-donut-ring');
        const status = ring ? getDonutStatus(event, ring) : event.target.closest('[data-order]')?.dataset.order;
        if (status) selectOrder(selectedOrder === status ? '' : status);
    });
    for (const button of stockButtons) {
        button.addEventListener('click', () => { selectedStock = button.dataset.stock; renderInventory(); });
    }
    for (const button of expiryButtons) {
        button.addEventListener('click', () => {
            selectedExpiry = button.dataset.expiry;
            renderExpiryAlerts();
        });
    }
    refresh.addEventListener('click', loadDashboard);

    daily.addEventListener('click', () => {
        if (dateField.reportValidity()) exportReport(daily, () => ReporteAPI.exportarReporteDiario(dateField.value));
    });
    weekly.addEventListener('click', () => {
        if (!dateField.reportValidity()) return;
        const [start, end] = reportRange(dateField.value);
        exportReport(weekly, async () => {
            const result = await ReporteAPI.generarReporteSemanal(start, end);
            if (result.status !== 'SUCCESS' || !result.reporte?.reporteId) throw new Error('Reporte no disponible');
            await ReporteAPI.exportarReporteSemanal(result.reporte.reporteId);
            if (history.open) loadReportHistory();
        });
    });
    history.addEventListener('toggle', () => { if (history.open) loadReportHistory(); });

    loadDashboard();
})();
