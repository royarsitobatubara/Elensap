import 'package:app/core/app_image.dart';
import 'package:app/data/model/room_model.dart';

final List<RoomModel> roomList = <RoomModel>[
  RoomModel(idRoom: 1, nameRoom: 'All', iconRoom: AppImage.all),
  RoomModel(idRoom: 2, nameRoom: 'Living room', iconRoom: AppImage.livingRoom),
  RoomModel(idRoom: 3, nameRoom: 'Bedroom', iconRoom: AppImage.bedRoom),
  RoomModel(idRoom: 4, nameRoom: 'Dining room', iconRoom: AppImage.diningRoom),
  RoomModel(idRoom: 5, nameRoom: 'Bathroom', iconRoom: AppImage.bathRoom),
  RoomModel(idRoom: 6, nameRoom: 'Garage', iconRoom: AppImage.garage),
  RoomModel(idRoom: 7, nameRoom: 'Kitchen', iconRoom: AppImage.kitchen),
  RoomModel(idRoom: 8, nameRoom: 'Front yard', iconRoom: AppImage.frontYard),
  RoomModel(idRoom: 9, nameRoom: 'Back yard', iconRoom: AppImage.backYard),
];