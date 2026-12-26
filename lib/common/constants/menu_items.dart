import 'package:chat_application/domain/entities/menu_item.dart';
import 'package:material_ui/material_ui.dart';

class MenuItems {
  MenuItems._();
  static List<MenuItem> items = [
    MenuItem(id: 1, text: 'Group Info', icon: Icons.info_outline),
    MenuItem(id: 2, text: 'Archived Discussion', icon: Icons.archive),
    MenuItem(id: 3, text: 'Start a call', icon: Icons.phone),
  ];
}
