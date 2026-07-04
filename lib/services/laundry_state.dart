import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

// ── Models (Final) ───────────────────────────────────────────────────────────

class TransactionItem {
  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final String time;
  final bool isIncome;
  final DateTime date;

  TransactionItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.time,
    required this.isIncome,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'amount': amount,
        'time': time,
        'isIncome': isIncome,
        'date': date.toIso8601String(),
      };

  factory TransactionItem.fromMap(Map<dynamic, dynamic> map) => TransactionItem(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        subtitle: map['subtitle'] ?? '',
        amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
        time: map['time'] ?? '',
        isIncome: map['isIncome'] ?? true,
        date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
      );
}

class StockItem {
  final String id;
  final String name;
  double quantity; // Not final, can update directly for sales/restock qty
  final String unit;
  final double maxQuantity;
  final IconData icon;

  StockItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.maxQuantity,
    required this.icon,
  });

  double get level => maxQuantity > 0 ? (quantity / maxQuantity).clamp(0.0, 1.0) : 0.0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'maxQuantity': maxQuantity,
        'iconCode': icon.codePoint,
      };

  factory StockItem.fromMap(Map<dynamic, dynamic> map) => StockItem(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        quantity: (map['quantity'] as num?)?.toDouble() ?? 0.0,
        unit: map['unit'] ?? '',
        maxQuantity: (map['maxQuantity'] as num?)?.toDouble() ?? 0.0,
        icon: IconData(
          map['iconCode'] ?? Icons.inventory_2_outlined.codePoint,
          fontFamily: 'MaterialIcons',
        ),
      );
}

class UtilityItem {
  final String id;
  final String name;
  double current;
  final double max;
  final String unit;
  final IconData icon;
  final Color color;

  UtilityItem({
    required this.id,
    required this.name,
    required this.current,
    required this.max,
    required this.unit,
    required this.icon,
    required this.color,
  });

  double get progress => max > 0 ? (current / max).clamp(0.0, 1.0) : 0.0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'current': current,
        'max': max,
        'unit': unit,
        'iconCode': icon.codePoint,
        'colorA': color.a,
        'colorR': color.r,
        'colorG': color.g,
        'colorB': color.b,
      };

  factory UtilityItem.fromMap(Map<dynamic, dynamic> map) {
    Color color;
    if (map.containsKey('colorA')) {
      color = Color.fromARGB(
        (map['colorA'] as num).toInt(),
        (map['colorR'] as num).toInt(),
        (map['colorG'] as num).toInt(),
        (map['colorB'] as num).toInt(),
      );
    } else {
      color = Colors.blue;
    }
    return UtilityItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      current: (map['current'] as num?)?.toDouble() ?? 0.0,
      max: (map['max'] as num?)?.toDouble() ?? 10.0,
      unit: map['unit'] ?? '',
      icon: IconData(
        map['iconCode'] ?? Icons.device_thermostat.codePoint,
        fontFamily: 'MaterialIcons',
      ),
      color: color,
    );
  }
}

class ProductItem {
  final String id;
  final String name;
  final double price;
  final IconData icon;
  final String category;

  ProductItem({
    required this.id,
    required this.name,
    required this.price,
    required this.icon,
    required this.category,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'price': price,
        'iconCode': icon.codePoint,
        'category': category,
      };

  factory ProductItem.fromMap(Map<dynamic, dynamic> map) => ProductItem(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        price: (map['price'] as num?)?.toDouble() ?? 0.0,
        icon: IconData(
          map['iconCode'] ?? Icons.shopping_bag.codePoint,
          fontFamily: 'MaterialIcons',
        ),
        category: map['category'] ?? 'Sabun',
      );
}

class CustomerOrder {
  final String id;
  final String customerName;
  final DateTime date;
  final String time;
  final List<Map<String, dynamic>> services;
  final List<Map<String, dynamic>> shopItems;
  final double totalPrice;

