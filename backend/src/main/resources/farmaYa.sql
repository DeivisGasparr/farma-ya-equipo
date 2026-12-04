-- Roles
CREATE TABLE IF NOT EXISTS rol (
  rol_id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL UNIQUE
);

-- Usuarios (clientes/admin)
CREATE TABLE IF NOT EXISTS usuario (
  usuario_id INT AUTO_INCREMENT PRIMARY KEY,
  rol_id INT NOT NULL,
  nombre VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  telefono VARCHAR(30),
  password_hash VARCHAR(255) NOT NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (rol_id) REFERENCES rol(rol_id)
);

-- Direcciones
CREATE TABLE IF NOT EXISTS direccion (
  direccion_id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NULL,
  direccion_linea VARCHAR(255) NOT NULL,
  distrito VARCHAR(100),
  ciudad VARCHAR(100) DEFAULT 'Lima',
  referencia TEXT,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (usuario_id) REFERENCES usuario(usuario_id) ON DELETE SET NULL
);

-- proveedores 
CREATE TABLE IF NOT EXISTS proveedor (
  proveedor_id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(150) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS categoria_producto (
  categoria_id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS barra_categorias_tienda (
  id INT PRIMARY KEY,
  categorias TEXT NOT NULL
);

-- productos 
CREATE TABLE IF NOT EXISTS producto (
  producto_id INT AUTO_INCREMENT PRIMARY KEY,
  sku VARCHAR(100) UNIQUE,
  nombre VARCHAR(200) NOT NULL,
  descripcion TEXT,
  presentacion VARCHAR(100),
  principio_activo VARCHAR(200),
  precio DECIMAL(10,2) NOT NULL,
  categoria VARCHAR(100),
  imagen_url VARCHAR(500),  
  stock INT NOT NULL DEFAULT 0,  
  proveedor_id INT NULL,
  activo BOOLEAN DEFAULT TRUE,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  fecha_ingreso DATE NULL,
  fecha_caducidad DATE NULL,
  fecha_caducidad_de_prueba BOOLEAN NOT NULL DEFAULT FALSE,
  FOREIGN KEY (proveedor_id) REFERENCES proveedor(proveedor_id)
);

-- Stock por lote
CREATE TABLE IF NOT EXISTS loteproducto (
  lote_id INT AUTO_INCREMENT PRIMARY KEY,
  producto_id INT NOT NULL,
  numero_lote VARCHAR(100),
  cantidad INT NOT NULL DEFAULT 0,
  fecha_vencimiento DATE NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (producto_id) REFERENCES producto(producto_id) ON DELETE CASCADE,
  CONSTRAINT uk_producto_lote UNIQUE (producto_id, numero_lote)
);

-- Pedidos
CREATE TABLE IF NOT EXISTS pedido (
  pedido_id INT AUTO_INCREMENT PRIMARY KEY,
  numero_pedido VARCHAR(50) NOT NULL UNIQUE,
  usuario_id INT NULL,
  direccion_entrega_id INT NULL,
  repartidor_id INT NULL,
  estado VARCHAR(20) DEFAULT 'Pendiente' CHECK (estado IN ('Pendiente','Procesando','Entregado','Cancelado')),
  subtotal DECIMAL(10,2) DEFAULT 0,
  total DECIMAL(10,2) DEFAULT 0,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (usuario_id) REFERENCES usuario(usuario_id) ON DELETE SET NULL,
  FOREIGN KEY (direccion_entrega_id) REFERENCES direccion(direccion_id) ON DELETE SET NULL,
  FOREIGN KEY (repartidor_id) REFERENCES usuario(usuario_id) ON DELETE SET NULL
);

-- Detalle de pedido
CREATE TABLE IF NOT EXISTS detallepedido (
  detalle_pedido_id INT AUTO_INCREMENT PRIMARY KEY,
  pedido_id INT NOT NULL,
  producto_id INT NOT NULL,
  cantidad INT NOT NULL,
  precio_unit DECIMAL(10,2) NOT NULL,
  subtotal DECIMAL(10,2) NOT NULL,
  lote_id INT NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (pedido_id) REFERENCES pedido(pedido_id) ON DELETE CASCADE,
  FOREIGN KEY (producto_id) REFERENCES producto(producto_id),
  FOREIGN KEY (lote_id) REFERENCES loteproducto(lote_id) ON DELETE SET NULL
);

-- Pagos
CREATE TABLE IF NOT EXISTS pago (
  pago_id INT AUTO_INCREMENT PRIMARY KEY,
  pedido_id INT NOT NULL,
  metodo VARCHAR(50),
  monto DECIMAL(10,2) NOT NULL,
  estado_pago VARCHAR(20) DEFAULT 'Pendiente' CHECK (estado_pago IN ('Pagado','Pendiente','Fallido')),
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (pedido_id) REFERENCES pedido(pedido_id) ON DELETE CASCADE
);

-- Carrito 
CREATE TABLE IF NOT EXISTS carrito (
  carrito_id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NULL,
  session_token VARCHAR(255),
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (usuario_id) REFERENCES usuario(usuario_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS itemcarrito (
  item_carrito_id INT AUTO_INCREMENT PRIMARY KEY,
  carrito_id INT NOT NULL,
  producto_id INT NOT NULL,
  cantidad INT NOT NULL DEFAULT 1,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (carrito_id) REFERENCES carrito(carrito_id) ON DELETE CASCADE,
  FOREIGN KEY (producto_id) REFERENCES producto(producto_id) ON DELETE CASCADE,
  CONSTRAINT uk_carrito_producto UNIQUE (carrito_id, producto_id)
);

-- Reportes de Ventas Semanales
CREATE TABLE IF NOT EXISTS reporteventasemanal (
  reporte_id INT AUTO_INCREMENT PRIMARY KEY,
  semana_inicio DATE NOT NULL,
  semana_fin DATE NOT NULL,
  year_semana VARCHAR(10) NOT NULL, -- Formato: "2025-W01"
  total_pedidos INT DEFAULT 0,
  total_productos_vendidos INT DEFAULT 0,
  total_ingresos DECIMAL(12,2) DEFAULT 0.00,
  producto_mas_vendido_id INT NULL,
  categoria_mas_vendida VARCHAR(100),
  generado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (producto_mas_vendido_id) REFERENCES producto(producto_id),
  CONSTRAINT uk_year_semana UNIQUE (year_semana)
);

-- Detalle de Ventas por producto Semanal
CREATE TABLE IF NOT EXISTS detalleventasemanalproducto (
  detalle_id INT AUTO_INCREMENT PRIMARY KEY,
  reporte_id INT NOT NULL,
  producto_id INT NOT NULL,
  cantidad_vendida INT NOT NULL,
  total_ingresos DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (reporte_id) REFERENCES reporteventasemanal(reporte_id) ON DELETE CASCADE,
  FOREIGN KEY (producto_id) REFERENCES producto(producto_id),
  CONSTRAINT uk_reporte_producto UNIQUE (reporte_id, producto_id)
);

-- Los nombres de las vistas coinciden con los que usa Hibernate.
-- Las vistas reutilizan las tablas de reportes de instalaciones existentes.
SET @farmaya_report_view_sql = IF(
  EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = 'reporte_venta_semanal'),
  'SELECT 1',
  'CREATE VIEW reporte_venta_semanal AS SELECT reporte_id, semana_inicio, semana_fin, year_semana, total_pedidos, total_productos_vendidos, total_ingresos, producto_mas_vendido_id, categoria_mas_vendida, generado_en FROM reporteventasemanal'
);
PREPARE farmaya_report_view FROM @farmaya_report_view_sql;
EXECUTE farmaya_report_view;
DEALLOCATE PREPARE farmaya_report_view;

SET @farmaya_detail_view_sql = IF(
  EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = 'detalle_venta_semanal_producto'),
  'SELECT 1',
  'CREATE VIEW detalle_venta_semanal_producto AS SELECT detalle_id, reporte_id, producto_id, cantidad_vendida, total_ingresos FROM detalleventasemanalproducto'
);
PREPARE farmaya_detail_view FROM @farmaya_detail_view_sql;
EXECUTE farmaya_detail_view;
DEALLOCATE PREPARE farmaya_detail_view;

-- Datos iniciales
INSERT IGNORE INTO rol (nombre) VALUES ('ADMIN'), ('CLIENTE');
INSERT IGNORE INTO rol (rol_id, nombre) VALUES (35, 'DELIVERY');

COMMIT;

-- ####################################################################################
-- INSERTAR LOS proveedorES
-- ####################################################################################
INSERT IGNORE INTO proveedor (nombre) VALUES
('GENOMMA LAB'), ('IQFARMA'), ('ROEMMERS S.A.'), ('AC FARMA'), ('PORTUGAL'),
('CONFINASA'), ('NATURGEN'), ('NATURGEN-PQ'), ('UNIMED'), ('SHERFARMA'),
('FARMINDUSTRIA'), ('CAFERMA S.A.'), ('LUSA'), ('LANSIER'), ('LUKOLL'),
('OTHON'), ('PHARMAGEN'), ('GENFAR'), ('MEDIFARMA S.A.'), ('TEVA PERU'),
('GSK-LAB'), ('DEUTSCHE PHARMA'), ('BIOTOSCANA'), ('DEXCEL'), ('PERUFARMA'),
('DRONNVELS'), ('FARMAKONSUMA'), ('SAVAL'), ('VITA PHARMA'), ('ALBIS'),
('GRUNENTHAL'), ('INDURETA'), ('BAGO'), ('MEGA LABS'), ('SIEGFRIED'),
('REFASA'), ('ROPSOHN LABS'), ('RB HEALTH'), ('DISTRIBUIDORA'), ('LABORATORIO'),
('BAYER-PERUFARMA'), ('GLAXOSMITHKLINE'), ('CLASS'), ('SANOFI AVENTIS'),
('LABORATORIOS AC'), ('GEOFMAN'), ('LAFRANCOL'), ('EUROFARMA'), ('INTI'),
('TECNOFARMA'), ('AZ PHARMA'), ('HERSIL'), ('PFIZER');
COMMIT;


-- Las fotos de muestra se vinculan por producto y presentación. NULL indica que no hay una foto verificada.
INSERT IGNORE INTO producto (sku, nombre, presentacion, principio_activo, precio, categoria, imagen_url, stock, proveedor_id, activo) VALUES
('PROD-TXT-001', '3-GEL SUSP', 'Caja x 20 Sobres', 'MAGALDRATO+SIMETICONA', 55.00, 'Gastroenterología', '/img_2.png', 55, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENOMMA LAB' LIMIT 1), TRUE),
('PROD-TXT-002', 'ABRILAR E.F. JARABE', 'Frasco x 200 ML', 'HEDERA HELIX', 42.00, 'Respiratorio', NULL, 42, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-003', 'ACIBELMAX COMPRIMIDOS', 'Caja x 100', 'MAGALDRATO+SIMETICONA', 80.00, 'Gastroenterología', NULL, 80, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-004', 'ACICLOVIR 200 MG', 'Caja x 35 tabletas', 'ACICLOVIR', 9.00, 'Antivirales', NULL, 9, (SELECT proveedor_id FROM proveedor WHERE nombre = 'IQFARMA' LIMIT 1), TRUE),
('PROD-TXT-005', 'ACICLOVIR 5% CREMA', 'Tubo x 15 GR', 'ACICLOVIR', 8.50, 'Dermatología', NULL, 8, (SELECT proveedor_id FROM proveedor WHERE nombre = 'PORTUGAL' LIMIT 1), TRUE),
('PROD-TXT-006', 'ACIDO FUSIDICO 2% CREMA', 'Tubo x 15 GR', 'ACIDO FUSIDICO', 20.00, 'Dermatología', '/img_17.png', 20, (SELECT proveedor_id FROM proveedor WHERE nombre = 'CONFINASA' LIMIT 1), TRUE),
('PROD-TXT-007', 'ACIDO FOLICO 0.5 MG', 'Caja x 100 tabletas', 'ACIDO FOLICO', 4.00, 'Vitaminas', '/img_16.png', 4, (SELECT proveedor_id FROM proveedor WHERE nombre = 'SHERFARMA' LIMIT 1), TRUE),
('PROD-TXT-008', 'ACIDO TRANEXAMICO 500 MG', 'Caja x 20 tabletas', 'ACIDO TRANEXAMICO', 69.00, 'Hematología', NULL, 69, (SELECT proveedor_id FROM proveedor WHERE nombre = 'HERSIL' LIMIT 1), TRUE),
('PROD-TXT-009', 'ACROBRONQUIOL COMPUESTO JARABE', 'Frasco x 120 ML', 'AMBROXOL+CLEMBUTEROL', 19.50, 'Respiratorio', NULL, 19, (SELECT proveedor_id FROM proveedor WHERE nombre = 'PORTUGAL' LIMIT 1), TRUE),
('PROD-TXT-010', 'ACTIMEN 500MG', 'Caja x 100 Tabletas', 'L-ARGININA', 114.00, 'Vitaminas', NULL, 114, (SELECT proveedor_id FROM proveedor WHERE nombre = 'DISTRIBUIDORA' LIMIT 1), TRUE),
('PROD-TXT-011', 'ADALAT OROS 30MG', 'Caja x 30 Comprimidos', 'NIFEDIPINO', 56.50, 'Cardiovasculares', NULL, 56, (SELECT proveedor_id FROM proveedor WHERE nombre = 'BAYER-PERUFARMA' LIMIT 1), TRUE),
('PROD-TXT-012', 'AERO-OM 40 MG/ML GOTAS', 'Frasco x 15 ML', 'SIMETICONA', 20.00, 'Gastroenterología', NULL, 20, (SELECT proveedor_id FROM proveedor WHERE nombre = 'UNIMED' LIMIT 1), TRUE),
('PROD-TXT-013', 'AFLAREX 0.1% OFTALMICO', 'Frasco x 5 ML', 'FLUOROMETOLONA ACETATO', 29.50, 'Oftalmológicos', NULL, 29, (SELECT proveedor_id FROM proveedor WHERE nombre = 'AC FARMA' LIMIT 1), TRUE),
('PROD-TXT-014', 'ALBENDAZOL 200 MG', 'Caja x 100 tabletas', 'ALBENDAZOL', 35.00, 'Antiparasitarios', '/img_33.png', 35, (SELECT proveedor_id FROM proveedor WHERE nombre = 'IQFARMA' LIMIT 1), TRUE),
('PROD-TXT-015', 'ALERCET 10 MG', 'Caja x 100 tabletas', 'CETIRIZINA', 28.50, 'Antialérgicos', NULL, 28, (SELECT proveedor_id FROM proveedor WHERE nombre = 'CAFERMA S.A.' LIMIT 1), TRUE),
('PROD-TXT-016', 'ALERCAS 5 MG', 'Caja x 30 tabletas', 'LEVOCETIRIZINA', 48.00, 'Antialérgicos', NULL, 48, (SELECT proveedor_id FROM proveedor WHERE nombre = 'LUSA' LIMIT 1), TRUE),
('PROD-TXT-017', 'ALERFAST 180 MG', 'Caja x 10 tabletas', 'FEXOFENADINA', 38.90, 'Antialérgicos', NULL, 38, (SELECT proveedor_id FROM proveedor WHERE nombre = 'LANSIER' LIMIT 1), TRUE),
('PROD-TXT-018', 'ALERGICAL D NF JARABE', 'Frasco x 60 ML', 'CLORFENAMINA+PSEUDOEFEDRINA', 12.00, 'Antigripales', NULL, 12, (SELECT proveedor_id FROM proveedor WHERE nombre = 'LUKOLL' LIMIT 1), TRUE),
('PROD-TXT-019', 'ALERLIV 5 MG', 'Caja x 10 tabletas', 'LEVOCETIRIZINA', 20.00, 'Antialérgicos', NULL, 20, (SELECT proveedor_id FROM proveedor WHERE nombre = 'OTHON' LIMIT 1), TRUE),
('PROD-TXT-020', 'ALERPRIV 10 MG', 'Caja x 100 tabletas', 'LORATADINA', 48.50, 'Antialérgicos', NULL, 48, (SELECT proveedor_id FROM proveedor WHERE nombre = 'PHARMAGEN' LIMIT 1), TRUE),
('PROD-TXT-021', 'ALFATIL 250 MG/5ML SUSP.', 'Frasco x 100 ML', 'CEFACLOR', 42.00, 'Antibióticos', NULL, 42, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-022', 'ALIVIAMAX RAPIDA ACCION', 'Caja x 100 cápsulas', 'IBUPROFENO+CAFEINA', 45.00, 'Analgésicos', NULL, 45, (SELECT proveedor_id FROM proveedor WHERE nombre = 'MEDIFARMA S.A.' LIMIT 1), TRUE),
('PROD-TXT-023', 'AMBROMED', 'Caja x 100 comprimidos', 'CLONIXINATO DE LISINA', 70.00, 'Analgésicos', NULL, 70, (SELECT proveedor_id FROM proveedor WHERE nombre = 'AZ PHARMA' LIMIT 1), TRUE),
('PROD-TXT-024', 'AMOVAL 500 MG', 'Caja x 100 cápsulas', 'AMOXICILINA', 42.50, 'Antibióticos', NULL, 42, (SELECT proveedor_id FROM proveedor WHERE nombre = 'TEVA PERU' LIMIT 1), TRUE),
('PROD-TXT-025', 'AMOXICILINA 500 MG + ACIDO CLAVULANICO 125 MG', 'Caja x 100 tabletas', 'AMOXICILINA+AC.CLAVULANICO', 150.00, 'Antibióticos', '/img_62.png', 150, (SELECT proveedor_id FROM proveedor WHERE nombre = 'IQFARMA' LIMIT 1), TRUE),
('PROD-TXT-026', 'ANDROCUR 50MG', 'Caja x 20 Tabletas', 'CIPROTERONA', 112.50, 'Hormonales', NULL, 112, (SELECT proveedor_id FROM proveedor WHERE nombre = 'BAYER-PERUFARMA' LIMIT 1), TRUE),
('PROD-TXT-027', 'ANFIBOL 200MG', 'Caja x 10 Tabletas', 'CEFIXIMA', 70.00, 'Antibióticos', NULL, 70, (SELECT proveedor_id FROM proveedor WHERE nombre = 'REFASA' LIMIT 1), TRUE),
('PROD-TXT-028', 'APIRON 250MG/5ML JBE', 'Frasco x 60 ML', 'NAPROXENO', 12.00, 'Analgésicos', NULL, 12, (SELECT proveedor_id FROM proveedor WHERE nombre = 'SIEGFRIED' LIMIT 1), TRUE),
('PROD-TXT-029', 'ARTRILASE 37.5/325MG', 'Caja x 20 Tabletas', 'TRAMADOL+PARACETAMOL', 42.50, 'Analgésicos', NULL, 42, (SELECT proveedor_id FROM proveedor WHERE nombre = 'MEGA LABS' LIMIT 1), TRUE),
('PROD-TXT-030', 'ARTRONIL FORTE CAPSULAS', 'Caja x 100', 'IBUPROFENO+ORFENADRINA', 45.00, 'Analgésicos', NULL, 45, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENOMMA LAB' LIMIT 1), TRUE),
('PROD-TXT-031', 'ARTROSAMIN 1.5GR/2.5GR SOBRES', 'Caja x 15', 'GLUCOSAMINA+CONDROITINA', 85.00, 'Suplementos', NULL, 85, (SELECT proveedor_id FROM proveedor WHERE nombre = 'BAGO' LIMIT 1), TRUE),
('PROD-TXT-032', 'ASAWIN 81MG', 'Caja x 100 Tabletas', 'ACIDO ACETILSALICILICO', 13.50, 'Cardiovasculares', NULL, 13, (SELECT proveedor_id FROM proveedor WHERE nombre = 'INDURETA' LIMIT 1), TRUE),
('PROD-TXT-033', 'ATARAX 10 MG', 'Caja x 30 tabletas', 'HIDROXIZINA', 28.50, 'Ansiolíticos', NULL, 28, (SELECT proveedor_id FROM proveedor WHERE nombre = 'TECNOFARMA' LIMIT 1), TRUE),
('PROD-TXT-034', 'ATEPLAX 75MG', 'Caja x 100 Tabletas', 'CLOPIDOGREL', 140.00, 'Cardiovasculares', NULL, 140, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GRUNENTHAL' LIMIT 1), TRUE),
('PROD-TXT-035', 'ATIZOR 200MG', 'Caja x 100 Tabletas', 'ITRACONAZOL', 100.00, 'Antifúngicos', NULL, 100, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ALBIS' LIMIT 1), TRUE),
('PROD-TXT-036', 'ATORVASTATINA 20 MG', 'Caja x 30 tabletas', 'ATORVASTATINA', 37.00, 'Cardiovasculares', NULL, 37, (SELECT proveedor_id FROM proveedor WHERE nombre = 'CAFERMA S.A.' LIMIT 1), TRUE),
('PROD-TXT-037', 'ATURAL 850MG', 'Caja x 30 Tabletas', 'METFORMINA', 14.50, 'Antidiabéticos', NULL, 14, (SELECT proveedor_id FROM proveedor WHERE nombre = 'VITA PHARMA' LIMIT 1), TRUE),
('PROD-TXT-038', 'AZITRIN 200MG/5ML JBE', 'Frasco x 15 ML', 'AZITROMICINA', 10.00, 'Antibióticos', NULL, 10, (SELECT proveedor_id FROM proveedor WHERE nombre = 'SAVAL' LIMIT 1), TRUE),
('PROD-TXT-039', 'AZITROX 200MG/5ML JBE', 'Frasco x 30 ML', 'AZITROMICINA', 20.00, 'Antibióticos', NULL, 20, (SELECT proveedor_id FROM proveedor WHERE nombre = 'FARMAKONSUMA' LIMIT 1), TRUE),
('PROD-TXT-040', 'AZITROMICINA 500 MG', 'Caja x 15 tabletas', 'AZITROMICINA', 42.50, 'Antibióticos', NULL, 42, (SELECT proveedor_id FROM proveedor WHERE nombre = 'IQFARMA' LIMIT 1), TRUE),
('PROD-TXT-041', 'AMBROXOL 30 MG', 'Caja x 100 Tabletas', 'AMBROXOL', 30.00, 'Respiratorio', NULL, 30, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-042', 'AMIKACINA 100MG/2ML', 'Caja x 1 Ampolla', 'AMIKACINA', 4.50, 'Antibióticos', NULL, 4, (SELECT proveedor_id FROM proveedor WHERE nombre = 'MEDIFARMA S.A.' LIMIT 1), TRUE),
('PROD-TXT-043', 'AMIKACINA 500MG/2ML', 'Caja x 100 Ampollas', 'AMIKACINA', 380.00, 'Antibióticos', NULL, 380, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-044', 'AMINOFILINA 250MG/10ML', 'Caja x 100 Ampollas', 'AMINOFILINA', 80.00, 'Respiratorio', NULL, 80, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-045', 'AMIODARONA 200 MG', 'Caja x 20 Tabletas', 'AMIODARONA', 35.00, 'Cardiovasculares', NULL, 35, (SELECT proveedor_id FROM proveedor WHERE nombre = 'MEDIFARMA S.A.' LIMIT 1), TRUE),
('PROD-TXT-046', 'AMITRIPTILINA 25 MG', 'Caja x 30 Tabletas', 'AMITRIPTILINA', 15.00, 'Antidepresivos', NULL, 15, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-047', 'AMLODIPINO 10 MG', 'Caja x 100 Tabletas', 'AMLODIPINO', 45.00, 'Cardiovasculares', '/img_59.png', 45, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-048', 'AMOXICILINA 125 MG/5ML', 'Frasco x 60 ML', 'AMOXICILINA', 4.50, 'Antibióticos', NULL, 4, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-049', 'AMOXICILINA 250 MG/5ML', 'Frasco x 60 ML', 'AMOXICILINA', 5.50, 'Antibióticos', '/img_66.png', 5, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-050', 'AMOXICILINA 500 MG', 'Caja x 500 Cápsulas', 'AMOXICILINA', 120.00, 'Antibióticos', NULL, 120, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-051', 'AMOXICILINA 875 MG + ACIDO CLAVULANICO 125 MG', 'Caja x 14 Tabletas', 'AMOXICILINA+AC.CLAVULANICO', 85.00, 'Antibióticos', '/img_11.png', 85, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-052', 'AMPICILINA 1 G', 'Caja x 100 Frascos', 'AMPICILINA', 350.00, 'Antibióticos', NULL, 350, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-053', 'AMPICILINA 500 MG', 'Caja x 100 Cápsulas', 'AMPICILINA', 40.00, 'Antibióticos', NULL, 40, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-054', 'APRONAX 550 MG', 'Caja x 60 Tabletas', 'NAPROXENO', 120.00, 'Analgésicos', NULL, 120, (SELECT proveedor_id FROM proveedor WHERE nombre = 'BAYER-PERUFARMA' LIMIT 1), TRUE),
('PROD-TXT-055', 'ARADOI 50 MG', 'Caja x 30 Tabletas', 'LOSARTAN', 45.00, 'Cardiovasculares', NULL, 45, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-056', 'ARTRICAM 15 MG', 'Caja x 100 Tabletas', 'MELOXICAM', 80.00, 'Analgésicos', NULL, 80, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-057', 'ARTRIDEN 4 MG', 'Caja x 10 Tabletas', 'TIOCOLCHICOSIDO', 30.00, 'Relajantes Musculares', NULL, 30, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-058', 'ARTRINEO 200 MG', 'Caja x 20 Cápsulas', 'CELECOXIB', 60.00, 'Analgésicos', NULL, 60, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-059', 'ARTROFLEX 1.5 G', 'Caja x 30 Sobres', 'GLUCOSAMINA', 90.00, 'Suplementos', NULL, 90, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-060', 'ARTROX 90 MG', 'Caja x 14 Tabletas', 'ETORICOXIB', 70.00, 'Analgésicos', NULL, 70, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-061', 'ASAWIN 81 MG', 'Caja x 100 Tabletas', 'ACIDO ACETILSALICILICO', 13.50, 'Cardiovasculares', NULL, 13, (SELECT proveedor_id FROM proveedor WHERE nombre = 'INDURETA' LIMIT 1), TRUE),
('PROD-TXT-062', 'ATEPLAX 75 MG', 'Caja x 100 Tabletas', 'CLOPIDOGREL', 140.00, 'Cardiovasculares', NULL, 140, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GRUNENTHAL' LIMIT 1), TRUE),
('PROD-TXT-063', 'ATIZOR 200 MG', 'Caja x 100 Tabletas', 'ITRACONAZOL', 100.00, 'Antifúngicos', NULL, 100, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ALBIS' LIMIT 1), TRUE),
('PROD-TXT-064', 'ATORVASTATINA 20 MG', 'Caja x 30 tabletas', 'ATORVASTATINA', 37.00, 'Cardiovasculares', NULL, 37, (SELECT proveedor_id FROM proveedor WHERE nombre = 'CAFERMA S.A.' LIMIT 1), TRUE),
('PROD-TXT-065', 'ATURAL 850 MG', 'Caja x 30 Tabletas', 'METFORMINA', 14.50, 'Antidiabéticos', NULL, 14, (SELECT proveedor_id FROM proveedor WHERE nombre = 'VITA PHARMA' LIMIT 1), TRUE),
('PROD-TXT-066', 'AZITRIN 200MG/5ML JBE', 'Frasco x 15 ML', 'AZITROMICINA', 10.00, 'Antibióticos', NULL, 10, (SELECT proveedor_id FROM proveedor WHERE nombre = 'SAVAL' LIMIT 1), TRUE),
('PROD-TXT-067', 'AZITROX 200MG/5ML JBE', 'Frasco x 30 ML', 'AZITROMICINA', 20.00, 'Antibióticos', NULL, 20, (SELECT proveedor_id FROM proveedor WHERE nombre = 'FARMAKONSUMA' LIMIT 1), TRUE),
('PROD-TXT-068', 'AZITROMICINA 500 MG', 'Caja x 15 tabletas', 'AZITROMICINA', 42.50, 'Antibióticos', NULL, 42, (SELECT proveedor_id FROM proveedor WHERE nombre = 'IQFARMA' LIMIT 1), TRUE),
('PROD-TXT-069', 'ALCOHOL 70%', 'Botella x 1 L', 'ALCOHOL ETILICO', 10.00, 'Primeros Auxilios', NULL, 200, (SELECT proveedor_id FROM proveedor WHERE nombre = 'LABORATORIO' LIMIT 1), TRUE),
('PROD-TXT-070', 'ALGODON', 'Bolsa x 100 G', 'ALGODON', 5.00, 'Primeros Auxilios', NULL, 300, (SELECT proveedor_id FROM proveedor WHERE nombre = 'LABORATORIO' LIMIT 1), TRUE),
('PROD-TXT-071', 'AGUA OXIGENADA 10 VOL', 'Botella x 120 ML', 'PEROXIDO DE HIDROGENO', 3.00, 'Primeros Auxilios', NULL, 250, (SELECT proveedor_id FROM proveedor WHERE nombre = 'LABORATORIO' LIMIT 1), TRUE),
('PROD-TXT-072', 'APRACUR FORTE', 'Caja x 100 Tabletas', 'PARACETAMOL+CLORFENAMINA+CAFEINA', 40.00, 'Antigripales', NULL, 150, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-073', 'ACETAMINOFEN 500 MG', 'Caja x 100 Tabletas', 'ACETAMINOFEN', 10.00, 'Analgésicos', NULL, 500, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-074', 'ACICLOVIR 800 MG', 'Caja x 35 Tabletas', 'ACICLOVIR', 50.00, 'Antivirales', NULL, 80, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-075', 'AEROFLUX JARABE', 'Frasco x 120 ML', 'SALBUTAMOL+AMBROXOL', 25.00, 'Respiratorio', NULL, 100, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-076', 'ALBENDAZOL 400 MG', 'Caja x 50 Tabletas', 'ALBENDAZOL', 60.00, 'Antiparasitarios', NULL, 120, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-077', 'ALERGINA 10 MG', 'Caja x 100 Tabletas', 'LORATADINA', 30.00, 'Antialérgicos', NULL, 200, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-078', 'ALIVIUM 400 MG', 'Caja x 20 Cápsulas', 'IBUPROFENO', 15.00, 'Analgésicos', NULL, 180, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-079', 'ALOPURINOL 300 MG', 'Caja x 100 Tabletas', 'ALOPURINOL', 40.00, 'Analgésicos', NULL, 90, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-080', 'ALPRAZOLAM 0.5 MG', 'Caja x 30 Tabletas', 'ALPRAZOLAM', 25.00, 'Ansiolíticos', NULL, 110, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-081', 'AMBROXOL 15 MG/5ML JARABE', 'Frasco x 120 ML', 'AMBROXOL', 8.00, 'Respiratorio', '/img_47.png', 300, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-082', 'AMIKACINA 500 MG/2ML INYECTABLE', 'Caja x 1 Ampolla', 'AMIKACINA', 7.00, 'Antibióticos', '/img_53.png', 150, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-083', 'AMINOFILINA 100 MG', 'Caja x 20 Tabletas', 'AMINOFILINA', 12.00, 'Respiratorio', NULL, 130, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-084', 'AMIODARONA 200 MG', 'Caja x 20 Tabletas', 'AMIODARONA', 35.00, 'Cardiovasculares', NULL, 80, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-085', 'AMITRIPTILINA 25 MG', 'Caja x 30 Tabletas', 'AMITRIPTILINA', 15.00, 'Antidepresivos', NULL, 100, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-086', 'AMLODIPINO 5 MG', 'Caja x 30 Tabletas', 'AMLODIPINO', 20.00, 'Cardiovasculares', NULL, 160, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-087', 'AMOXICILINA 500 MG', 'Caja x 100 Cápsulas', 'AMOXICILINA', 30.00, 'Antibióticos', '/img_69.png', 400, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-088', 'AMOXICILINA 250 MG/5ML SUSPENSION', 'Frasco x 60 ML', 'AMOXICILINA', 6.00, 'Antibióticos', '/img_66.png', 250, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-089', 'AMPICILINA 500 MG', 'Caja x 100 Cápsulas', 'AMPICILINA', 40.00, 'Antibióticos', NULL, 350, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-090', 'ANTALGINA 500 MG', 'Caja x 100 Tabletas', 'METAMIZOL SODICO', 20.00, 'Analgésicos', NULL, 300, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-091', 'ASPIRINA 100 MG', 'Caja x 100 Tabletas', 'ACIDO ACETILSALICILICO', 15.00, 'Cardiovasculares', '/img_105.png', 280, (SELECT proveedor_id FROM proveedor WHERE nombre = 'BAYER-PERUFARMA' LIMIT 1), TRUE),
('PROD-TXT-092', 'ATENOLOL 100 MG', 'Caja x 30 Tabletas', 'ATENOLOL', 18.00, 'Cardiovasculares', NULL, 140, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-093', 'ATORVASTATINA 10 MG', 'Caja x 30 Tabletas', 'ATORVASTATINA', 30.00, 'Cardiovasculares', NULL, 110, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-094', 'AZITROMICINA 500 MG', 'Caja x 3 Tabletas', 'AZITROMICINA', 15.00, 'Antibióticos', NULL, 200, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-095', 'AZITROMICINA 200 MG/5ML SUSPENSION', 'Frasco x 15 ML', 'AZITROMICINA', 12.00, 'Antibióticos', '/img_119.png', 130, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-096', 'ACETILCISTEINA 600 MG', 'Caja x 10 Sobres', 'ACETILCISTEINA', 25.00, 'Respiratorio', NULL, 100, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-097', 'ACIDO ALENDRONICO 70 MG', 'Caja x 4 Tabletas', 'ACIDO ALENDRONICO', 40.00, 'Metabolismo Oseo', NULL, 70, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-098', 'ACIDO MICOFENOLICO 500 MG', 'Caja x 50 Tabletas', 'ACIDO MICOFENOLICO', 250.00, 'Inmunosupresores', NULL, 30, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-099', 'ACIDO URSODEOXICOLICO 300 MG', 'Caja x 20 Tabletas', 'ACIDO URSODEOXICOLICO', 80.00, 'Gastroenterología', NULL, 50, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-100', 'ACIDO VALPROICO 250 MG', 'Caja x 30 Tabletas', 'ACIDO VALPROICO', 35.00, 'Neurología', NULL, 90, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-101', 'ACTRON 600 MG', 'Caja x 10 Cápsulas', 'IBUPROFENO', 12.00, 'Analgésicos', NULL, 180, (SELECT proveedor_id FROM proveedor WHERE nombre = 'BAYER-PERUFARMA' LIMIT 1), TRUE),
('PROD-TXT-102', 'ADACEL', 'Jeringa Prellenada', 'VACUNA DTPA', 150.00, 'Vacunas', NULL, 40, (SELECT proveedor_id FROM proveedor WHERE nombre = 'SANOFI AVENTIS' LIMIT 1), TRUE),
('PROD-TXT-103', 'ADRENALINA 1 MG/ML', 'Caja x 100 Ampollas', 'ADRENALINA', 180.00, 'Cardiovasculares', NULL, 60, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-104', 'AGRASTAT 0.25 MG/ML', 'Frasco x 50 ML', 'TIROFIBAN', 450.00, 'Cardiovasculares', NULL, 20, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-105', 'ALDACTONE-A 25 MG', 'Caja x 20 Tabletas', 'ESPIRONOLACTONA', 22.00, 'Cardiovasculares', NULL, 110, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-106', 'ALENDRONATO 70 MG', 'Caja x 4 Tabletas', 'ALENDRONATO', 35.00, 'Metabolismo Oseo', NULL, 80, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-107', 'ALERFORT', 'Frasco x 120 ML', 'DEXCLORFENIRAMINA+BETAMETASONA', 28.00, 'Antialérgicos', NULL, 100, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-108', 'ALFADOM 250 MG', 'Caja x 30 Tabletas', 'METILDOPA', 40.00, 'Cardiovasculares', NULL, 90, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-109', 'ALIZAPRIDA 50 MG', 'Caja x 20 Tabletas', 'ALIZAPRIDA', 30.00, 'Antieméticos', NULL, 120, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-110', 'ALPROSTADIL 20 MCG', 'Caja x 1 Ampolla', 'ALPROSTADIL', 80.00, 'Urología', NULL, 50, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-111', 'ALTACEF 500 MG', 'Caja x 10 Tabletas', 'CEFUROXIMA', 60.00, 'Antibióticos', NULL, 100, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-112', 'AMBROXOL CLENBUTEROL JARABE', 'Frasco x 120 ML', 'AMBROXOL+CLENBUTEROL', 18.00, 'Respiratorio', NULL, 150, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-113', 'AMIKACINA 500 MG/2ML', 'Caja x 10 Ampollas', 'AMIKACINA', 60.00, 'Antibióticos', '/img_56.png', 120, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-114', 'AMOXIDAL DUO 1 G', 'Caja x 14 Tabletas', 'AMOXICILINA', 50.00, 'Antibióticos', NULL, 180, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-115', 'AMPICILINA + SULBACTAM 1.5 G', 'Caja x 1 Frasco', 'AMPICILINA+SULBACTAM', 25.00, 'Antibióticos', NULL, 200, (SELECT proveedor_id FROM proveedor WHERE nombre = 'GENFAR' LIMIT 1), TRUE),
('PROD-TXT-116', 'ANALGAN 1 G', 'Caja x 10 Tabletas', 'PARACETAMOL', 8.00, 'Analgésicos', NULL, 300, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-117', 'ANSAID 100 MG', 'Caja x 20 Tabletas', 'FLURBIPROFENO', 30.00, 'Analgésicos', NULL, 120, (SELECT proveedor_id FROM proveedor WHERE nombre = 'ROEMMERS S.A.' LIMIT 1), TRUE),
('PROD-TXT-118', 'APIDRA 100 UI/ML', 'Pluma Precargada', 'INSULINA GLULISINA', 90.00, 'Antidiabéticos', NULL, 70, (SELECT proveedor_id FROM proveedor WHERE nombre = 'SANOFI AVENTIS' LIMIT 1), TRUE),
('PROD-TXT-119', 'APRONAX 275 MG', 'Caja x 20 Tabletas', 'NAPROXENO', 35.00, 'Analgésicos', NULL, 150, (SELECT proveedor_id FROM proveedor WHERE nombre = 'BAYER-PERUFARMA' LIMIT 1), TRUE),
('PROD-TXT-120', 'ARAVA 20 MG', 'Caja x 30 Tabletas', 'LEFLUNOMIDA', 300.00, 'Antirreumáticos', NULL, 40, (SELECT proveedor_id FROM proveedor WHERE nombre = 'SANOFI AVENTIS' LIMIT 1), TRUE);


-- Fichas transcritas del envase. Precios en soles e inventario de demostración para el proyecto académico.
INSERT IGNORE INTO producto (sku, nombre, presentacion, precio, categoria, imagen_url, stock, activo) VALUES
('FOTO-001', 'AB-Broncol NF 1200', 'Polvo para suspensión inyectable: 1 vial + 1 ampolla de solvente de 5 mL', 20.00, 'Antibióticos', '/img_1.png', 1, TRUE),
('FOTO-003', 'Abrilar EA 575', 'Jarabe, frasco de 100 mL', 25.00, 'Respiratorio', '/img_3.png', 20, TRUE),
('FOTO-004', 'Abrimed Forte 70 mg/5 mL', 'Solución oral', 25.00, 'Respiratorio', '/img_4.png', 20, TRUE),
('FOTO-005', 'Abrimed 35 mg/5 mL', 'Jarabe, frasco de 120 mL', 25.00, 'Respiratorio', '/img_5.png', 20, TRUE),
('FOTO-006', 'Aceite de ricino Genopharmaceutical', 'Caja de 50 cápsulas', 67.50, 'Gastroenterología', '/img_6.png', 20, TRUE),
('FOTO-007', 'Acetilcisteína 600 mg Labogen', 'Granulado para solución oral, caja de 50 sobres de 2 g', 25.00, 'Respiratorio', '/img_7.png', 20, TRUE),
('FOTO-008', 'Acetilcisteína 200 mg Labogen', 'Granulado para solución oral, caja de 50 sobres de 2 g', 25.00, 'Respiratorio', '/img_8.png', 20, TRUE),
('FOTO-009', 'Aci-Tip 800 mg + 60 mg/10 mL', 'Suspensión oral, frasco de 200 mL', 67.50, 'Gastroenterología', '/img_9.png', 20, TRUE),
('FOTO-010', 'Aci-Tip 800 mg + 40 mg', 'Caja de 20 comprimidos masticables', 67.50, 'Gastroenterología', '/img_10.png', 20, TRUE),
('FOTO-012', 'Aciclav 500 mg + 125 mg', 'Caja de 14 tabletas recubiertas', 40.00, 'Antibióticos', '/img_12.png', 20, TRUE),
('FOTO-013', 'Aciclovir 200 mg Portugal', 'Caja de 100 tabletas', 29.50, 'Antivirales', '/img_13.png', 20, TRUE),
('FOTO-014', 'Aciclovir 5 % Farmindustria', 'Crema, tubo de 5 g', 14.25, 'Dermatología', '/img_14.png', 20, TRUE),
('FOTO-015', 'Ácido acetilsalicílico 100 mg Labot', 'Caja de 100 tabletas', 37.00, 'Cardiovasculares', '/img_15.png', 20, TRUE),
('FOTO-018', 'Traxar-Fast 250 mg', 'Caja de 20 tabletas recubiertas', 69.00, 'Hematología', '/img_18.png', 20, TRUE),
('FOTO-019', 'Tranexpalm 1 g/10 mL', 'Solución inyectable, caja de 5 ampollas', 69.00, 'Hematología', '/img_19.png', 20, TRUE),
('FOTO-020', 'Acnomel', 'Crema color piel, tubo de 30 g', 14.25, 'Dermatología', '/img_20.png', 20, TRUE),
('FOTO-021', 'Acteril 5 mg/mL', 'Solución para nebulización, frasco de 10 mL', 25.00, 'Respiratorio', '/img_21.png', 20, TRUE),
('FOTO-022', 'Actualax 5 mg', 'Caja de 100 tabletas de liberación retardada', 67.50, 'Gastroenterología', '/img_22.png', 20, TRUE),
('FOTO-023', 'Aero-Sim 80 mg/mL sabor fresa', 'Gotas orales, frasco de 15 mL', 67.50, 'Gastroenterología', '/img_23.png', 20, TRUE),
('FOTO-024', 'Aero-Sim 80 mg/mL sabor anís', 'Gotas orales, frasco de 15 mL', 67.50, 'Gastroenterología', '/img_24.png', 20, TRUE),
('FOTO-025', 'Aero OM 100 mg/mL sabor fresa', 'Gotas orales, frasco de 15 mL', 67.50, 'Gastroenterología', '/img_25.png', 20, TRUE),
('FOTO-026', 'Aero OM 100 mg/mL sabor anís', 'Gotas orales, frasco de 15 mL', 67.50, 'Gastroenterología', '/img_26.png', 20, TRUE),
('FOTO-027', 'Aerospam NF 3,2 mg/mL', 'Gotas orales, frasco de 15 mL', 67.50, 'Gastroenterología', '/img_27.png', 20, TRUE),
('FOTO-028', 'Aerox 80 mg/mL', 'Gotas orales, frasco de 15 mL', 67.50, 'Gastroenterología', '/img_28.png', 20, TRUE),
('FOTO-029', 'Agua para inyección PharmaGen', 'Caja de 50 ampollas de 5 mL', 18.00, 'Material médico', '/img_29.png', 20, TRUE),
('FOTO-030', 'Agua estéril para inyección Pharma Genéricos', 'Caja de 100 ampollas de 5 mL', 18.00, 'Material médico', '/img_30.png', 20, TRUE),
('FOTO-031', 'Airum JAT', 'Jarabe, frasco de 120 mL', 25.00, 'Respiratorio', '/img_31.png', 20, TRUE),
('FOTO-032', 'Albendazol 100 mg/5 mL Farmindustria', 'Suspensión oral, caja de 2 frascos de 20 mL', 47.50, 'Antiparasitarios', '/img_32.png', 20, TRUE),
('FOTO-034', 'Albisec', 'Caja de 12 cápsulas', 20.00, 'Otros', '/img_34.png', 20, TRUE),
('FOTO-035', 'Alclimax 100 mg', 'Caja de 10 comprimidos recubiertos', 80.00, 'Urología', '/img_35.png', 20, TRUE),
('FOTO-036', 'Alclimax 50 mg', 'Caja de 10 comprimidos recubiertos', 80.00, 'Urología', '/img_36.png', 20, TRUE),
('FOTO-037', 'Alerdif sabor fresa', 'Jarabe, frasco de 60 mL', 30.00, 'Antialérgicos', '/img_37.png', 20, TRUE),
('FOTO-038', 'Alerfree-C 10 mg', 'Caja de 100 cápsulas blandas', 30.00, 'Antialérgicos', '/img_38.png', 20, TRUE),
('FOTO-039', 'Alergical Neo', 'Jarabe, frasco de 45 mL con vaso dosificador', 30.00, 'Antialérgicos', '/img_39.png', 20, TRUE),
('FOTO-040', 'Alergilab 5 mg', 'Caja de 100 tabletas', 30.00, 'Antialérgicos', '/img_40.png', 20, TRUE),
('FOTO-041', 'Alergilab 2,5 mg/5 mL', 'Jarabe, frasco de 60 mL', 30.00, 'Antialérgicos', '/img_41.png', 20, TRUE),
('FOTO-042', 'Alerliv 5 mg', 'Caja de 30 tabletas recubiertas', 30.00, 'Antialérgicos', '/img_42.png', 20, TRUE),
('FOTO-043', 'Alerplax 10 mg', 'Caja de 30 cápsulas blandas', 30.00, 'Antialérgicos', '/img_43.png', 20, TRUE),
('FOTO-044', 'Aller-Clort 10 mg/1 mL', 'Solución inyectable, caja de 1 ampolla', 30.00, 'Antialérgicos', '/img_44.png', 20, TRUE),
('FOTO-045', 'Alopurinol 100 mg IQFarma', 'Caja de 30 tabletas', 20.00, 'Otros', '/img_45.png', 20, TRUE),
('FOTO-046', 'Alprazolam 0,5 mg Farmindustria', 'Caja de 200 tabletas', 26.75, 'Ansiolíticos', '/img_46.png', 20, TRUE),
('FOTO-048', 'Ambroxol 15 mg/5 mL Farmindustria', 'Jarabe, frasco de 120 mL', 25.00, 'Respiratorio', '/img_48.png', 20, TRUE),
('FOTO-049', 'Ambroxol 30 mg/5 mL Farmindustria', 'Jarabe, frasco de 120 mL', 25.00, 'Respiratorio', '/img_49.png', 20, TRUE),
('FOTO-050', 'Ambroxol 30 mg/5 mL Portugal', 'Jarabe, frasco de 120 mL', 25.00, 'Respiratorio', '/img_50.png', 20, TRUE),
('FOTO-051', 'Amigdazol B 0,15 %', 'Solución para pulverización bucal en frasco', 12.50, 'Cuidado bucal', '/img_51.png', 20, TRUE),
('FOTO-052', 'Amigdazol Plus 5 mg + 1 mg', 'Caja de 120 comprimidos para chupar', 12.50, 'Cuidado bucal', '/img_52.png', 20, TRUE),
('FOTO-054', 'Itubiot-F 1 g/4 mL', 'Solución inyectable, caja de 1 ampolla', 40.00, 'Antibióticos', '/img_54.png', 20, TRUE),
('FOTO-055', 'Itubiot 500 mg/2 mL', 'Solución inyectable, caja de 10 ampollas', 40.00, 'Antibióticos', '/img_55.png', 20, TRUE),
('FOTO-057', 'Amiodarona 200 mg AC Farma', 'Caja de 100 tabletas recubiertas', 37.00, 'Cardiovasculares', '/img_57.png', 20, TRUE),
('FOTO-058', 'Amitriptilina 25 mg Farmindustria', 'Caja de 100 tabletas recubiertas', 15.00, 'Antidepresivos', '/img_58.png', 20, TRUE),
('FOTO-060', 'Amlodipino 5 mg Portugal', 'Caja de 100 tabletas', 37.00, 'Cardiovasculares', '/img_60.png', 20, TRUE),
('FOTO-061', 'Amlodipino 5 mg Farmindustria', 'Caja de 100 tabletas recubiertas', 37.00, 'Cardiovasculares', '/img_61.png', 20, TRUE),
('FOTO-063', 'Amoxicilina + ácido clavulánico 500 mg + 125 mg Dany', 'Caja de 10 tabletas recubiertas', 40.00, 'Antibióticos', '/img_63.png', 20, TRUE),
('FOTO-064', 'Amoxicilina + bromhexina 250 mg + 4 mg/5 mL Portugal', 'Polvo para suspensión oral, frasco de 60 mL', 40.00, 'Antibióticos', '/img_64.png', 20, TRUE),
('FOTO-065', 'Amoxicilina + bromhexina NF 500 mg + 8 mg Portugal', 'Caja de 100 cápsulas', 40.00, 'Antibióticos', '/img_65.png', 20, TRUE),
('FOTO-067', 'Amoxicilina 250 mg IQFarma', 'Caja de 100 tabletas recubiertas', 40.00, 'Antibióticos', '/img_67.png', 20, TRUE),
('FOTO-068', 'Bactamox 500 mg', 'Caja de 100 cápsulas', 40.00, 'Antibióticos', '/img_68.png', 20, TRUE),
('FOTO-070', 'Amoxicilina 500 mg Farmindustria', 'Caja de 100 tabletas', 40.00, 'Antibióticos', '/img_70.png', 20, TRUE),
('FOTO-071', 'Amoxiclin Dúo 875 mg', 'Caja de 50 tabletas recubiertas', 40.00, 'Antibióticos', '/img_71.png', 20, TRUE),
('FOTO-072', 'Amoxidal Dúo 875 mg', 'Caja de 14 comprimidos recubiertos', 40.00, 'Antibióticos', '/img_72.png', 20, TRUE),
('FOTO-073', 'Amoxidal Dúo 250 mg/5 mL', 'Polvo para suspensión oral, frasco para preparar 90 mL', 40.00, 'Antibióticos', '/img_73.png', 20, TRUE),
('FOTO-074', 'Amoxidal Dúo 500 mg/5 mL', 'Polvo para suspensión oral, frasco para preparar 60 mL', 40.00, 'Antibióticos', '/img_74.png', 20, TRUE),
('FOTO-076', 'Amoxidin Dúo 500 mg/5 mL', 'Polvo para suspensión oral, frasco de 60 mL', 40.00, 'Antibióticos', '/img_76.png', 20, TRUE),
('FOTO-077', 'Amoxil 250 mg/5 mL', 'Polvo para suspensión oral, frasco para preparar 60 mL', 40.00, 'Antibióticos', '/img_77.png', 20, TRUE),
('FOTO-078', 'Amoxipen 250 mg/5 mL', 'Polvo para suspensión oral, frasco de 60 mL', 40.00, 'Antibióticos', '/img_78.png', 20, TRUE),
('FOTO-079', 'Amoxicilina 500 mg IQFarma', 'Caja de 100 tabletas recubiertas', 40.00, 'Antibióticos', '/img_79.png', 20, TRUE),
('FOTO-080', 'Ampicilina 1 g Dany', 'Polvo para solución inyectable, caja de 10 viales', 40.00, 'Antibióticos', '/img_80.png', 20, TRUE),
('FOTO-081', 'Anafidol 100 mg/5 mL', 'Suspensión oral, frasco de 60 mL', 40.00, 'Analgésicos', '/img_81.png', 20, TRUE),
('FOTO-082', 'Anaflex Mujer NF 200 mg', 'Caja de 150 cápsulas blandas (5 cajas de 30)', 40.00, 'Analgésicos', '/img_82.png', 20, TRUE),
('FOTO-083', 'Aneurín B12 20 000', 'Solución inyectable, 1 ampolla de 2 mL con jeringa', 59.00, 'Vitaminas', '/img_83.png', 20, TRUE),
('FOTO-084', 'Aneurín Forte NF', 'Caja de 100 tabletas recubiertas', 59.00, 'Vitaminas', '/img_84.png', 20, TRUE),
('FOTO-085', 'Angidex 30 mg', 'Caja de 30 cápsulas de liberación prolongada', 37.00, 'Cardiovasculares', '/img_85.png', 20, TRUE),
('FOTO-086', 'Antigripina Plus', 'Caja de comprimidos recubiertos', 26.00, 'Antigripales', '/img_86.png', 20, TRUE),
('FOTO-087', 'Apiron 1 g/2 mL', 'Solución inyectable, caja de 5 ampollas de 2 mL', 40.00, 'Analgésicos', '/img_87.png', 20, TRUE),
('FOTO-088', 'Apiron 500 mg/mL', 'Gotas orales, frasco de 10 mL', 40.00, 'Analgésicos', '/img_88.png', 20, TRUE),
('FOTO-089', 'Aproforte 550 mg', 'Caja de 100 tabletas recubiertas', 40.00, 'Analgésicos', '/img_89.png', 20, TRUE),
('FOTO-090', 'Apronax 275 mg', 'Caja de 8 tabletas recubiertas', 40.00, 'Analgésicos', '/img_90.png', 20, TRUE),
('FOTO-091', 'Apronax 550 mg', 'Caja de 120 tabletas recubiertas', 40.00, 'Analgésicos', '/img_91.png', 20, TRUE),
('FOTO-092', 'Aquafresh Triple Protection sabor menta', 'Paquete de 3 cremas dentales de 100 mL (126 g) cada una', 12.50, 'Cuidado bucal', '/img_92.png', 20, TRUE),
('FOTO-093', 'Aquanax NF 0,85 %', 'Solución nasal, frasco de 15 mL', 25.00, 'Respiratorio', '/img_93.png', 20, TRUE),
('FOTO-094', 'Aquatabs', 'Tabletas en blíster', 10.00, 'Higiene y desinfección', '/img_94.png', 20, TRUE),
('FOTO-095', 'Arcodex 120 mg', 'Caja de 7 tabletas recubiertas', 40.00, 'Analgésicos', '/img_95.png', 20, TRUE),
('FOTO-096', 'Arcodex 90 mg', 'Caja de 14 tabletas recubiertas', 40.00, 'Analgésicos', '/img_96.png', 20, TRUE),
('FOTO-097', 'Arcodex 60 mg', 'Caja de 14 tabletas recubiertas', 40.00, 'Analgésicos', '/img_97.png', 20, TRUE),
('FOTO-099', 'Arcoxib 90 mg', 'Caja de 10 tabletas recubiertas', 40.00, 'Analgésicos', '/img_99.png', 20, TRUE),
('FOTO-100', 'Asepxia Azufre', 'Jabón en barra de 100 g', 14.25, 'Dermatología', '/img_100.png', 20, TRUE),
('FOTO-101', 'Asepxia Carbón Detox', 'Jabón en barra de 100 g', 14.25, 'Dermatología', '/img_101.png', 20, TRUE),
('FOTO-102', 'Asepxia Exfoliante', 'Jabón en barra de 100 g', 14.25, 'Dermatología', '/img_102.png', 20, TRUE),
('FOTO-103', 'Asepxia Forte', 'Jabón en barra de 100 g', 14.25, 'Dermatología', '/img_103.png', 20, TRUE),
('FOTO-104', 'Asepxia Limpieza Intensiva con bicarbonato de sodio', 'Jabón en barra de 100 g', 14.25, 'Dermatología', '/img_104.png', 20, TRUE),
('FOTO-106', 'Assis 400', 'Suspensión oral, frasco de 220 mL', 67.50, 'Gastroenterología', '/img_106.png', 20, TRUE),
('FOTO-107', 'Atenolol 100 mg IQFarma', 'Caja de 100 tabletas', 37.00, 'Cardiovasculares', '/img_107.png', 20, TRUE),
('FOTO-108', 'Atorslim 40 mg', 'Caja de 30 tabletas recubiertas', 37.00, 'Cardiovasculares', '/img_108.png', 20, TRUE),
('FOTO-109', 'Atorvastatina 10 mg Portugal', 'Caja de 100 tabletas recubiertas', 37.00, 'Cardiovasculares', '/img_109.png', 20, TRUE),
('FOTO-110', 'Atorvastatina 20 mg Portugal', 'Caja de 10 tabletas recubiertas', 37.00, 'Cardiovasculares', '/img_110.png', 20, TRUE),
('FOTO-111', 'Audal NF', 'Gotas óticas, frasco de 10 mL', 16.00, 'Otología', '/img_111.png', 20, TRUE),
('FOTO-112', 'Augmex Duo RX 875 mg + 125 mg', 'Caja de 20 tabletas', 40.00, 'Antibióticos', '/img_112.png', 20, TRUE),
('FOTO-113', 'Augmox 1000', 'Caja de 20 tabletas recubiertas', 40.00, 'Antibióticos', '/img_113.png', 20, TRUE),
('FOTO-114', 'Aurovas 20 mg', 'Caja de 30 tabletas recubiertas', 37.00, 'Cardiovasculares', '/img_114.png', 20, TRUE),
('FOTO-115', 'Azitromac 500 mg', 'Tabletas en blíster', 40.00, 'Antibióticos', '/img_115.png', 20, TRUE),
('FOTO-116', 'Azitromicina 500 mg Farmindustria', 'Caja de cápsulas', 40.00, 'Antibióticos', '/img_116.png', 20, TRUE),
('FOTO-117', 'Azitromicina 500 mg Generion Pharma', 'Caja de 50 tabletas recubiertas', 40.00, 'Antibióticos', '/img_117.png', 20, TRUE),
('FOTO-118', 'Azbact 500 mg', 'Caja de 10 tabletas recubiertas', 40.00, 'Antibióticos', '/img_118.png', 20, TRUE),
('FOTO-120', 'Azitromicina 200 mg/5 mL Portugal', 'Polvo para suspensión oral, frasco de 30 mL', 40.00, 'Antibióticos', '/img_120.png', 20, TRUE);

-- ####################################################################################
-- INSERTAR LOS LOTES PARA LOS 120 productoS
-- ####################################################################################
INSERT IGNORE INTO loteproducto (producto_id, numero_lote, cantidad, fecha_vencimiento) VALUES
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-001' LIMIT 1), 'LOTE-A001', 55, '2025-12-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-002' LIMIT 1), 'LOTE-A002', 42, '2026-01-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-003' LIMIT 1), 'LOTE-A003', 80, '2027-02-28'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-004' LIMIT 1), 'LOTE-A004', 9, '2026-03-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-005' LIMIT 1), 'LOTE-A005', 8, '2027-04-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-006' LIMIT 1), 'LOTE-A006', 20, '2026-05-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-007' LIMIT 1), 'LOTE-A007', 4, '2025-11-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-008' LIMIT 1), 'LOTE-A008', 69, '2026-12-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-009' LIMIT 1), 'LOTE-A009', 19, '2027-01-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-010' LIMIT 1), 'LOTE-A010', 114, '2026-02-28'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-011' LIMIT 1), 'LOTE-A011', 56, '2027-03-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-012' LIMIT 1), 'LOTE-A012', 20, '2026-04-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-013' LIMIT 1), 'LOTE-A013', 29, '2027-05-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-014' LIMIT 1), 'LOTE-A014', 35, '2026-06-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-015' LIMIT 1), 'LOTE-A015', 28, '2027-07-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-016' LIMIT 1), 'LOTE-A016', 48, '2026-08-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-017' LIMIT 1), 'LOTE-A017', 38, '2027-09-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-018' LIMIT 1), 'LOTE-A018', 12, '2025-10-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-019' LIMIT 1), 'LOTE-A019', 20, '2026-11-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-020' LIMIT 1), 'LOTE-A020', 48, '2027-12-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-021' LIMIT 1), 'LOTE-A021', 42, '2026-01-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-022' LIMIT 1), 'LOTE-A022', 45, '2027-02-28'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-023' LIMIT 1), 'LOTE-A023', 70, '2026-03-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-024' LIMIT 1), 'LOTE-A024', 42, '2027-04-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-025' LIMIT 1), 'LOTE-A025', 150, '2026-05-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-026' LIMIT 1), 'LOTE-A026', 112, '2027-06-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-027' LIMIT 1), 'LOTE-A027', 70, '2026-07-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-028' LIMIT 1), 'LOTE-A028', 12, '2027-08-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-029' LIMIT 1), 'LOTE-A029', 42, '2026-09-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-030' LIMIT 1), 'LOTE-A030', 45, '2027-10-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-031' LIMIT 1), 'LOTE-A031', 85, '2026-11-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-032' LIMIT 1), 'LOTE-A032', 13, '2027-12-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-033' LIMIT 1), 'LOTE-A033', 28, '2026-01-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-034' LIMIT 1), 'LOTE-A034', 140, '2027-02-28'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-035' LIMIT 1), 'LOTE-A035', 100, '2026-03-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-036' LIMIT 1), 'LOTE-A036', 37, '2027-04-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-037' LIMIT 1), 'LOTE-A037', 14, '2026-05-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-038' LIMIT 1), 'LOTE-A038', 10, '2027-06-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-039' LIMIT 1), 'LOTE-A039', 20, '2026-07-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-040' LIMIT 1), 'LOTE-A040', 42, '2027-08-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-041' LIMIT 1), 'LOTE-A041', 30, '2026-09-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-042' LIMIT 1), 'LOTE-A042', 4, '2027-10-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-043' LIMIT 1), 'LOTE-A043', 380, '2026-11-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-044' LIMIT 1), 'LOTE-A044', 80, '2027-12-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-045' LIMIT 1), 'LOTE-A045', 35, '2026-01-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-046' LIMIT 1), 'LOTE-A046', 15, '2027-02-28'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-047' LIMIT 1), 'LOTE-A047', 45, '2026-03-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-048' LIMIT 1), 'LOTE-A048', 4, '2027-04-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-049' LIMIT 1), 'LOTE-A049', 5, '2026-05-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-050' LIMIT 1), 'LOTE-A050', 120, '2027-06-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-051' LIMIT 1), 'LOTE-A051', 85, '2026-07-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-052' LIMIT 1), 'LOTE-A052', 350, '2027-08-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-053' LIMIT 1), 'LOTE-A053', 40, '2026-09-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-054' LIMIT 1), 'LOTE-A054', 120, '2027-10-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-055' LIMIT 1), 'LOTE-A055', 45, '2026-11-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-056' LIMIT 1), 'LOTE-A056', 80, '2027-12-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-057' LIMIT 1), 'LOTE-A057', 30, '2026-01-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-058' LIMIT 1), 'LOTE-A058', 60, '2027-02-28'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-059' LIMIT 1), 'LOTE-A059', 90, '2026-03-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-060' LIMIT 1), 'LOTE-A060', 70, '2027-04-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-061' LIMIT 1), 'LOTE-A061', 13, '2026-05-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-062' LIMIT 1), 'LOTE-A062', 140, '2027-06-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-063' LIMIT 1), 'LOTE-A063', 100, '2026-07-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-064' LIMIT 1), 'LOTE-A064', 37, '2027-08-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-065' LIMIT 1), 'LOTE-A065', 14, '2026-09-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-066' LIMIT 1), 'LOTE-A066', 10, '2027-10-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-067' LIMIT 1), 'LOTE-A067', 20, '2026-11-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-068' LIMIT 1), 'LOTE-A068', 42, '2027-12-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-069' LIMIT 1), 'LOTE-A069', 200, '2026-01-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-070' LIMIT 1), 'LOTE-A070', 300, '2027-02-28'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-071' LIMIT 1), 'LOTE-A071', 250, '2026-03-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-072' LIMIT 1), 'LOTE-A072', 150, '2027-04-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-073' LIMIT 1), 'LOTE-A073', 500, '2026-05-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-074' LIMIT 1), 'LOTE-A074', 80, '2027-06-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-075' LIMIT 1), 'LOTE-A075', 100, '2026-07-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-076' LIMIT 1), 'LOTE-A076', 120, '2027-08-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-077' LIMIT 1), 'LOTE-A077', 200, '2026-09-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-078' LIMIT 1), 'LOTE-A078', 180, '2027-10-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-079' LIMIT 1), 'LOTE-A079', 90, '2026-11-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-080' LIMIT 1), 'LOTE-A080', 110, '2027-12-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-081' LIMIT 1), 'LOTE-A081', 300, '2026-01-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-082' LIMIT 1), 'LOTE-A082', 150, '2027-02-28'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-083' LIMIT 1), 'LOTE-A083', 130, '2026-03-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-084' LIMIT 1), 'LOTE-A084', 80, '2027-04-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-085' LIMIT 1), 'LOTE-A085', 100, '2026-05-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-086' LIMIT 1), 'LOTE-A086', 160, '2027-06-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-087' LIMIT 1), 'LOTE-A087', 400, '2026-07-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-088' LIMIT 1), 'LOTE-A088', 250, '2027-08-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-089' LIMIT 1), 'LOTE-A089', 350, '2026-09-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-090' LIMIT 1), 'LOTE-A090', 300, '2027-10-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-091' LIMIT 1), 'LOTE-A091', 280, '2026-11-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-092' LIMIT 1), 'LOTE-A092', 140, '2027-12-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-093' LIMIT 1), 'LOTE-A093', 110, '2026-01-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-094' LIMIT 1), 'LOTE-A094', 200, '2027-02-28'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-095' LIMIT 1), 'LOTE-A095', 130, '2026-03-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-096' LIMIT 1), 'LOTE-A096', 100, '2027-04-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-097' LIMIT 1), 'LOTE-A097', 70, '2026-05-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-098' LIMIT 1), 'LOTE-A098', 30, '2027-06-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-099' LIMIT 1), 'LOTE-A099', 50, '2026-07-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-100' LIMIT 1), 'LOTE-A100', 90, '2027-08-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-101' LIMIT 1), 'LOTE-A101', 180, '2026-09-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-102' LIMIT 1), 'LOTE-A102', 40, '2027-10-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-103' LIMIT 1), 'LOTE-A103', 60, '2026-11-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-104' LIMIT 1), 'LOTE-A104', 20, '2027-12-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-105' LIMIT 1), 'LOTE-A105', 110, '2026-01-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-106' LIMIT 1), 'LOTE-A106', 80, '2027-02-28'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-107' LIMIT 1), 'LOTE-A107', 100, '2026-03-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-108' LIMIT 1), 'LOTE-A108', 90, '2027-04-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-109' LIMIT 1), 'LOTE-A109', 120, '2026-05-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-110' LIMIT 1), 'LOTE-A110', 50, '2027-06-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-111' LIMIT 1), 'LOTE-A111', 100, '2026-07-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-112' LIMIT 1), 'LOTE-A112', 150, '2027-08-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-113' LIMIT 1), 'LOTE-A113', 120, '2026-09-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-114' LIMIT 1), 'LOTE-A114', 180, '2027-10-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-115' LIMIT 1), 'LOTE-A115', 200, '2026-11-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-116' LIMIT 1), 'LOTE-A116', 300, '2027-12-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-117' LIMIT 1), 'LOTE-A117', 120, '2026-01-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-118' LIMIT 1), 'LOTE-A118', 70, '2027-02-28'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-119' LIMIT 1), 'LOTE-A119', 150, '2026-03-30'),
((SELECT producto_id FROM producto WHERE sku = 'PROD-TXT-120' LIMIT 1), 'LOTE-A120', 40, '2027-04-30');
COMMIT;
