CREATE TABLE IF NOT EXISTS clientes (
  id             NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nombre         VARCHAR2(100 CHAR) NOT NULL,
  apellidos      VARCHAR2(150 CHAR) NOT NULL,
  email          VARCHAR2(200 CHAR) NOT NULL CONSTRAINT clientes_email_uk UNIQUE,
  telefono       VARCHAR2(20 CHAR),
  ciudad         VARCHAR2(100 CHAR),
  creado_en      TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  actualizado_en TIMESTAMP
);

-- Marca de la carga inicial: evita recargar aunque se borren todos los clientes.
CREATE TABLE IF NOT EXISTS carga_inicial (
  hecha_en TIMESTAMP NOT NULL
);