  CustomerOrder({
    required this.id,
    required this.customerName,
    required this.date,
    required this.time,
    required this.services,
    required this.shopItems,
    required this.totalPrice,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'customerName': customerName,
        'date': date.toIso8601String(),
        'time': time,
        'services': services,
        'shopItems': shopItems,
        'totalPrice': totalPrice,
      };

  factory CustomerOrder.fromMap(Map<dynamic, dynamic> map) => CustomerOrder(
        id: map['id'] ?? '',
        customerName: map['customerName'] ?? '',
        date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
        time: map['time'] ?? '',
        services: List<Map<String, dynamic>>.from(
          (map['services'] as List?)?.map((e) => Map<String, dynamic>.from(e)) ?? [],
        ),
        shopItems: List<Map<String, dynamic>>.from(
          (map['shopItems'] as List?)?.map((e) => Map<String, dynamic>.from(e)) ?? [],
        ),
        totalPrice: (map['totalPrice'] as num?)?.toDouble() ?? 0.0,
      );
}

class LaundryPricing {
  final Map<String, double> prices;
  LaundryPricing(this.prices);
  static const Map<String, double> _defaults = {
    'ditempat_cuci': 6000,
    'ditempat_kering': 4000,
    'ditempat_setrika': 5000,
    'dropout_cuci': 12000,
    'dropout_kering': 8000,
    'dropout_setrika': 8000,
  };
  double getPrice(String category, String serviceType) {
    final key = '${category}_${serviceType.toLowerCase()}';
    return prices[key] ?? _defaults[key] ?? 0.0;
  }

  Map<String, dynamic> toMap() => prices;
  factory LaundryPricing.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) return LaundryPricing(Map.from(_defaults));
    final merged = Map<String, double>.from(_defaults);
    map.forEach((k, v) {
      if (k is String && v is num) merged[k] = v.toDouble();
    });
    return LaundryPricing(merged);
  }
  factory LaundryPricing.defaults() => LaundryPricing(Map.from(_defaults));
}

// ── State (Final & Fixed) ──────────────────────────────────────────────────

class LaundryState extends ChangeNotifier {
  static final LaundryState _instance = LaundryState._internal();
  factory LaundryState() => _instance;
  LaundryState._internal();

  late Box _settingsBox;
  late Box _transactionsBox;
  late Box _ordersBox;
  late Box _stocksBox;
  late Box _utilitiesBox;
  late Box _productsBox;

  double _totalBalance = 0;
  int _ditempatCount = 0;
  int _dropoutCount = 0;
  LaundryPricing _pricing = LaundryPricing.defaults();

  List<TransactionItem> _transactions = [];
  List<StockItem> _stockItems = [];
  List<ProductItem> _products = [];
  List<CustomerOrder> _orders = [];
  List<UtilityItem> _utilities = [];

  double get totalBalance => _totalBalance;
  int get ditempatCount => _ditempatCount;
  int get dropoutCount => _dropoutCount;
  LaundryPricing get pricing => _pricing;
  List<TransactionItem> get transactions => _transactions;
  List<StockItem> get stockItems => _stockItems;
  List<UtilityItem> get utilities => _utilities;
  List<ProductItem> get products => _products;
  List<CustomerOrder> get orders => _orders;

  double get totalIncome => _transactions.where((t) => t.isIncome).fold(0.0, (sum, t) => sum + t.amount);
  double get totalExpense => _transactions.where((t) => !t.isIncome).fold(0.0, (sum, t) => sum + t.amount);

