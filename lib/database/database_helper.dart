// This file manages the SQLite database used by the application.
// It creates and maintains the user, vehicle and booking tables
// and provides functions for storing, retrieving and updating data.
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  // Use one shared database helper throughout the application.
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  // Open the database or reuse the existing connection.
  Future<Database> get database async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();

    _database = await openDatabase(
      join(dbPath, 'car_rental.db'),
      version: 2,

      onConfigure: (db) async {
        // Enable foreign-key relationships.
        await db.execute('PRAGMA foreign_keys = ON');
      },

      onCreate: _createTables,

      // Add the phone column to existing databases.
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
              'ALTER TABLE users ADD COLUMN phone TEXT'
          );
        }
      },
    );

    return _database!;
  }

  // Create the three main database tables.
  Future<void> _createTables(Database db, int version) async {

    // Stores administrator and customer accounts.
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        phone TEXT,
        role TEXT NOT NULL DEFAULT 'customer'
      )
    ''');

    // Stores vehicle information.
    await db.execute('''
      CREATE TABLE vehicles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        make TEXT NOT NULL,
        model TEXT NOT NULL,
        year INTEGER NOT NULL,
        plate TEXT NOT NULL UNIQUE,
        daily_rate REAL NOT NULL,
        active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Stores customer vehicle bookings.
    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        vehicle_id INTEGER NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        days INTEGER NOT NULL,
        subtotal REAL NOT NULL,
        discount REAL NOT NULL,
        vat REAL NOT NULL,
        total REAL NOT NULL,
        status TEXT NOT NULL DEFAULT 'Pending',

        FOREIGN KEY(user_id) REFERENCES users(id),
        FOREIGN KEY(vehicle_id) REFERENCES vehicles(id)
      )
    ''');

    // Insert a demonstration administrator account.
    await db.insert('users', {
      'name': 'Administrator',
      'email': 'ad@min.com',
      'password': 'admin123',
      'phone': '',
      'role': 'admin',
    });

    // Insert a demonstration customer account.
    await db.insert('users', {
      'name': 'Saqi',
      'email': 'saqi@gmail.com',
      'password': 'cus123',
      'phone': '',
      'role': 'customer',
    });

    // Insert a demonstration customer account.
    await db.insert('users', {
      'name': 'Alvi',
      'email': 'alvi@gmail.com',
      'password': 'cus456',
      'phone': '',
      'role': 'customer',
    });

    // Insert sample vehicles when the database is first created.
    final vehicles = [
      {
        'make': 'Toyota',
        'model': 'Yaris',
        'year': 2023,
        'plate': 'OM-1001',
        'daily_rate': 12.0,
        'active': 1,
      },
      {
        'make': 'Nissan',
        'model': 'Sunny',
        'year': 2022,
        'plate': 'OM-1002',
        'daily_rate': 14.0,
        'active': 1,
      },
      {
        'make': 'Hyundai',
        'model': 'Tucson',
        'year': 2024,
        'plate': 'OM-1003',
        'daily_rate': 22.0,
        'active': 1,
      },
    ];

    for (final vehicle in vehicles) {
      await db.insert('vehicles', vehicle);
    }
  }

  // Register a new customer account.
  Future<int> registerUser(
      String name,
      String email,
      String password, {
        String phone = '',
      }) async {
    final db = await database;

    return db.insert('users', {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'phone': phone.trim(),
      'role': 'customer',
    });
  }

  // Check the email and password during login.
  Future<Map<String, Object?>?> login(
      String email,
      String password,
      ) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [
        email.trim().toLowerCase(),
        password,
      ],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return result.first;
  }

  // Retrieve a user's profile using their ID.
  Future<Map<String, Object?>?> getUserById(int userId) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // Update a user's name, email and phone number.
  Future<int> updateUser({
    required int userId,
    required String name,
    required String email,
    required String phone,
  }) async {
    final db = await database;

    return db.update(
      'users',
      {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'phone': phone.trim(),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // Retrieve vehicles that have not been removed.
  Future<List<Map<String, Object?>>> getVehicles() async {
    final db = await database;

    return db.query(
      'vehicles',
      where: 'active = 1',
      orderBy: 'make, model',
    );
  }

  // Add a new vehicle.
  Future<int> addVehicle(
      Map<String, Object?> vehicle,
      ) async {
    final db = await database;
    return db.insert('vehicles', vehicle);
  }

  // Update an existing vehicle.
  Future<int> updateVehicle(
      int id,
      Map<String, Object?> vehicle,
      ) async {
    final db = await database;

    return db.update(
      'vehicles',
      vehicle,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Hide a vehicle without deleting its previous booking records.
  Future<int> deleteVehicle(int id) async {
    final db = await database;

    return db.update(
      'vehicles',
      {'active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Check whether another booking overlaps the requested dates.
  Future<bool> isVehicleAvailable(
      int vehicleId,
      DateTime start,
      DateTime end,
      ) async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT COUNT(*) AS total
      FROM bookings
      WHERE vehicle_id = ?
      AND status != 'Cancelled'
      AND start_date <= ?
      AND end_date >= ?
    ''', [
      vehicleId,
      _dateString(end),
      _dateString(start),
    ]);

    return (result.first['total'] as int) == 0;
  }

  // Insert a booking only if the selected dates are available.
  Future<int> addBooking({
    required int userId,
    required int vehicleId,
    required DateTime start,
    required DateTime end,
    required int days,
    required double subtotal,
    required double discount,
    required double vat,
    required double total,
  }) async {
    final db = await database;

    return db.transaction((txn) async {

      // Recheck availability before inserting.
      final conflicts = await txn.rawQuery('''
        SELECT COUNT(*) AS total
        FROM bookings
        WHERE vehicle_id = ?
        AND status != 'Cancelled'
        AND start_date <= ?
        AND end_date >= ?
      ''', [
        vehicleId,
        _dateString(end),
        _dateString(start),
      ]);

      if ((conflicts.first['total'] as int) > 0) {
        throw Exception(
          'This vehicle is already booked for those dates.',
        );
      }

      return txn.insert('bookings', {
        'user_id': userId,
        'vehicle_id': vehicleId,
        'start_date': _dateString(start),
        'end_date': _dateString(end),
        'days': days,
        'subtotal': subtotal,
        'discount': discount,
        'vat': vat,
        'total': total,
        'status': 'Pending',
      });
    });
  }

  // Retrieve bookings, including customer and vehicle information.
  Future<List<Map<String, Object?>>> getBookings({
    int? userId,
  }) async {
    final db = await database;

    final where = userId == null
        ? ''
        : 'WHERE b.user_id = ?';

    final args = userId == null
        ? <Object?>[]
        : <Object?>[userId];

    return db.rawQuery('''
      SELECT b.*,
             u.name AS customer_name,
             u.email AS customer_email,
             v.make,
             v.model,
             v.plate
      FROM bookings b
      JOIN users u ON b.user_id = u.id
      JOIN vehicles v ON b.vehicle_id = v.id
      $where
      ORDER BY b.id DESC
    ''', args);
  }

  // Update the booking status from the administrator page.
  Future<int> updateBookingStatus(
      int bookingId,
      String status,
      ) async {
    final db = await database;

    return db.update(
      'bookings',
      {'status': status},
      where: 'id = ?',
      whereArgs: [bookingId],
    );
  }

  // Generate booking count and revenue information.
  Future<Map<String, Object?>> getReport() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT COUNT(*) AS booking_count,
             COALESCE(SUM(total), 0) AS revenue
      FROM bookings
      WHERE status != 'Cancelled'
    ''');

    return result.first;
  }

  // Convert dates into YYYY-MM-DD format.
  String _dateString(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
}