-- Ejecutar como EXTREMETECH_PROD después de crear las tablas y secuencias base.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

BEGIN
    IF USER <> 'EXTREMETECH_PROD' THEN
        RAISE_APPLICATION_ERROR(-20991, 'Ejecute este script como EXTREMETECH_PROD.');
    END IF;
END;
/

CREATE OR REPLACE PROCEDURE SP_REGISTRAR_EMPLEADO_COMPLETO (
    p_cedula         IN  EXT_PERSONAS_TB.Cedula%TYPE,
    p_nombre         IN  EXT_PERSONAS_TB.Nombre%TYPE,
    p_apellido1      IN  EXT_PERSONAS_TB.Apellido1%TYPE,
    p_apellido2      IN  EXT_PERSONAS_TB.Apellido2%TYPE,
    p_telefono       IN  EXT_PERSONAS_TB.Telefono%TYPE,
    p_correo         IN  EXT_PERSONAS_TB.Correo%TYPE,
    p_provincia      IN  EXT_DIRECCIONES_TB.NombreProvincia%TYPE,
    p_canton         IN  EXT_DIRECCIONES_TB.NombreCanton%TYPE,
    p_distrito       IN  EXT_DIRECCIONES_TB.NombreDistrito%TYPE,
    p_otrassennas    IN  EXT_DIRECCIONES_TB.OtrasSennas%TYPE,
    p_id_rol         IN  EXT_PERSONAS_TB.Id_Rol%TYPE,
    p_estadoempleado IN  EXT_EMPLEADOS_TB.EstadoEmpleado%TYPE,
    p_id_sucursal    IN  EXT_EMPLEADOS_TB.Id_Sucursal%TYPE,
    p_idempleado     OUT EXT_EMPLEADOS_TB.IdEmpleado%TYPE
) AS
    v_iddireccion EXT_DIRECCIONES_TB.IdDireccion%TYPE;
BEGIN
    SAVEPOINT sv_registrar_empleado;

    IF p_id_rol IS NULL OR p_id_rol NOT IN (1, 2, 4) THEN
        RAISE_APPLICATION_ERROR(-20404, 'Seleccione un rol de empleado válido.');
    END IF;

    IF p_estadoempleado IS NULL OR p_estadoempleado NOT IN ('Activo', 'Inactivo') THEN
        RAISE_APPLICATION_ERROR(-20405, 'Seleccione un estado válido.');
    END IF;

    -- Los procedimientos individuales hacen COMMIT. Este registro confirma las tres filas juntas.
    v_iddireccion := SEQ_DIRECCIONES.NEXTVAL;
    INSERT INTO EXT_DIRECCIONES_TB (IdDireccion, NombreProvincia, NombreCanton, NombreDistrito, OtrasSennas)
    VALUES (v_iddireccion, p_provincia, p_canton, p_distrito, p_otrassennas);

    INSERT INTO EXT_PERSONAS_TB (Cedula, Nombre, Apellido1, Apellido2, Telefono, Correo, Id_Direccion, Id_Rol)
    VALUES (p_cedula, p_nombre, p_apellido1, p_apellido2, p_telefono, p_correo, v_iddireccion, p_id_rol);

    p_idempleado := SEQ_EMPLEADOS.NEXTVAL;
    INSERT INTO EXT_EMPLEADOS_TB (IdEmpleado, Cedula, EstadoEmpleado, Id_Sucursal)
    VALUES (p_idempleado, p_cedula, p_estadoempleado, p_id_sucursal);

    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO sv_registrar_empleado;
        RAISE_APPLICATION_ERROR(-20406, 'La cédula o el correo ya están registrados.');
    WHEN OTHERS THEN
        ROLLBACK TO sv_registrar_empleado;
        RAISE;
END;
/

SHOW ERRORS PROCEDURE SP_REGISTRAR_EMPLEADO_COMPLETO

DECLARE
    v_procedimientos NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_procedimientos
    FROM USER_OBJECTS
    WHERE OBJECT_NAME = 'SP_REGISTRAR_EMPLEADO_COMPLETO'
      AND OBJECT_TYPE = 'PROCEDURE'
      AND STATUS = 'VALID';

    IF v_procedimientos <> 1 THEN
        RAISE_APPLICATION_ERROR(-20992, 'Revise los errores de compilación.');
    END IF;
END;
/

GRANT EXECUTE ON SP_REGISTRAR_EMPLEADO_COMPLETO TO USR_FINAL;
