///Authentication Exception
class UnauthorisedException implements Exception {}

class EmailOrPasswordException implements Exception {}

///App Exceptions
class SaveLanguageException implements Exception {}

class GetLanguageException implements Exception {}

///User Exception
class SaveUserDataException implements Exception {}

class GetUserDataException implements Exception {}

class DeleteUserDataException implements Exception {}

class SaveTokenException implements Exception {}

class GetTokenException implements Exception {}

class DeleteTokenException implements Exception {}

///UserInfo Exception

class SaveUserInfoException implements Exception {}

class UpdateUserInfoException implements Exception {}

class GetUserInfoException implements Exception {}

class DeleteUserInfoException implements Exception {}

///Group Exception
class SaveGroupDataException implements Exception {}

class GetGroupDataException implements Exception {}

class SaveAllGroupsDataException implements Exception {}

class GetAllGroupsDataException implements Exception {}

class GetGroupsCountException implements Exception {}

///PersonalChats Exception

class DeletePersonalChatException implements Exception {}

class SavePersonalChatException implements Exception {}

class GetPersonalChatException implements Exception {}

class DeleteAllPersonalChatsException implements Exception {}

class SaveAllPersonalChatsException implements Exception {}

class GetAllPersonalChatsException implements Exception {}

class GetPersonalCountException implements Exception {}

///SenderChats Exception
class SaveSenderChatException implements Exception {}

class DeleteSenderChatException implements Exception {}

class GetSenderChatException implements Exception {}

///ReplayChats Exception
class SaveReplyChatException implements Exception {}

class DeleteReplyChatException implements Exception {}

class GetReplyChatException implements Exception {}

class SaveAllReplyChatException implements Exception {}

class DeleteAllReplyChatException implements Exception {}

class GetAllReplyChatException implements Exception {}

///MessagesChats Exception
class SaveMessageChatException implements Exception {}

class DeleteMessageChatException implements Exception {}

class GetMessageChatException implements Exception {}

class SaveAllMessagesChatException implements Exception {}

class DeleteAllMessagesChatException implements Exception {}

class GetAllMessagesChatException implements Exception {}

class GetMessagesCountException implements Exception {}

class GetMessagesForSpecificChatException implements Exception {}

class SaveNewEditDiscussionException implements Exception {}

class EditMessagesChatException implements Exception {}

class RemoveAddLikeForDiscussionException implements Exception {}

class SaveAddLikeForDiscussionException implements Exception {}

class SaveNewDiscussionStatusException implements Exception {}

class SaveNewReplyException implements Exception {}

///Socket Exceptions

class NewConnectionSocketException implements Exception {}

class CloseConnectionSocketException implements Exception {}

class NewMessageSocketException implements Exception {}

class ChangeMessageStatusSocketException implements Exception {}

class EditDiscussionSocketException implements Exception {}

class LikeMessageSocketException implements Exception {}

class FetchOldEventSocketException implements Exception {}

class NewReplaySocketException implements Exception {}

class RemoveNewNotificationsSocketException implements Exception {}

class ShareDiscussionSocketException implements Exception {}

class UpdateGroupSocketException implements Exception {}

class CreateNewGroupException implements Exception {}

class UploadFileException implements Exception {}

class GetOfflineSocketEventsException implements Exception {}

/// offline event
class SaveOfflineEventsException implements Exception {}

class DeleteOfflineEventsException implements Exception {}

class GetOfflineEventsCountException implements Exception {}
