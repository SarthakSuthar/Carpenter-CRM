import 'package:carpenter_crm/app/data/models/app_model.dart'; // Ensure this matches your actual file name
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('shop_master.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
    );
  }

  // Enable Foreign Keys
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  // Create the 4 Tables
  Future<void> _onCreate(Database db, int version) async {
    // 1. Items
    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        measurement TEXT,
        rate REAL NOT NULL
      )
    ''');

    // 2. Orders
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_name TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');

    // 3. Notes (Child of Orders)
    await db.execute('''
      CREATE TABLE order_notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        content TEXT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');

    // 4. Line Items (Child of Orders + Link to Items)
    await db.execute('''
      CREATE TABLE order_line_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        item_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        amount REAL NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
        FOREIGN KEY (item_id) REFERENCES items (id)
      )
    ''');

    // Optional: Seed initial data immediately
    await _seedData(db);
  }

  // --- Seed Data ---
  Future<void> _seedData(Database db) async {
    await db.insert('items', {
      'name': 'Apple',
      'measurement': 'kg',
      'rate': 2.50,
    });
    await db.insert('items', {
      'name': 'Banana',
      'measurement': 'dozen',
      'rate': 1.20,
    });
    await db.insert('items', {
      'name': 'Milk',
      'measurement': 'liter',
      'rate': 0.99,
    });
    await db.insert('items', {
      'name': 'Bread',
      'measurement': 'loaf',
      'rate': 1.50,
    });
  }

  // --- READ Operations ---

  Future<List<Item>> getItems() async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT DISTINCT name FROM items ORDER BY name ASC',
    );
    return result
        .map(
          (row) => Item(
            id: 0,
            name: row['name'] as String,
            measurement: '',
            rate: 0.0,
          ),
        )
        .toList();
  }

  Future<List<FullOrder>> getAllOrders() async {
    final db = await instance.database;
    final orderMaps = await db.query('orders', orderBy: 'created_at DESC');
    List<FullOrder> fullOrders = [];

    for (var orderMap in orderMaps) {
      int orderId = orderMap['id'] as int;

      // Fetch Notes
      final noteMaps = await db.query(
        'order_notes',
        where: 'order_id = ?',
        whereArgs: [orderId],
      );
      List<String> notes = noteMaps.map((n) => n['content'] as String).toList();

      // Fetch Items
      final itemMaps = await db.rawQuery(
        '''
        SELECT li.item_id, li.quantity, li.amount, i.name, i.rate 
        FROM order_line_items li
        INNER JOIN items i ON li.item_id = i.id
        WHERE li.order_id = ?
      ''',
        [orderId],
      );

      List<CartItem> items = itemMaps
          .map(
            (i) => CartItem(
              itemId: i['item_id'] as int,
              itemName: i['name'] as String,
              quantity: i['quantity'] as int,
              rate: i['rate'] as double,
            ),
          )
          .toList();

      fullOrders.add(
        FullOrder(
          id: orderId,
          customerName: orderMap['customer_name'] as String,
          createdAt: orderMap['created_at'] as int,
          notes: notes,
          items: items,
        ),
      );
    }
    return fullOrders;
  }

  // --- HELPER: Find or Create Logic ---
  // THIS FIXES THE CRASH
  Future<int> _getValidItemId(
    Transaction txn,
    String name,
    double rate,
    String measurement,
  ) async {
    // Check if exists
    final List<Map<String, dynamic>> maps = await txn.query(
      'items',
      columns: ['id'],
      where: 'name = ?',
      whereArgs: [name],
    );

    if (maps.isNotEmpty) {
      return maps.first['id'] as int;
    } else {
      // Create new
      return await txn.insert('items', {
        'name': name,
        'rate': rate,
        'measurement': measurement,
      });
    }
  }

  // --- WRITE Operations ---

  Future<void> createOrder(FullOrder order) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      // 1. Insert Order
      final orderId = await txn.insert('orders', {
        'customer_name': order.customerName,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });

      // 2. Insert Notes (Batch is fine here)
      final batchNotes = txn.batch();
      for (String note in order.notes) {
        batchNotes.insert('order_notes', {
          'order_id': orderId,
          'content': note,
        });
      }
      await batchNotes.commit(noResult: true);

      // 3. Insert Items (Standard Loop needed for await)
      // We cannot use batch here because we need to calculate the ID first
      for (CartItem item in order.items) {
        // Get valid ID (either 5 or newly created 6)
        int validItemId = await _getValidItemId(
          txn,
          item.itemName ?? "Unknown",
          item.rate,
          "ft",
        );

        await txn.insert('order_line_items', {
          'order_id': orderId,
          'item_id': validItemId,
          'quantity': item.quantity,
          'amount': item.totalAmount,
        });
      }
    });
  }

  Future<void> deleteOrder(int id) async {
    final db = await instance.database;
    await db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  // --- UPDATE Operation ---

  Future<void> updateOrder(FullOrder order) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      // 1. Update Header
      await txn.update(
        'orders',
        {'customer_name': order.customerName},
        where: 'id = ?',
        whereArgs: [order.id],
      );

      // 2. Clean Slate
      await txn.delete(
        'order_notes',
        where: 'order_id = ?',
        whereArgs: [order.id],
      );
      await txn.delete(
        'order_line_items',
        where: 'order_id = ?',
        whereArgs: [order.id],
      );

      // 3. Re-insert Notes
      final batchNotes = txn.batch();
      for (String note in order.notes) {
        batchNotes.insert('order_notes', {
          'order_id': order.id,
          'content': note,
        });
      }
      await batchNotes.commit(noResult: true);

      // 4. Re-insert Items (Standard Loop)
      for (CartItem item in order.items) {
        int validItemId = await _getValidItemId(
          txn,
          item.itemName ?? "Unknown",
          item.rate,
          "ft",
        );

        await txn.insert('order_line_items', {
          'order_id': order.id,
          'item_id': validItemId,
          'quantity': item.quantity,
          'amount': item.totalAmount,
        });
      }
    });
  }
}