  Future<void> initHive() async {
    _settingsBox = await Hive.openBox('laundry_settings');
    _transactionsBox = await Hive.openBox('laundry_transactions');
    _ordersBox = await Hive.openBox('laundry_orders');
    _stocksBox = await Hive.openBox('laundry_stocks');
    _utilitiesBox = await Hive.openBox('laundry_utilities');
    _productsBox = await Hive.openBox('laundry_products');

    _totalBalance = (_settingsBox.get('totalBalance') as num?)?.toDouble() ?? 0.0;
    _ditempatCount = _settingsBox.get('ditempatCount') ?? _settingsBox.get('biasaCount') ?? 0;
    _dropoutCount = _settingsBox.get('dropoutCount') ?? 0;

    final rawPricing = _settingsBox.get('laundryPricing');
    _pricing = LaundryPricing.fromMap(rawPricing != null ? Map<dynamic, dynamic>.from(rawPricing) : null);

    _transactions = _transactionsBox.values.map((e) => TransactionItem.fromMap(Map<dynamic, dynamic>.from(e as Map))).toList();
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    _orders = _ordersBox.values.map((e) => CustomerOrder.fromMap(Map<dynamic, dynamic>.from(e as Map))).toList();
    _orders.sort((a, b) => b.date.compareTo(a.date));
    _stockItems = _stocksBox.values.map((e) => StockItem.fromMap(Map<dynamic, dynamic>.from(e as Map))).toList();
    _products = _productsBox.values.map((e) => ProductItem.fromMap(Map<dynamic, dynamic>.from(e as Map))).toList();
    _utilities = _utilitiesBox.values.map((e) => UtilityItem.fromMap(Map<dynamic, dynamic>.from(e as Map))).toList();

    if (_utilities.isEmpty) {
      _utilities = [
        UtilityItem(id: 'gas', name: 'Gas LPG', current: 0, max: 10, unit: 'Tabung', icon: Icons.local_fire_department_outlined, color: const Color(0xFFFF9500)),
        UtilityItem(id: 'air', name: 'Air PDAM', current: 0, max: 100, unit: '%', icon: Icons.water_drop_outlined, color: const Color(0xFF3A98FF)),
        UtilityItem(id: 'lis', name: 'Listrik', current: 0, max: 250, unit: 'kWh', icon: Icons.bolt_outlined, color: const Color(0xFFFF9500)),
      ];
      await _saveUtilities();
    }
    await checkDailyReset();
  }

  Future<void> checkDailyReset() async {
    final now = DateTime.now();
    final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final lastReset = _settingsBox.get('lastResetDate') as String?;
    if (lastReset != todayStr) {
      await _ordersBox.clear();
      _orders = [];
      _ditempatCount = 0;
      _dropoutCount = 0;
      await _settingsBox.put('ditempatCount', 0);
      await _settingsBox.put('dropoutCount', 0);
      await _settingsBox.put('lastResetDate', todayStr);
      notifyListeners();
    }
  }

  Future<void> updatePricingKey(String key, double value) async {
    _pricing.prices[key] = value;
    await _settingsBox.put('laundryPricing', Map<String, double>.from(_pricing.prices));
    notifyListeners();
  }

  Future<void> savePricing(Map<String, double> newPrices) async {
    newPrices.forEach((k, v) => _pricing.prices[k] = v);
    await _settingsBox.put('laundryPricing', Map<String, double>.from(_pricing.prices));
    notifyListeners();
  }

  Future<void> _saveBalance() async => _settingsBox.put('totalBalance', _totalBalance);
  Future<void> _saveCounters() async {
    await _settingsBox.put('ditempatCount', _ditempatCount);
    await _settingsBox.put('dropoutCount', _dropoutCount);
  }
  Future<void> _saveTransactions() async {
    await _transactionsBox.clear();
    for (int i = 0; i < _transactions.length; i++) {
      await _transactionsBox.put(i.toString(), _transactions[i].toMap());
    }
  }
  Future<void> _saveOrders() async {
    await _ordersBox.clear();
    for (int i = 0; i < _orders.length; i++) {
      await _ordersBox.put(i.toString(), _orders[i].toMap());
    }
  }
  Future<void> _saveStocks() async {
    await _stocksBox.clear();
    for (int i = 0; i < _stockItems.length; i++) {
      await _stocksBox.put(i.toString(), _stockItems[i].toMap());
    }
  }
  Future<void> _saveUtilities() async {
    await _utilitiesBox.clear();
    for (int i = 0; i < _utilities.length; i++) {
      await _utilitiesBox.put(i.toString(), _utilities[i].toMap());
    }
  }
  Future<void> _saveProducts() async {
    await _productsBox.clear();
    for (int i = 0; i < _products.length; i++) {
      await _productsBox.put(i.toString(), _products[i].toMap());
    }
  }

