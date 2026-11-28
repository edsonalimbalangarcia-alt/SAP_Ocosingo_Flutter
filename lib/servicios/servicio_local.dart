import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../modelos/cliente.dart';

/// Datos mínimos conservados en el dispositivo para uso sin conexión.
/// No contiene contraseñas ni tokens; estos se guardan con FlutterSecureStorage.
class ReporteEnCola {
  const ReporteEnCola({
    required this.id,
    required this.idUsuario,
    required this.creado,
    required this.datos,
    required this.estado,
    this.error,
  });
  final String id;
  final int idUsuario;
  final DateTime creado;
  final Map<String, dynamic> datos;
  final String estado; // pendiente, requiere_revision
  final String? error;

  factory ReporteEnCola.desdeFila(Map<String, Object?> fila) => ReporteEnCola(
    id: fila['id'] as String,
    idUsuario: fila['id_usuario'] as int,
    creado: DateTime.parse(fila['creado'] as String),
    datos: Map<String, dynamic>.from(
      jsonDecode(fila['datos'] as String) as Map,
    ),
    estado: fila['estado'] as String,
    error: fila['error'] as String?,
  );
}

class AvisoLocal {
  const AvisoLocal({
    required this.id,
    required this.titulo,
    required this.mensaje,
    required this.tipo,
    required this.fechaInicio,
    this.fechaFin,
  });
  final int id;
  final String titulo;
  final String mensaje;
  final String tipo;
  final DateTime fechaInicio;
  final DateTime? fechaFin;

  factory AvisoLocal.desdeJson(Map<String, dynamic> j) => AvisoLocal(
    id: int.parse(j['id_aviso'].toString()),
    titulo: j['titulo']?.toString() ?? '',
    mensaje: j['mensaje']?.toString() ?? '',
    tipo: j['tipo']?.toString() ?? 'Informativo',
    fechaInicio: DateTime.parse(j['fecha_inicio'].toString()),
    fechaFin: j['fecha_fin'] == null
        ? null
        : DateTime.tryParse(j['fecha_fin'].toString()),
  );

  Map<String, dynamic> toJson() => {
    'id_aviso': id,
    'titulo': titulo,
    'mensaje': mensaje,
    'tipo': tipo,
    'fecha_inicio': fechaInicio.toIso8601String(),
    'fecha_fin': fechaFin?.toIso8601String(),
  };
}

// ===== EVIDENCIAS DE UN REPORTE RECIBIDO POR MYSQL =====
class EvidenciaEnCola {
  const EvidenciaEnCola({
    required this.idUsuario,
    required this.idReporte,
    required this.rutas,
  });

  final int idUsuario;
  final int idReporte;
  final List<String> rutas;
}

class ServicioLocal {
  ServicioLocal._();
  static final instancia = ServicioLocal._();
  Database? _bd;

  Future<Database> get bd async {
    if (_bd != null) return _bd!;
    final ruta = p.join(await getDatabasesPath(), 'sap_ocosingo_local_v1.db');
    _bd = await openDatabase(
      ruta,
      version: 3,
      // ===== TABLAS LOCALES DE LA APP =====
      onCreate: (db, _) async {
        await db.execute('''CREATE TABLE cola_reportes (
          id TEXT PRIMARY KEY,
          id_usuario INTEGER NOT NULL,
          creado TEXT NOT NULL,
          datos TEXT NOT NULL,
          estado TEXT NOT NULL DEFAULT 'pendiente',
          error TEXT
        )''');
        await db.execute(
          'CREATE INDEX idx_cola_usuario ON cola_reportes(id_usuario,estado,creado)',
        );
        await db.execute('''CREATE TABLE avisos_cache (
          id_usuario INTEGER NOT NULL,
          id_aviso INTEGER NOT NULL,
          datos TEXT NOT NULL,
          PRIMARY KEY (id_usuario,id_aviso)
        )''');
        await db.execute('''CREATE TABLE reportes_cache (
          id_usuario INTEGER NOT NULL,
          id_rep INTEGER NOT NULL,
          datos TEXT NOT NULL,
          PRIMARY KEY (id_usuario,id_rep)
        )''');
        await db.execute('''CREATE TABLE perfil_cache (
          id_usuario INTEGER PRIMARY KEY,
          datos TEXT NOT NULL
        )''');
        await db.execute('''CREATE TABLE cola_evidencias (
          id_usuario INTEGER NOT NULL,
          id_rep INTEGER NOT NULL,
          rutas TEXT NOT NULL,
          PRIMARY KEY (id_usuario, id_rep)
        )''');
      },
      // ===== MIGRACIONES SIN BORRAR INFORMACIÓN =====
      onUpgrade: (db, anterior, actual) async {
        if (anterior < 2) {
          await db.execute('''CREATE TABLE IF NOT EXISTS perfil_cache (
            id_usuario INTEGER PRIMARY KEY,
            datos TEXT NOT NULL
          )''');
        }
        if (anterior < 3) {
          await db.execute('''CREATE TABLE IF NOT EXISTS cola_evidencias (
            id_usuario INTEGER NOT NULL,
            id_rep INTEGER NOT NULL,
            rutas TEXT NOT NULL,
            PRIMARY KEY (id_usuario, id_rep)
          )''');
        }
      },
    );
    return _bd!;
  }

