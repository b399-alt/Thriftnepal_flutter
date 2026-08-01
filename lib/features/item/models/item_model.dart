import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import '../../../core/constants/hive_constants.dart';

class ItemModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final String category;
  final String condition;
  final String? size;
  final double price;
  final String? imageUrl;
  final String sellerId;
  final String sellerName;
  final String status;
  final DateTime? createdAt;

  const ItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.condition,
    this.size,
    required this.price,
    this.imageUrl,
    required this.sellerId,
    required this.sellerName,
    required this.status,
    this.createdAt,
  });

  bool get isAvailable => status == 'available';

  bool isOwnedBy(String userId) => sellerId == userId;

  /// Mirrors the backend's GET /items filtering, used to apply the same
  /// filters client-side against cached data when offline.
  bool matchesFilters({String? category, String? condition, String? status, String? query}) {
    if (category != null && category.isNotEmpty && this.category != category) return false;
    if (condition != null && condition.isNotEmpty && this.condition != condition) return false;
    if (status != null && status.isNotEmpty && this.status != status) return false;
    if (query != null && query.isNotEmpty) {
      final q = query.toLowerCase();
      if (!title.toLowerCase().contains(q) && !description.toLowerCase().contains(q)) return false;
    }
    return true;
  }

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    final seller = json['seller'];
    String sellerId = '';
    String sellerName = 'Unknown seller';
    if (seller is Map<String, dynamic>) {
      sellerId = seller['_id'] as String? ?? '';
      sellerName = seller['name'] as String? ?? 'Unknown seller';
    } else if (seller is String) {
      sellerId = seller;
    }

    return ItemModel(
      id: json['_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      condition: json['condition'] as String? ?? 'good',
      size: json['size'] as String?,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String?,
      sellerId: sellerId,
      sellerName: sellerName,
      status: json['status'] as String? ?? 'available',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) : null,
    );
  }

  static Map<String, dynamic> toCreateJson({
    required String title,
    required String description,
    required String category,
    String? condition,
    String? size,
    required double price,
    String? imageUrl,
  }) {
    final map = <String, dynamic>{
      'title': title,
      'description': description,
      'category': category,
      'price': price,
    };
    if (condition != null) map['condition'] = condition;
    if (size != null && size.isNotEmpty) map['size'] = size;
    if (imageUrl != null && imageUrl.isNotEmpty) map['imageUrl'] = imageUrl;
    return map;
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        condition,
        size,
        price,
        imageUrl,
        sellerId,
        sellerName,
        status,
        createdAt,
      ];
}

class ItemModelAdapter extends TypeAdapter<ItemModel> {
  @override
  final int typeId = HiveConstants.itemModelTypeId;

  @override
  ItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ItemModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      category: fields[3] as String,
      condition: fields[4] as String,
      size: fields[5] as String?,
      price: (fields[6] as num).toDouble(),
      imageUrl: fields[7] as String?,
      sellerId: fields[8] as String,
      sellerName: fields[9] as String,
      status: fields[10] as String,
      createdAt: fields[11] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, ItemModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.condition)
      ..writeByte(5)
      ..write(obj.size)
      ..writeByte(6)
      ..write(obj.price)
      ..writeByte(7)
      ..write(obj.imageUrl)
      ..writeByte(8)
      ..write(obj.sellerId)
      ..writeByte(9)
      ..write(obj.sellerName)
      ..writeByte(10)
      ..write(obj.status)
      ..writeByte(11)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ItemModelAdapter && runtimeType == other.runtimeType && typeId == other.typeId;
}

const List<String> kItemCategories = [
  'clothing',
  'shoes',
  'accessories',
  'electronics',
  'furniture',
  'books',
  'other',
];

const List<String> kItemConditions = ['new', 'like-new', 'good', 'fair'];
