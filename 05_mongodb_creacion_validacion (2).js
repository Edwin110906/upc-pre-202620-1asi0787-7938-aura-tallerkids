// ============================================================================
// Proyecto: Aura - TallerKids (1ASI0787 Base de Datos - NRC 7938 - UPC 2026-20)
// Archivo: 05_mongodb_creacion_validacion.js
// Entorno principal: MongoDB Playground (VS Code) o mongosh.
// Descripción: Creación de 3 colecciones con $jsonSchema (importable en Hackolade).
// Nota: $jsonSchema valida tipos y rangos; no valida referencias entre colecciones.
// ============================================================================

use("tallerkids_nosql");

db.createCollection("talleres", {
  capped: false,
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "talleres",
      required: ["id_taller_sql", "nombre", "estado", "rango_edad", "categoria", "ubicacion", "tarifa_mensual", "horarios", "tarifas"],
      properties: {
        _id: { bsonType: "objectId" },
        id_taller_sql: { bsonType: "int", minimum: 1 },
        nombre: { bsonType: "string", minLength: 3, maxLength: 150 },
        descripcion: { bsonType: "string" },
        estado: { enum: ["No reclamado", "Reclamado", "Verificado", "Inactivo"] },
        rango_edad: {
          bsonType: "object",
          required: ["minima", "maxima"],
          properties: {
            minima: { bsonType: "int", minimum: 4, maximum: 17 },
            maxima: { bsonType: "int", minimum: 5, maximum: 18 }
          }
        },
        categoria: {
          bsonType: "object",
          required: ["id_categoria", "nombre_categoria"],
          properties: {
            id_categoria: { bsonType: "int" },
            nombre_categoria: { bsonType: "string" }
          }
        },
        ubicacion: {
          bsonType: "object",
          required: ["distrito", "direccion", "latitud", "longitud"],
          properties: {
            distrito: { bsonType: "string" },
            direccion: { bsonType: "string" },
            latitud: { bsonType: "double" },
            longitud: { bsonType: "double" }
          }
        },
        propietario: {
          bsonType: ["object", "null"],
          properties: {
            id_propietario: { bsonType: "int" },
            nombre_completo: { bsonType: "string" },
            telefono: { bsonType: "string" }
          }
        },
        tarifa_mensual: { bsonType: ["double", "int"], minimum: 0 },
        horarios: {
          bsonType: "array",
          minItems: 1,
          items: {
            bsonType: "object",
            required: ["dia_semana", "hora_inicio", "hora_fin", "fecha_inicio", "fecha_fin"],
            properties: {
              dia_semana: { enum: ["Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo"] },
              hora_inicio: { bsonType: "string" },
              hora_fin: { bsonType: "string" },
              fecha_inicio: { bsonType: "date" },
              fecha_fin: { bsonType: "date" }
            }
          }
        },
        tarifas: {
          bsonType: "array",
          minItems: 1,
          items: {
            bsonType: "object",
            required: ["monto", "modalidad_cobro", "fecha_inicio"],
            properties: {
              monto: { bsonType: ["double", "int"], minimum: 0 },
              modalidad_cobro: { enum: ["Mensual", "Por clase", "Trimestral", "Gratuito"] },
              fecha_inicio: { bsonType: "date" },
              fecha_fin: { bsonType: ["date", "null"] }
            }
          }
        },
        // Patrón de subconjunto: almacena como máximo 1 evaluación reciente por taller
        evaluaciones_recientes: {
          bsonType: "array",
          maxItems: 1,
          items: {
            bsonType: "object",
            required: ["padre_nombre", "calificacion", "comentario", "fecha_evaluacion"],
            properties: {
              padre_nombre: { bsonType: "string" },
              calificacion: { bsonType: "int", minimum: 1, maximum: 5 },
              comentario: { bsonType: "string" },
              fecha_evaluacion: { bsonType: "date" }
            }
          }
        },
        fecha_publicacion: { bsonType: "date" }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.createCollection("evaluaciones", {
  capped: false,
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "evaluaciones",
      required: ["taller_id", "taller_nombre", "id_padre_sql", "padre_nombre", "calificacion", "comentario", "fecha_evaluacion"],
      properties: {
        _id: { bsonType: "objectId" },
        taller_id: { bsonType: "objectId" },
        taller_nombre: { bsonType: "string" },
        id_padre_sql: { bsonType: "int", minimum: 1 },
        padre_nombre: { bsonType: "string" },
        calificacion: { bsonType: "int", minimum: 1, maximum: 5 },
        comentario: { bsonType: "string", minLength: 5, maxLength: 500 },
        etiquetas: { bsonType: "array", items: { bsonType: "string" } },
        fecha_evaluacion: { bsonType: "date" }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.createCollection("busquedas", {
  capped: false,
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "busquedas",
      required: ["id_padre_sql", "texto_busqueda", "criterios_detectados", "total_resultados", "fecha_hora_busqueda"],
      properties: {
        _id: { bsonType: "objectId" },
        id_padre_sql: { bsonType: "int", minimum: 1 },
        texto_busqueda: { bsonType: "string", minLength: 2 },
        criterios_detectados: {
          bsonType: "object",
          properties: {
            categoria: { bsonType: "string" },
            distrito: { bsonType: "string" },
            edad_objetivo: { bsonType: "int", minimum: 4, maximum: 18 },
            precio_maximo: { bsonType: ["double", "int"], minimum: 0 }
          }
        },
        talleres_sugeridos: { bsonType: "array", items: { bsonType: "objectId" } },
        total_resultados: { bsonType: "int", minimum: 0 },
        fecha_hora_busqueda: { bsonType: "date" }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});