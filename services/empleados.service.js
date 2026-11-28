const { vista, llamarSP, cursor, OUT } = require('../config/db');
const { personal } = require('../config/roles');
async function listar() { return vista('VW_EMPLEADOS', 'ORDER BY IDEMPLEADO'); }
async function sucursales() { return cursor('SP_CONSULTAR_SUCURSAL'); }
async function buscar(id) { return (await cursor('SP_BUSCAR_EMPLEADO', [Number(id)]))[0] || null; }
async function insertar(d) { const [id] = await llamarSP('SP_INSERTAR_EMPLEADO', [d.cedula, d.estado, Number(d.sucursal), OUT.NUM]); return id; }
async function registrar(d) {
  const texto = campo => typeof d[campo] === 'string' ? d[campo].trim() : '';
  const cedulaTexto = texto('cedula');
  const cedula = Number(cedulaTexto.replace(/-/g, ''));
  const nombre = texto('nombre');
  const apellido1 = texto('apellido1');
  const telefono = texto('telefono');
  const correo = texto('correo');
  const provincia = texto('provincia');
  const canton = texto('canton');
  const distrito = texto('distrito');
  const rol = Number(texto('rol'));
  const sucursal = Number(texto('sucursal'));
  const estado = texto('estado');

  if (!/^\d+(?:-\d+)*$/.test(cedulaTexto) || !Number.isSafeInteger(cedula) || cedula < 1) {
    throw new Error('Ingrese una cédula válida.');
  }
  if (!nombre || !apellido1 || !telefono || !correo || !provincia || !canton || !distrito) {
    throw new Error('Complete los datos obligatorios de la persona.');
  }
  if (!personal.includes(rol)) throw new Error('Seleccione un rol de empleado válido.');
  if (!Number.isSafeInteger(sucursal) || sucursal < 1) throw new Error('Seleccione una sucursal válida.');
  if (!['Activo', 'Inactivo'].includes(estado)) throw new Error('Seleccione un estado válido.');

  const [id] = await llamarSP('SP_REGISTRAR_EMPLEADO_COMPLETO', [cedula, nombre, apellido1,
    texto('apellido2') || null, telefono, correo, provincia, canton, distrito, texto('otrassenas') || null,
    rol, estado, sucursal, OUT.NUM]);
  return id;
}
async function actualizar(id, d) { await llamarSP('SP_ACTUALIZAR_EMPLEADO', [Number(id), d.cedula, d.estado, Number(d.sucursal)]); }
async function eliminar(id) { await llamarSP('SP_ELIMINAR_EMPLEADO', [Number(id)]); }
module.exports = { listar, sucursales, buscar, insertar, registrar, actualizar, eliminar };
