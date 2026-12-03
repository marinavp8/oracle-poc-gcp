DECLARE
  TYPE t_lista IS TABLE OF VARCHAR2(50 CHAR);
  v_nombres   t_lista := t_lista('Ana', 'Luis', 'Marta', 'Carlos', 'Lucía', 'Javier', 'Elena', 'Pablo', 'Sara', 'Diego');
  v_apellidos t_lista := t_lista('García', 'López', 'Martínez', 'Sánchez', 'Pérez', 'Gómez', 'Ruiz', 'Díaz', 'Moreno', 'Álvarez');
  v_ciudades  t_lista := t_lista('Madrid', 'Barcelona', 'Valencia', 'Sevilla', 'Bilbao', 'Málaga', 'Zaragoza');
  v_hecha     NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_hecha FROM carga_inicial;
  IF v_hecha > 0 THEN
    RETURN;
  END IF;

  FOR i IN 0 .. 99 LOOP
    INSERT INTO clientes (nombre, apellidos, email, telefono, ciudad)
    VALUES (
      v_nombres(MOD(i, 10) + 1),
      v_apellidos(TRUNC(i / 10) + 1) || ' ' || v_apellidos(MOD(i + 3, 10) + 1),
      'cliente' || TO_CHAR(i + 1, 'FM000') || '@example.com',
      '600000' || TO_CHAR(i + 1, 'FM000'),
      v_ciudades(MOD(i, 7) + 1)
    );
  END LOOP;

  INSERT INTO carga_inicial VALUES (SYSTIMESTAMP);
  COMMIT;
END;
/
