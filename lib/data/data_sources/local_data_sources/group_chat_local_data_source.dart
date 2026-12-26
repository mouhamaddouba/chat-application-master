import 'package:chat_application/data/tables/groups/group_table.dart';
import 'package:hive/hive.dart';
import '../../../main.dart';
import '../../core/unathorised_exception.dart';
import '../../tables/groups/group_table.dart';

abstract class GroupChatLocalDataSource {
  Future<GroupTable?> getGroupData({required String groupId});
  Future<bool> saveGroupData({required GroupTable group});
  Future<List<GroupTable>> getAllGroupsData();
  Future<bool> saveAllGroupsData({required List<GroupTable> groups});
  Future<int> getGroupCount();
}

class GroupChatLocalDataSourceImpl extends GroupChatLocalDataSource {
  // ignore: prefer_typing_uninitialized_variables
  var groupBox;
  @override
  Future<GroupTable?> getGroupData({required String groupId}) async {
    try {
      groupBox = await Hive.openBox('groupBox');
      if (groupBox.isNotEmpty) {
        final group = await groupBox.get(groupId);
        logger.i('Get Group Data Successfully from Local');
        return group;
      } else {
        logger.w('There is no Group Data in Local');
        return null;
      }
    } catch (e) {
      logger.e('Get Group Data Failure from Local');
      throw GetGroupDataException();
    }
  }

  @override
  Future<bool> saveGroupData({required GroupTable group}) async {
    try {
      groupBox = await Hive.openBox('groupBox');
      await groupBox.put(group.sId, group);
      logger.i('Save Group Data Successfully in Local');
      return true;
    } catch (e) {
      logger.e('Save Group Data Failure in Local');
      throw SaveGroupDataException();
    }
  }

  @override
  Future<List<GroupTable>> getAllGroupsData() async {
    try {
      groupBox = await Hive.openBox('groupBox');
      if (groupBox.isNotEmpty) {
        final groupData = groupBox.values.toList().cast<GroupTable>();
        logger.i('Get All Groups Data Successfully from Local');
        return groupData;
      } else {
        logger.w('There is no Group Data in Local');
        return [];
      }
    } catch (e) {
      logger.e('Get All Groups Data Failure from Local');
      throw GetAllGroupsDataException();
    }
  }

  @override
  Future<bool> saveAllGroupsData({required List<GroupTable> groups}) async {
    try {
      groupBox = await Hive.openBox('groupBox');
      for (int i = 0; i < groups.length; i++) {
        groupBox.put(groups[i].sId, groups[i]);
      }
      logger.i('Save All Group Data Successfully in Local');
      return true;
    } catch (e) {
      logger.e('Save All Group Data Failure in Local');
      throw SaveAllGroupsDataException();
    }
  }

  @override
  Future<int> getGroupCount() async {
    groupBox = await Hive.openBox('groupBox');
    return groupBox.length;
  }
}
