// ============================================================================
// Proyecto: Aura - TallerKids (1ASI0787 Base de Datos - NRC 7938 - UPC 2026-20)
// Archivo: 07_mongodb_consultas_simples.js
// Entorno: MongoDB Playground (VS Code) o mongosh
// Base de datos: tallerkids_nosql (cargada con 05 y 06)
// Descripción: 10 consultas simplificadas (2 por integrante) basadas en el
//              material "Consultas y procesamiento de datos en MongoDB"
//              (Mayta Guillermo, 2026).
// ============================================================================

use("tallerkids_nosql");

// ============================================================================
// INTEGRANTE 1: Alfaro Reyes, Edwin Yogui (Consultas NoSQL 1 y 2)
// ============================================================================

// Consulta NoSQL 1: Talleres verificados mostrando nombre y tarifa mensual
// Temas del material: Consulta con filtros (3.2) y Proyección de campos (3.5)
db.talleres.find(
  { estado: "Verificado" },
  { _id: 0, nombre: 1, tarifa_mensual: 1 }
);

// Consulta NoSQL 2: Talleres con tarifa <= S/ 180 ordenados de menor a mayor
// Temas del material: Comparación $lte (3.3) y Ordenamiento sort() (3.6)
db.talleres.find(
  { tarifa_mensual: { $lte: 180 } },
  { _id: 0, nombre: 1, tarifa_mensual: 1 }
).sort({ tarifa_mensual: 1 });

// ============================================================================
// INTEGRANTE 2: Arauco Gutarra, Royer Valentin (Consultas NoSQL 3 y 4)
// ============================================================================

// Consulta NoSQL 3: Talleres en Ate con tarifa mensual <= S/ 150
// Tema del material: Operador lógico $and (3.4)
db.talleres.find(
  {
    $and: [
      { "ubicacion.distrito": "Ate" },
      { tarifa_mensual: { $lte: 150 } }
    ]
  },
  { _id: 0, nombre: 1, "ubicacion.distrito": 1, tarifa_mensual: 1 }
);

// Consulta NoSQL 4: Evaluaciones que incluyen la etiqueta "docentes"
// Tema del material: Operadores sobre arrays (3.11)
db.evaluaciones.find(
  { etiquetas: "docentes" },
  { _id: 0, taller_nombre: 1, padre_nombre: 1, calificacion: 1, etiquetas: 1 }
);

// ============================================================================
// INTEGRANTE 3: Jacay Valladolid, Brady Hansel (Consultas NoSQL 5 y 6)
// ============================================================================

// Consulta NoSQL 5: Conteo de talleres en categoría Artístico o Tecnológico
// Temas del material: Operador $in (3.3) y Conteo countDocuments() (3.9)
db.talleres.countDocuments({
  "categoria.nombre_categoria": { $in: ["Artístico", "Tecnológico"] }
});

// Consulta NoSQL 6: Consultar un taller en estado "No reclamado"
// Tema del material: Consulta de un solo documento findOne() (3.10)
db.talleres.findOne(
  { estado: "No reclamado" },
  { _id: 0, nombre: 1, estado: 1, propietario: 1, tarifa_mensual: 1 }
);

// ============================================================================
// INTEGRANTE 4: Mercado Torres, Jayron Fabricio (Consultas NoSQL 7 y 8)
// ============================================================================

// Consulta NoSQL 7: Los 2 talleres más económicos (con sort y limit)
// Temas del material: Ordenamiento (3.6) y Limitación limit() (3.7)
db.talleres.find(
  {},
  { _id: 0, nombre: 1, tarifa_mensual: 1 }
).sort({ tarifa_mensual: 1 }).limit(2);

// Consulta NoSQL 8: Tarifa mensual promedio por categoría en talleres verificados
// Tema del material: Aggregation Framework — $match, $group y $sort (4.3)
db.talleres.aggregate([
  { $match: { estado: "Verificado" } },
  {
    $group: {
      _id: "$categoria.nombre_categoria",
      tarifa_promedio: { $avg: "$tarifa_mensual" }
    }
  },
  { $sort: { tarifa_promedio: -1 } }
]);

// ============================================================================
// INTEGRANTE 5: Salcedo Ramirez, Yasuri Yamile (Consultas NoSQL 9 y 10)
// ============================================================================

// Consulta NoSQL 9: Top 3 talleres por calificación promedio
// Tema del material: Aggregation Pipeline — $group ($sum, $avg), $sort y $limit (4.2)
db.evaluaciones.aggregate([
  {
    $group: {
      _id: "$taller_nombre",
      total_resenas: { $sum: 1 },
      promedio: { $avg: "$calificacion" }
    }
  },
  { $sort: { promedio: -1 } },
  { $limit: 3 }
]);

// Consulta NoSQL 10: Búsquedas con presupuesto >= S/ 150 ordenadas de mayor a menor
// Tema del material: Aggregation Pipeline — $match, $project y $sort (4.2)
db.busquedas.aggregate([
  { $match: { "criterios_detectados.precio_maximo": { $gte: 150 } } },
  {
    $project: {
      _id: 0,
      texto_busqueda: 1,
      distrito: "$criterios_detectados.distrito",
      precio_maximo: "$criterios_detectados.precio_maximo"
    }
  },
  { $sort: { precio_maximo: -1 } }
]);

// ============================================================================
// PRUEBA NEGATIVA DE VALIDACIÓN $jsonSchema (ejecutar por separado para captura)
// Debe fallar porque calificacion: 8 excede el rango permitido (1 a 5).
// ============================================================================
/*
db.evaluaciones.insertOne({
  taller_id: ObjectId("670100000000000000000001"),
  taller_nombre: "Taller Creativo Pincelitos",
  id_padre_sql: 1,
  padre_nombre: "Martín Salazar Quispe",
  calificacion: 8,
  comentario: "Prueba de rechazo de validación $jsonSchema",
  fecha_evaluacion: new Date("2026-11-01T10:00:00Z")
});
*/