  Future<void> addTransaction({required String title, required String subtitle, required double amount, required bool isIncome}) async {
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    _transactions.insert(0, TransactionItem(id: now.millisecondsSinceEpoch.toString(), title: title, subtitle: subtitle, amount: amount, time: timeStr, isIncome: isIncome, date: now));
    if (isIncome) { _totalBalance += amount; } else { _totalBalance -= amount; }
    await _saveBalance();
    await _saveTransactions();
    notifyListeners();
  }

  Future<void> addCustomerOrder({required String customerName, required List<Map<String, dynamic>> services, required List<Map<String, dynamic>> shopItems, required double totalPrice, required bool containsDropout}) async {
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final orderId = 'INV-${now.millisecondsSinceEpoch.toString().substring(7)}';
    final order = CustomerOrder(id: now.millisecondsSinceEpoch.toString(), customerName: customerName, date: now, time: timeStr, services: services, shopItems: shopItems, totalPrice: totalPrice);
    _orders.insert(0, order);
    await _saveOrders();
    final serviceSummary = services.map((s) => s['type'] as String).join(', ');
    final itemsSummary = shopItems.isNotEmpty ? ' + ${shopItems.map((si) => "${si['name']} x${si['qty']}").join(', ')}' : '';
    _transactions.insert(0, TransactionItem(id: now.millisecondsSinceEpoch.toString(), title: 'Order #$orderId', subtitle: '$customerName ($serviceSummary$itemsSummary)', amount: totalPrice, time: timeStr, isIncome: true, date: now));
    _totalBalance += totalPrice;
    await _saveBalance();
    await _saveTransactions();
    for (final item in shopItems) {
      final itemName = item['name'] as String;
      final stockIdx = _stockItems.indexWhere((s) => s.name.toLowerCase() == itemName.toLowerCase());
      if (stockIdx != -1) {
        _stockItems[stockIdx].quantity = (_stockItems[stockIdx].quantity - (item['qty'] as num)).clamp(0.0, double.infinity);
      }
    }
    await _saveStocks();
    if (containsDropout) { _dropoutCount++; } else { _ditempatCount++; }
    await _saveCounters();
    notifyListeners();
  }

  Future<void> addStockItem({required String name, required double quantity, required String unit, required double maxQuantity}) async {
    _stockItems.add(StockItem(id: DateTime.now().millisecondsSinceEpoch.toString(), name: name, quantity: quantity, unit: unit, maxQuantity: maxQuantity, icon: Icons.inventory_2_outlined));
    await _saveStocks();
    notifyListeners();
  }

  Future<void> addProductItem({required String name, required double price, required String category}) async {
    _products.add(ProductItem(id: DateTime.now().millisecondsSinceEpoch.toString(), name: name, price: price, icon: category == 'Sabun' ? Icons.local_laundry_service : category == 'Snack' ? Icons.fastfood_outlined : Icons.local_cafe_outlined, category: category));
    await _saveProducts();
    notifyListeners();
  }

  Future<void> updateStock(String id, double quantity) async {
    final i = _stockItems.indexWhere((s) => s.id == id);
    if (i != -1) {
      _stockItems[i].quantity = quantity;
      await _saveStocks();
      notifyListeners();
    }
  }

  Future<void> updateUtility(String id, double current) async {
    final i = _utilities.indexWhere((u) => u.id == id);
    if (i != -1) {
      _utilities[i].current = current;
      await _saveUtilities();
      notifyListeners();
    }
  }

  // ── FIX & ADDED NEW METHODS FOR STOCK PAGE (Final) ─────────────────────────

  Future<void> editStockDetail({required String id, required String name, required String unit, required double maxQuantity}) async {
    final index = _stockItems.indexWhere((s) => s.id == id);
    if (index != -1) {
      final oldItem = _stockItems[index];
      // Create new StockItem object because fields (name, unit, maxQty) are final
      _stockItems[index] = StockItem(
        id: oldItem.id,
        name: name,
        quantity: oldItem.quantity, // Keep current quantity
        unit: unit,
        maxQuantity: maxQuantity,
        icon: oldItem.icon, // Keep old icon
      );
      await _saveStocks();
      notifyListeners();
    }
  }

