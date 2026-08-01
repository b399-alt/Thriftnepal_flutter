import 'package:hive/hive.dart';
import '../../../core/constants/hive_constants.dart';
import 'item_model.dart';

class RecentlyViewedModel {
  final ItemModel item;
  final DateTime viewedAt;

  RecentlyViewedModel({required this.item, required this.viewedAt});
}

class RecentlyViewedModelAdapter extends TypeAdapter<RecentlyViewedModel> {
  @override
  final int typeId = HiveConstants.recentlyViewedModelTypeId;

  @override
  RecentlyViewedModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RecentlyViewedModel(
      item: fields[0] as ItemModel,
      viewedAt: fields[1] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, RecentlyViewedModel obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.item)
      ..writeByte(1)
      ..write(obj.viewedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecentlyViewedModelAdapter && runtimeType == other.runtimeType && typeId == other.typeId;
}
