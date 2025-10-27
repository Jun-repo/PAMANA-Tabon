import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pamana.db');

    return await openDatabase(
      path,
      version: 3, // 👈 bump version for new gallery tables
      onCreate: (db, version) async {
        // User table
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE,
            password TEXT,
            q1 TEXT,
            q2 TEXT,
            q3 TEXT
          )
        ''');

        // Monitoring records table
        await db.execute('''
          CREATE TABLE monitoring_records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            section TEXT,
            data TEXT,
            date TEXT
          )
        ''');

        // Gallery Categories table
        await db.execute('''
          CREATE TABLE gallery_categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT UNIQUE,
            type TEXT, -- 'gallery' or 'repository'
            icon_path TEXT,
            description TEXT
          )
        ''');

        // Gallery Sections table
        await db.execute('''
          CREATE TABLE gallery_sections (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category_id INTEGER,
            name TEXT,
            FOREIGN KEY (category_id) REFERENCES gallery_categories (id),
            UNIQUE(category_id, name)
          )
        ''');

        // Daily Monitoring Data table
        await db.execute('''
          CREATE TABLE daily_monitoring_data (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category_id INTEGER,
            section_id INTEGER,
            date TEXT,
            status TEXT,
            number_value TEXT,
            remarks TEXT,
            rh_value TEXT,
            temperature_value TEXT,
            working_value TEXT,
            not_working_value TEXT,
            missing_value TEXT,
            created_at TEXT,
            FOREIGN KEY (category_id) REFERENCES gallery_categories (id),
            FOREIGN KEY (section_id) REFERENCES gallery_sections (id),
            UNIQUE(category_id, section_id, date)
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS monitoring_records (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT,
              section TEXT,
              data TEXT,
              date TEXT
            )
          ''');
        }
        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS gallery_categories (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT UNIQUE,
              type TEXT,
              icon_path TEXT,
              description TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE IF NOT EXISTS gallery_sections (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              category_id INTEGER,
              name TEXT,
              FOREIGN KEY (category_id) REFERENCES gallery_categories (id),
              UNIQUE(category_id, name)
            )
          ''');
          await db.execute('''
            CREATE TABLE IF NOT EXISTS daily_monitoring_data (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              category_id INTEGER,
              section_id INTEGER,
              date TEXT,
              status TEXT,
              number_value TEXT,
              remarks TEXT,
              rh_value TEXT,
              temperature_value TEXT,
              working_value TEXT,
              not_working_value TEXT,
              missing_value TEXT,
              created_at TEXT,
              FOREIGN KEY (category_id) REFERENCES gallery_categories (id),
              FOREIGN KEY (section_id) REFERENCES gallery_sections (id),
              UNIQUE(category_id, section_id, date)
            )
          ''');
        }
      },
    );
  }

  // ------------------ USERS ------------------
  static Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await database;
    return await db.insert(
      'users',
      user,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<Map<String, dynamic>?> getUser(String username) async {
    final db = await database;
    final res = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );
    if (res.isNotEmpty) {
      return res.first;
    }
    return null;
  }

  static Future<int> updatePassword(String username, String newPass) async {
    final db = await database;
    return await db.update(
      'users',
      {'password': newPass},
      where: 'username = ?',
      whereArgs: [username],
    );
  }

  // ------------------ GALLERY CATEGORIES ------------------
  static Future<int> insertGalleryCategory(
    Map<String, dynamic> category,
  ) async {
    final db = await database;
    return await db.insert(
      'gallery_categories',
      category,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getAllGalleryCategories() async {
    final db = await database;
    return await db.query('gallery_categories', orderBy: 'name');
  }

  static Future<Map<String, dynamic>?> getGalleryCategoryByName(
    String name,
  ) async {
    final db = await database;
    final res = await db.query(
      'gallery_categories',
      where: 'name = ?',
      whereArgs: [name],
    );
    return res.isNotEmpty ? res.first : null;
  }

  static Future<int> getOrCreateGalleryCategory(
    Map<String, dynamic> category,
  ) async {
    final existing = await getGalleryCategoryByName(category['name']);
    if (existing != null) return existing['id'] as int;

    final db = await database;
    return await db.insert(
      'gallery_categories',
      category,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ------------------ GALLERY SECTIONS ------------------
  static Future<int> insertGallerySection(Map<String, dynamic> section) async {
    final db = await database;
    return await db.insert(
      'gallery_sections',
      section,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getSectionsByCategory(
    int categoryId,
  ) async {
    final db = await database;
    return await db.query(
      'gallery_sections',
      where: 'category_id = ?',
      whereArgs: [categoryId],
      orderBy: 'name',
    );
  }

  static Future<Map<String, dynamic>?> getSectionByName(
    int categoryId,
    String name,
  ) async {
    final db = await database;
    final res = await db.query(
      'gallery_sections',
      where: 'category_id = ? AND name = ?',
      whereArgs: [categoryId, name],
    );
    return res.isNotEmpty ? res.first : null;
  }

  static Future<int> getOrCreateGallerySection(
    int categoryId,
    String sectionName,
  ) async {
    final existing = await getSectionByName(categoryId, sectionName);
    if (existing != null) return existing['id'] as int;

    final db = await database;
    return await db.insert('gallery_sections', {
      'category_id': categoryId,
      'name': sectionName,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ------------------ DAILY MONITORING DATA ------------------
  static Future<int> saveDailyMonitoringData(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('daily_monitoring_data', {
      ...data,
      'created_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<Map<String, dynamic>>> getDailyDataByDate(
    String date,
  ) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT d.*, c.name as category_name, s.name as section_name
      FROM daily_monitoring_data d
      LEFT JOIN gallery_categories c ON d.category_id = c.id
      LEFT JOIN gallery_sections s ON d.section_id = s.id
      WHERE d.date = ?
      ORDER BY c.name, s.name
    ''',
      [date],
    );
  }

  static Future<List<Map<String, dynamic>>> getDailyDataByCategoryAndDate(
    int categoryId,
    String date,
  ) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT d.*, s.name as section_name
      FROM daily_monitoring_data d
      LEFT JOIN gallery_sections s ON d.section_id = s.id
      WHERE d.category_id = ? AND d.date = ?
      ORDER BY s.name
    ''',
      [categoryId, date],
    );
  }

  static Future<bool> hasDataForDate(String date) async {
    final db = await database;
    final res = await db.rawQuery(
      'SELECT COUNT(*) as count FROM daily_monitoring_data WHERE date = ?',
      [date],
    );
    return (res.first['count'] as int) > 0;
  }

  static Future<int> deleteDailyDataByDate(String date) async {
    final db = await database;
    return await db.delete(
      'daily_monitoring_data',
      where: 'date = ?',
      whereArgs: [date],
    );
  }

  static Future<void> initializeGalleryData() async {
    // Initialize gallery categories and sections
    final galleryCategories = [
      {
        'name': 'NATIONAL ETHNOGRAPHIC',
        'type': 'gallery',
        'icon_path': 'assets/icons/gallery_icons/ethnographic.png',
        'description': 'Preserves cultural and heritage artifacts.',
      },
      {
        'name': 'ARCHAEOLOGICAL COLLECTION',
        'type': 'gallery',
        'icon_path': 'assets/icons/gallery_icons/archaeology.png',
        'description': 'Ancient objects and excavation finds.',
      },
      {
        'name': 'BOTANICAL COLLECTION',
        'type': 'gallery',
        'icon_path': 'assets/icons/gallery_icons/botanical.png',
        'description': 'Plant specimens and botanical materials.',
      },
      {
        'name': 'ZOOLOGICAL COLLECTION',
        'type': 'gallery',
        'icon_path': 'assets/icons/gallery_icons/zoological.png',
        'description': 'Animal specimens and zoological materials.',
      },
      {
        'name': 'GEOLOGICAL COLLECTION',
        'type': 'gallery',
        'icon_path': 'assets/icons/gallery_icons/geology.png',
        'description': 'Rocks, minerals and geological specimens.',
      },
      {
        'name': 'EXHIBITION SYSTEMS',
        'type': 'gallery',
        'icon_path': 'assets/icons/gallery_icons/exhibition sys.png',
        'description': 'Exhibition display systems and structures.',
      },
      {
        'name': 'EXHIBITION COLLATERALS',
        'type': 'gallery',
        'icon_path': 'assets/icons/gallery_icons/exhibition colla.png',
        'description': 'Exhibition promotional and informational materials.',
      },
      {
        'name': 'EQUIPMENT UNITS AND FIXTURES',
        'type': 'gallery',
        'icon_path': 'assets/icons/gallery_icons/equipment.png',
        'description': 'Museum equipment and fixtures.',
      },
    ];

    final repositoryCategories = [
      {
        'name': 'REPOSITORY MONITORING CHECKLIST',
        'type': 'repository',
        'icon_path': 'assets/icons/repository_icons/checklist.png',
        'description': 'Checklist for secure storage.',
      },
      {
        'name': 'ARCHEOLOGICAL SPECIMEN INVENTORY RECORD',
        'type': 'repository',
        'icon_path': 'assets/icons/repository_icons/record.png',
        'description': 'Inventory of specimen',
      },
      {
        'name': 'REPOSITORY DATA LOGGER',
        'type': 'repository',
        'icon_path': 'assets/icons/repository_icons/logger.png',
        'description': 'Logging data temperatures',
      },
    ];

    // Insert categories
    for (var category in [...galleryCategories, ...repositoryCategories]) {
      await insertGalleryCategory(category);
    }

    // Insert sections for each category
    final sectionsData = {
      'NATIONAL ETHNOGRAPHIC': [
        'Inspections',
        'Inventoried',
        'Assessed condition',
        'Brushed-off surface dust',
        'Cotton swabbed molds',
        'Pulled-out for conservation',
        'Transferred to another gallery or repository',
        'Placed / replaced support such as mylar sheet, bolster, acrylic, etc.',
      ],
      'ARCHAEOLOGICAL COLLECTION': [
        'Inspections',
        'Brushed-off surface dust',
        'Inventoried',
        'Assessed condition',
        'Pulled-out for conservation',
        'Transferred to another gallery or repository',
      ],
      'BOTANICAL COLLECTION': [
        'Inspections',
        'Brushed-off surface dust',
        'Inventoried',
        'Assessed condition',
        'Pulled-out for conservation',
        'Transferred to another gallery or repository',
      ],
      'ZOOLOGICAL COLLECTION': [
        'Inspections',
        'Brushed-off surface dust',
        'Inventoried',
        'Assessed condition',
        'Pulled-out for conservation',
        'Transferred to another gallery or repository',
      ],
      'GEOLOGICAL COLLECTION': [
        'Inspections',
        'Brushed-off surface dust',
        'Inventoried',
        'Assessed condition',
        'Pulled-out for conservation',
        'Transferred to another gallery or repository',
      ],
      'EXHIBITION SYSTEMS': [
        'Inspections',
        'Brushed-off surface dust',
        'Vacuumed accumulated dust and insects inside the cases and diffusers',
        'Wiped glass panels with glass cleaner and microfiber cloth',
        'Placed / replaced silica gel',
        'Repainted vitrine / pedestal / panel',
        'Replaced damaged glass panel',
      ],
      'EXHIBITION COLLATERALS': [
        'Inspections',
        'Pulled-out for reprinting',
        'Reprinted text, map, photo, caption, reminder',
        'Mounted text, map, photo, caption, reminder on sintra or foam board',
        'Installed mounted text, map, photo, caption, reminder',
      ],
      'EQUIPMENT UNITS AND FIXTURES': [
        'Dehumidifier',
        'Data Logger',
        'Sharp TV AQUOS, 45',
        'USB 16gb',
        'Cooler',
        'Ceiling Fan',
        'Tube Lights',
        'Emergency Light',
        'Track Lights',
      ],
      'REPOSITORY MONITORING CHECKLIST': [
        'Entry and exit (doors and windows) are secured',
        'Lighting adequate and operational',
        'Walkways/floor areas are clean and clear of mess, obstructions and trip hazards',
        'Wall surfaces are clean and in good condition – no leaks',
        'Ventilation is adequate and temperature is comfortable',
        'Area is free from odors',
        'Cabinets, drawers, racks, crates, etc. are clean',
        'Tables are clean and organized',
        'No pest/s found (e.g., termite, cockroaches)',
        'Vaults are in good condition (w/batteries)',
        'Equipment in place and functional',
      ],
      'ARCHEOLOGICAL SPECIMEN INVENTORY RECORD': [
        'Inventory recording and documentation',
      ],
      'REPOSITORY DATA LOGGER': [
        'Gallery 1',
        'Gallery 2',
        'Gallery 3',
        'Gallery 4',
      ],
    };

    for (var categoryName in sectionsData.keys) {
      final category = await getGalleryCategoryByName(categoryName);
      if (category != null) {
        for (var sectionName in sectionsData[categoryName]!) {
          await getOrCreateGallerySection(category['id'] as int, sectionName);
        }
      }
    }

    if (kDebugMode) {
      print('Gallery data initialization completed successfully');
    }
  }

  // ------------------ MONITORING RECORDS (Legacy) ------------------
  static Future<int> insertRecord(Map<String, dynamic> record) async {
    final db = await database;
    return await db.insert(
      'monitoring_records',
      record,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getRecordsByDate(
    String date,
  ) async {
    final db = await database;
    return await db.query(
      'monitoring_records',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'id DESC',
    );
  }

  static Future<List<Map<String, dynamic>>> getAllRecords() async {
    final db = await database;
    return await db.query('monitoring_records', orderBy: 'date DESC');
  }

  static Future<int> deleteRecord(int id) async {
    final db = await database;
    return await db.delete(
      'monitoring_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> clearRecords() async {
    final db = await database;
    await db.delete('monitoring_records');
  }
}
