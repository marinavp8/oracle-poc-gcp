CREATE OR REPLACE PACKAGE pkg_clientes AS
  -- -20001 no existe, -20002 email duplicado, -20003 datos inválidos.
  -- Ningún subprograma hace COMMIT.
  PROCEDURE crear(
    p_nombre IN VARCHAR2, p_apellidos IN VARCHAR2, p_email IN VARCHAR2,
    p_telefono IN VARCHAR2, p_ciudad IN VARCHAR2, p_id OUT NUMBER);

  PROCEDURE obtener(p_id IN NUMBER, p_cursor OUT SYS_REFCURSOR);

  PROCEDURE listar(
    p_busqueda IN VARCHAR2, p_pagina IN NUMBER, p_tamano IN NUMBER,
    p_cursor OUT SYS_REFCURSOR, p_total OUT NUMBER);

  PROCEDURE actualizar(
    p_id IN NUMBER, p_nombre IN VARCHAR2, p_apellidos IN VARCHAR2,
    p_email IN VARCHAR2, p_telefono IN VARCHAR2, p_ciudad IN VARCHAR2);

  PROCEDURE borrar(p_id IN NUMBER);
END pkg_clientes;
/

CREATE OR REPLACE PACKAGE BODY pkg_clientes AS
  e_demasiado_largo EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_demasiado_largo, -12899);

  PROCEDURE validar(p_nombre IN VARCHAR2, p_apellidos IN VARCHAR2, p_email IN VARCHAR2) IS
  BEGIN
    IF TRIM(p_nombre) IS NULL OR TRIM(p_apellidos) IS NULL OR TRIM(p_email) IS NULL THEN
      RAISE_APPLICATION_ERROR(-20003, 'Nombre, apellidos y email son obligatorios');
    END IF;
    IF NOT REGEXP_LIKE(TRIM(p_email), '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$') THEN
      RAISE_APPLICATION_ERROR(-20003, 'El email no es válido');
    END IF;
  END validar;

  PROCEDURE comprobar_afectadas IS
  BEGIN
    IF SQL%ROWCOUNT = 0 THEN
      RAISE_APPLICATION_ERROR(-20001, 'El cliente no existe');
    END IF;
  END comprobar_afectadas;

  PROCEDURE crear(
    p_nombre IN VARCHAR2, p_apellidos IN VARCHAR2, p_email IN VARCHAR2,
    p_telefono IN VARCHAR2, p_ciudad IN VARCHAR2, p_id OUT NUMBER) IS
  BEGIN
    validar(p_nombre, p_apellidos, p_email);
    INSERT INTO clientes (nombre, apellidos, email, telefono, ciudad)
    VALUES (TRIM(p_nombre), TRIM(p_apellidos), LOWER(TRIM(p_email)),
            TRIM(p_telefono), TRIM(p_ciudad))
    RETURNING id INTO p_id;
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      RAISE_APPLICATION_ERROR(-20002, 'Ya existe un cliente con ese email');
    WHEN e_demasiado_largo THEN
      RAISE_APPLICATION_ERROR(-20003, 'Algún campo es demasiado largo');
  END crear;

  PROCEDURE obtener(p_id IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    v_existe NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_existe FROM clientes WHERE id = p_id;
    IF v_existe = 0 THEN
      RAISE_APPLICATION_ERROR(-20001, 'El cliente no existe');
    END IF;
    OPEN p_cursor FOR
      SELECT id, nombre, apellidos, email, telefono, ciudad
        FROM clientes
       WHERE id = p_id;
  END obtener;

  PROCEDURE listar(
    p_busqueda IN VARCHAR2, p_pagina IN NUMBER, p_tamano IN NUMBER,
    p_cursor OUT SYS_REFCURSOR, p_total OUT NUMBER) IS
    v_patron VARCHAR2(1000 CHAR);
    v_tamano PLS_INTEGER := LEAST(GREATEST(NVL(p_tamano, 10), 1), 100);
    v_salto  NUMBER := (GREATEST(NVL(p_pagina, 1), 1) - 1) * v_tamano;
  BEGIN
    -- % y _ escritos por el usuario se buscan literalmente.
    v_patron := '%' || REPLACE(REPLACE(REPLACE(
                  LOWER(TRIM(SUBSTR(p_busqueda, 1, 200))),
                  '\', '\\'), '%', '\%'), '_', '\_') || '%';

    SELECT COUNT(*) INTO p_total
      FROM clientes
     WHERE LOWER(nombre || ' ' || apellidos || ' ' || email || ' ' || ciudad)
           LIKE v_patron ESCAPE '\';

    OPEN p_cursor FOR
      SELECT id, nombre, apellidos, email, telefono, ciudad
        FROM clientes
       WHERE LOWER(nombre || ' ' || apellidos || ' ' || email || ' ' || ciudad)
             LIKE v_patron ESCAPE '\'
       ORDER BY id DESC
      OFFSET v_salto ROWS FETCH NEXT v_tamano ROWS ONLY;
  END listar;

  PROCEDURE actualizar(
    p_id IN NUMBER, p_nombre IN VARCHAR2, p_apellidos IN VARCHAR2,
    p_email IN VARCHAR2, p_telefono IN VARCHAR2, p_ciudad IN VARCHAR2) IS
  BEGIN
    validar(p_nombre, p_apellidos, p_email);
    UPDATE clientes
       SET nombre = TRIM(p_nombre),
           apellidos = TRIM(p_apellidos),
           email = LOWER(TRIM(p_email)),
           telefono = TRIM(p_telefono),
           ciudad = TRIM(p_ciudad),
           actualizado_en = SYSTIMESTAMP
     WHERE id = p_id;
    comprobar_afectadas;
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      RAISE_APPLICATION_ERROR(-20002, 'Ya existe un cliente con ese email');
    WHEN e_demasiado_largo THEN
      RAISE_APPLICATION_ERROR(-20003, 'Algún campo es demasiado largo');
  END actualizar;

  PROCEDURE borrar(p_id IN NUMBER) IS
  BEGIN
    DELETE FROM clientes WHERE id = p_id;
    comprobar_afectadas;
  END borrar;
END pkg_clientes;
/

-- sqlplus no falla ante errores de compilación; se comprueban aquí.
DECLARE
  v_errores NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_errores FROM user_errors WHERE name = 'PKG_CLIENTES';
  IF v_errores > 0 THEN
    RAISE_APPLICATION_ERROR(-20999, 'PKG_CLIENTES tiene errores de compilación');
  END IF;
END;
/
