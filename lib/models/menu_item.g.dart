// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MenuItemAdapter extends TypeAdapter<MenuItem> {
  @override
  final int typeId = 1;

  @override
  MenuItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MenuItem(
      id: fields[0] as String,
      name: fields[1] as String,
      price: fields[2] as double,
      category: fields[3] as MenuCategory,
      isAvailable: fields[4] as bool,
      description: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, MenuItem obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.price)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.isAvailable)
      ..writeByte(5)
      ..write(obj.description);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MenuItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class MenuCategoryAdapter extends TypeAdapter<MenuCategory> {
  @override
  final int typeId = 0;

  @override
  MenuCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return MenuCategory.coffee;
      case 1:
        return MenuCategory.tea;
      case 2:
        return MenuCategory.hotChocolate;
      case 3:
        return MenuCategory.coldDrinks;
      case 4:
        return MenuCategory.alcohol;
      case 5:
        return MenuCategory.softDrinks;
      case 6:
        return MenuCategory.food;
      case 7:
        return MenuCategory.desserts;
      default:
        return MenuCategory.coffee;
    }
  }

  @override
  void write(BinaryWriter writer, MenuCategory obj) {
    switch (obj) {
      case MenuCategory.coffee:
        writer.writeByte(0);
        break;
      case MenuCategory.tea:
        writer.writeByte(1);
        break;
      case MenuCategory.hotChocolate:
        writer.writeByte(2);
        break;
      case MenuCategory.coldDrinks:
        writer.writeByte(3);
        break;
      case MenuCategory.alcohol:
        writer.writeByte(4);
        break;
      case MenuCategory.softDrinks:
        writer.writeByte(5);
        break;
      case MenuCategory.food:
        writer.writeByte(6);
        break;
      case MenuCategory.desserts:
        writer.writeByte(7);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MenuCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
