// ============================================================================
// Proyecto: Aura - TallerKids (1ASI0787 Base de Datos - NRC 7938 - UPC 2026-20)
// Archivo: 06_mongodb_carga_datos.js
// Entorno principal: MongoDB Playground (VS Code) o mongosh.
// Descripción: Carga de 4 talleres (subconjunto de 1 reseña reciente por taller = 4),
//              5 evaluaciones completas en historial y 3 búsquedas.
// ============================================================================

use("tallerkids_nosql");

const idTaller1 = ObjectId("670100000000000000000001");
const idTaller2 = ObjectId("670100000000000000000002");
const idTaller3 = ObjectId("670100000000000000000003");
const idTaller4 = ObjectId("670100000000000000000004");

db.talleres.insertMany([
  {
    _id: idTaller1,
    id_taller_sql: 1,
    nombre: "Taller Creativo Pincelitos",
    descripcion: "Dibujo, pintura y manualidades creativas para niños y adolescentes",
    estado: "Verificado",
    rango_edad: { minima: 6, maxima: 15 },
    categoria: { id_categoria: 2, nombre_categoria: "Artístico" },
    ubicacion: { distrito: "Ate", direccion: "Av. Nicolás Ayllón 3420, Ate", latitud: -12.026410, longitud: -76.918250 },
    propietario: { id_propietario: 1, nombre_completo: "Claudia Vega Morales", telefono: "990200201" },
    tarifa_mensual: 140.0,
    horarios: [
      { dia_semana: "Sábado", hora_inicio: "09:00", hora_fin: "11:00", fecha_inicio: new Date("2026-10-01T00:00:00Z"), fecha_fin: new Date("2027-12-31T23:59:59Z") },
      { dia_semana: "Miércoles", hora_inicio: "16:00", hora_fin: "18:00", fecha_inicio: new Date("2026-10-01T00:00:00Z"), fecha_fin: new Date("2027-12-31T23:59:59Z") }
    ],
    tarifas: [
      { monto: 140.0, modalidad_cobro: "Mensual", fecha_inicio: new Date("2026-10-01T00:00:00Z"), fecha_fin: new Date("2027-12-31T23:59:59Z") }
    ],
    // Patrón de subconjunto: solo la evaluación más reciente (Andrea Fuentes, 19/10/2026)
    evaluaciones_recientes: [
      { padre_nombre: "Andrea Fuentes Rojas", calificacion: 4, comentario: "Buen horario los sábados, recomendable en Ate.", fecha_evaluacion: new Date("2026-10-19T11:15:00Z") }
    ],
    fecha_publicacion: new Date("2026-10-01T10:00:00Z")
  },
  {
    _id: idTaller2,
    id_taller_sql: 2,
    nombre: "Academia Formativa Gol Ate",
    descripcion: "Clases formativas de fútbol enfocadas en técnica y disciplina",
    estado: "Verificado",
    rango_edad: { minima: 6, maxima: 16 },
    categoria: { id_categoria: 1, nombre_categoria: "Deportivo" },
    ubicacion: { distrito: "Ate", direccion: "Jr. Los Laureles 210, Ate", latitud: -12.031820, longitud: -76.924110 },
    propietario: { id_propietario: 2, nombre_completo: "Rodrigo Castro Silva", telefono: "990200202" },
    tarifa_mensual: 120.0,
    horarios: [
      { dia_semana: "Martes", hora_inicio: "16:30", hora_fin: "18:00", fecha_inicio: new Date("2026-10-01T00:00:00Z"), fecha_fin: new Date("2027-12-31T23:59:59Z") },
      { dia_semana: "Jueves", hora_inicio: "16:30", hora_fin: "18:00", fecha_inicio: new Date("2026-10-01T00:00:00Z"), fecha_fin: new Date("2027-12-31T23:59:59Z") }
    ],
    tarifas: [
      { monto: 120.0, modalidad_cobro: "Mensual", fecha_inicio: new Date("2026-10-01T00:00:00Z"), fecha_fin: new Date("2027-12-31T23:59:59Z") }
    ],
    evaluaciones_recientes: [
      { padre_nombre: "Martín Salazar Quispe", calificacion: 5, comentario: "Muy buena disciplina deportiva y seguimiento del profesor.", fecha_evaluacion: new Date("2026-10-20T18:00:00Z") }
    ],
    fecha_publicacion: new Date("2026-10-02T11:30:00Z")
  },
  {
    _id: idTaller3,
    id_taller_sql: 3,
    nombre: "RoboKids Santa Anita",
    descripcion: "Robótica educativa y programación por bloques",
    estado: "Verificado",
    rango_edad: { minima: 8, maxima: 16 },
    categoria: { id_categoria: 3, nombre_categoria: "Tecnológico" },
    ubicacion: { distrito: "Santa Anita", direccion: "Av. Los Ruiseñores 540, Santa Anita", latitud: -12.043950, longitud: -76.971280 },
    propietario: { id_propietario: 3, nombre_completo: "Carlos Mendoza Ríos", telefono: "990200203" },
    tarifa_mensual: 210.0,
    horarios: [
      { dia_semana: "Sábado", hora_inicio: "10:00", hora_fin: "12:00", fecha_inicio: new Date("2026-10-01T00:00:00Z"), fecha_fin: new Date("2027-12-31T23:59:59Z") }
    ],
    tarifas: [
      { monto: 210.0, modalidad_cobro: "Mensual", fecha_inicio: new Date("2026-10-01T00:00:00Z"), fecha_fin: new Date("2027-12-31T23:59:59Z") }
    ],
    evaluaciones_recientes: [
      { padre_nombre: "Lucía Paredes Vargas", calificacion: 5, comentario: "Mi hijo aprendió lógica de programación muy rápido.", fecha_evaluacion: new Date("2026-10-25T12:10:00Z") }
    ],
    fecha_publicacion: new Date("2026-10-05T09:00:00Z")
  },
  {
    _id: idTaller4,
    id_taller_sql: 4,
    nombre: "Club Natación Chaclacayo",
    descripcion: "Natación recreativa y estilos básicos para escolares",
    estado: "No reclamado",
    rango_edad: { minima: 6, maxima: 16 },
    categoria: { id_categoria: 1, nombre_categoria: "Deportivo" },
    ubicacion: { distrito: "Chaclacayo", direccion: "Av. Nicolás Ayllón Km 24, Chaclacayo", latitud: -11.976540, longitud: -76.768920 },
    propietario: null,
    tarifa_mensual: 180.0,
    horarios: [
      { dia_semana: "Sábado", hora_inicio: "08:30", hora_fin: "10:00", fecha_inicio: new Date("2026-10-01T00:00:00Z"), fecha_fin: new Date("2027-12-31T23:59:59Z") }
    ],
    tarifas: [
      { monto: 180.0, modalidad_cobro: "Mensual", fecha_inicio: new Date("2026-10-01T00:00:00Z"), fecha_fin: new Date("2027-12-31T23:59:59Z") }
    ],
    evaluaciones_recientes: [
      { padre_nombre: "Andrea Fuentes Rojas", calificacion: 3, comentario: "Buena piscina, pero falta publicar horarios actualizados.", fecha_evaluacion: new Date("2026-10-27T16:40:00Z") }
    ],
    fecha_publicacion: new Date("2026-10-06T08:00:00Z")
  }
]);