  // ===== PERFIL DISPONIBLE SIN RED =====
  Future<void> guardarPerfil(int idUsuario, Cliente cliente) async {
    await (await bd).insert('perfil_cache', {
      'id_usuario': idUsuario,
      'datos': jsonEncode(cliente.toJson()),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Cliente?> leerPerfil(int idUsuario) async {
    final filas = await (await bd).query(
      'perfil_cache',
      where: 'id_usuario = ?',
      whereArgs: [idUsuario],
      limit: 1,
    );
    if (filas.isEmpty) return null;
    try {
      final datos = jsonDecode(filas.first['datos'] as String);
      return Cliente.fromJson(Map<String, dynamic>.from(datos as Map));
    } catch (_) {
      return null;
    }
  }

  // ===== COLA PERSISTENTE DE EVIDENCIAS =====
  Future<void> confirmarReporteConFotos({
    required int idUsuario,
    required String idLocal,
    required int idReporte,
    required List<String> fotos,
  }) async {
    final db = await bd;
    await db.transaction((tx) async {
      if (fotos.isNotEmpty) {
        await tx.insert('cola_evidencias', {
          'id_usuario': idUsuario,
          'id_rep': idReporte,
          'rutas': jsonEncode(fotos),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await tx.delete(
        'cola_reportes',
        where: 'id = ? AND id_usuario = ?',
        whereArgs: [idLocal, idUsuario],
      );
    });
  }

  Future<List<EvidenciaEnCola>> evidencias(int idUsuario) async {
    final filas = await (await bd).query(
      'cola_evidencias',
      where: 'id_usuario = ?',
      whereArgs: [idUsuario],
    );
    return filas
        .map(
          (fila) => EvidenciaEnCola(
            idUsuario: idUsuario,
            idReporte: fila['id_rep'] as int,
            rutas: (jsonDecode(fila['rutas'] as String) as List)
                .map((r) => r.toString())
                .toList(),
          ),
        )
        .toList();
  }

  Future<void> quitarEvidencias(int idUsuario, int idReporte) async {
    await (await bd).delete(
      'cola_evidencias',
      where: 'id_usuario = ? AND id_rep = ?',
      whereArgs: [idUsuario, idReporte],
    );
  }

  // ===== COLA LOCAL DE REPORTES =====
  Future<List<ReporteEnCola>> cola(int idUsuario) async {
    final filas = await (await bd).query(
      'cola_reportes',
      where: 'id_usuario = ?',
      whereArgs: [idUsuario],
      orderBy: 'creado ASC',
    );
    return filas.map(ReporteEnCola.desdeFila).toList();
  }

  Future<bool> guardarPendiente(ReporteEnCola reporte) async {
    final db = await bd;
    return db.transaction((tx) async {
      final registros = await tx.rawQuery(
        "SELECT COUNT(*) AS cantidad FROM cola_reportes WHERE id_usuario = ? AND estado = 'pendiente'",
        [reporte.idUsuario],
      );
      if ((registros.first['cantidad'] as int) >= 3) return false;
      await tx.insert('cola_reportes', {
        'id': reporte.id,
        'id_usuario': reporte.idUsuario,
        'creado': reporte.creado.toIso8601String(),
        'datos': jsonEncode(reporte.datos),
        'estado': 'pendiente',
      }, conflictAlgorithm: ConflictAlgorithm.abort);
      return true;
    });
  }

  Future<void> quitarPendiente(String id, int idUsuario) async =>
      (await bd).delete(
        'cola_reportes',
        where: 'id = ? AND id_usuario = ?',
        whereArgs: [id, idUsuario],
      );

  Future<void> marcarParaRevision(
    String id,
    int idUsuario,
    String motivo,
  ) async => (await bd).update(
    'cola_reportes',
    {'estado': 'requiere_revision', 'error': motivo},
    where: 'id = ? AND id_usuario = ?',
    whereArgs: [id, idUsuario],
  );

  Future<void> guardarAvisos(int idUsuario, List<AvisoLocal> avisos) async {
    final db = await bd;
    await db.transaction((tx) async {
      await tx.delete(
        'avisos_cache',
        where: 'id_usuario = ?',
        whereArgs: [idUsuario],
      );
      for (final a in avisos) {
        await tx.insert('avisos_cache', {
          'id_usuario': idUsuario,
          'id_aviso': a.id,
          'datos': jsonEncode(a.toJson()),
        });
      }
    });
  }

  Future<List<AvisoLocal>> leerAvisos(int idUsuario) async {
    final filas = await (await bd).query(
      'avisos_cache',
      where: 'id_usuario = ?',
      whereArgs: [idUsuario],
    );
    // Avisos descargados: no caducan por fecha.
    // El servidor retira de la caché los avisos que el administrador oculte
    // en la próxima sincronización; sin internet se muestra el último estado.
    return filas
        .map(
          (f) => AvisoLocal.desdeJson(
            Map<String, dynamic>.from(jsonDecode(f['datos'] as String) as Map),
          ),
        )
        .toList();
  }

  Future<void> guardarReportes(
    int idUsuario,
    List<Map<String, dynamic>> reportes,
  ) async {
    final db = await bd;
    await db.transaction((tx) async {
      await tx.delete(
        'reportes_cache',
        where: 'id_usuario = ?',
        whereArgs: [idUsuario],
      );
      for (final r in reportes) {
        await tx.insert('reportes_cache', {
          'id_usuario': idUsuario,
          'id_rep': int.parse(r['id_rep'].toString()),
          'datos': jsonEncode(r),
        });
      }
    });
  }

  Future<List<Map<String, dynamic>>> leerReportes(int idUsuario) async {
    final filas = await (await bd).query(
      'reportes_cache',
      where: 'id_usuario = ?',
      whereArgs: [idUsuario],
    );
    return filas
        .map(
          (f) => Map<String, dynamic>.from(
            jsonDecode(f['datos'] as String) as Map,
          ),
        )
        .toList();
  }
}