  Future<void> removeStockItem(String id) async {
    _stockItems.removeWhere((item) => item.id == id);
    await _saveStocks();
    notifyListeners();
  }

  // ── FIX & ADDED HYBRID LOGIC FOR GAS (Final) ───────────────────────────────
  
  /// This function automates the alur logic: Gudang -> Mesin.
  /// Deducts 1 Gas tabung from Stock gudang, and resets Utility Gas monitor to Full.
  Future<bool> installGasFromStock() async {
    // 1. Find the Gas item in STOCK (case-insensitive name check)
    final stockIdx = _stockItems.indexWhere((s) => s.name.toLowerCase().contains('gas'));
    
    // Safety check: Item doesn't exist or stock is 0
    if (stockIdx == -1 || _stockItems[stockIdx].quantity < 1) {
      return false; // Failure: Not enough stock to install
    }

    // 2. DEDUCT 1 from Stock (gudang) quantity
    _stockItems[stockIdx].quantity -= 1;
    await _saveStocks(); // Save stock box

    // 3. UPDATE and RESET the Utility monitor (indikator depan)
    final utilIdx = _utilities.indexWhere((u) => u.id == 'gas');
    if (utilIdx != -1) {
      // Reset current utility level to max (assume new tabung is full)
      _utilities[utilIdx].current = _utilities[utilIdx].max; 
      await _saveUtilities(); // Save utilities box
    }
    
    notifyListeners();
    return true; 
  }

  // ── FITUR BARU: HAPUS ORDERAN DARI HOME ─────────────────────────────────────
  Future<void> deleteCustomerOrder(String orderId, int indexInList) async {
    if (indexInList < 0 || indexInList >= _orders.length) return;
    
    final order = _orders[indexInList];
    
    // 1. Kembalikan stok produk toko yang sempat berkurang
    for (final item in order.shopItems) {
      final itemName = item['name'] as String;
      final stockIdx = _stockItems.indexWhere((s) => s.name.toLowerCase() == itemName.toLowerCase());
      if (stockIdx != -1) {
        _stockItems[stockIdx].quantity += (item['qty'] as num).toDouble();
      }
    }
    await _saveStocks();

    // 2. Kurangi counter jenis orderan hari ini
    // Kita cek isi service-nya apakah ada unsur dropout
    bool containsDropout = order.services.any((s) => 
      (s['details'] as String? ?? '').toLowerCase().contains('drop out')
    );
    
    if (containsDropout) {
      if (_dropoutCount > 0) _dropoutCount--;
    } else {
      if (_ditempatCount > 0) _ditempatCount--;
    }
    await _saveCounters();

    // 3. Kurangi Kas Toko / Total Balance sesuai harga orderan
    _totalBalance -= order.totalPrice;
    await _saveBalance();

    // 4. Hapus data transaksi terkait di list transaksi harian
    // Format id transaksi lo pas bikin order itu sama dengan order.id (millisecondsSinceEpoch)
    _transactions.removeWhere((t) => t.id == order.id);
    await _saveTransactions();

    // 5. Hapus orderan dari list utama & Box Hive
    _orders.removeAt(indexInList);
    await _saveOrders();

    // Trigger UI biar refresh otomatis
    notifyListeners();
  }

  // ── FITUR BARU: HAPUS TRANSAKSI KAS ─────────────────────────────────────────
  Future<void> deleteTransaction(String id) async {
    final index = _transactions.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final tx = _transactions[index];

    // Kembalikan saldo kas seperti sebelum transaksi ini terjadi
    if (tx.isIncome) {
      _totalBalance -= tx.amount; // Kalau uang masuk dihapus, saldo berkurang
    } else {
      _totalBalance += tx.amount; // Kalau uang keluar (pengeluaran) dihapus, saldo balik (bertambah)
    }

    // Hapus dari list dan simpan
    _transactions.removeAt(index);
    await _saveBalance();
    await _saveTransactions();
    
    notifyListeners();
  }
}