// Historial completo: 5 evaluaciones (Pincelitos conserva ambas reseñas aquí)
db.evaluaciones.insertMany([
  {
    taller_id: idTaller1,
    taller_nombre: "Taller Creativo Pincelitos",
    id_padre_sql: 1,
    padre_nombre: "Martín Salazar Quispe",
    calificacion: 5,
    comentario: "Excelente trato a los niños y materiales bien organizados.",
    etiquetas: ["docentes", "materiales", "puntualidad"],
    fecha_evaluacion: new Date("2026-10-18T15:20:00Z")
  },
  {
    taller_id: idTaller1,
    taller_nombre: "Taller Creativo Pincelitos",
    id_padre_sql: 2,
    padre_nombre: "Andrea Fuentes Rojas",
    calificacion: 4,
    comentario: "Buen horario los sábados, recomendable en Ate.",
    etiquetas: ["horarios", "ubicacion"],
    fecha_evaluacion: new Date("2026-10-19T11:15:00Z")
  },
  {
    taller_id: idTaller2,
    taller_nombre: "Academia Formativa Gol Ate",
    id_padre_sql: 1,
    padre_nombre: "Martín Salazar Quispe",
    calificacion: 5,
    comentario: "Muy buena disciplina deportiva y seguimiento del profesor.",
    etiquetas: ["disciplina", "docentes"],
    fecha_evaluacion: new Date("2026-10-20T18:00:00Z")
  },
  {
    taller_id: idTaller3,
    taller_nombre: "RoboKids Santa Anita",
    id_padre_sql: 3,
    padre_nombre: "Lucía Paredes Vargas",
    calificacion: 5,
    comentario: "Mi hijo aprendió lógica de programación muy rápido.",
    etiquetas: ["tecnologia", "docentes"],
    fecha_evaluacion: new Date("2026-10-25T12:10:00Z")
  },
  {
    taller_id: idTaller4,
    taller_nombre: "Club Natación Chaclacayo",
    id_padre_sql: 2,
    padre_nombre: "Andrea Fuentes Rojas",
    calificacion: 3,
    comentario: "Buena piscina, pero falta publicar horarios actualizados.",
    etiquetas: ["instalaciones", "horarios"],
    fecha_evaluacion: new Date("2026-10-27T16:40:00Z")
  }
]);

db.busquedas.insertMany([
  {
    id_padre_sql: 1,
    texto_busqueda: "fútbol para niño de 9 años en Ate hasta 150 soles",
    criterios_detectados: { categoria: "Deportivo", distrito: "Ate", edad_objetivo: 9, precio_maximo: 150.0 },
    talleres_sugeridos: [idTaller2],
    total_resultados: 1,
    fecha_hora_busqueda: new Date("2026-10-15T14:00:00Z")
  },
  {
    id_padre_sql: 2,
    texto_busqueda: "natación adolescentes Chaclacayo fines de semana",
    criterios_detectados: { categoria: "Deportivo", distrito: "Chaclacayo", edad_objetivo: 15, precio_maximo: 200.0 },
    talleres_sugeridos: [idTaller4],
    total_resultados: 1,
    fecha_hora_busqueda: new Date("2026-10-17T10:20:00Z")
  },
  {
    id_padre_sql: 3,
    texto_busqueda: "taller de robótica Santa Anita niños 10 años",
    criterios_detectados: { categoria: "Tecnológico", distrito: "Santa Anita", edad_objetivo: 10, precio_maximo: 220.0 },
    talleres_sugeridos: [idTaller3],
    total_resultados: 1,
    fecha_hora_busqueda: new Date("2026-10-21T19:30:00Z")
  }
]);