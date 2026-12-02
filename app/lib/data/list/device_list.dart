import 'package:app/data/model/device_model.dart';

final List<DeviceModel> dummyDeviceList = [
  const DeviceModel(
    idDevice: 'DEV-001',
    userId: 'USR-01',
    nameDevice: 'Ceiling Lamp',
    roomId: 1, // All (Universal)
    catId: 1, // Light
    value: null,
    isOn: 1,
  ),
  const DeviceModel(
    idDevice: 'DEV-002',
    userId: 'USR-01',
    nameDevice: 'Smart AC',
    roomId: 2, // Living room
    catId: 3, // AC
    value: 23,
    isOn: 1,
  ),
  const DeviceModel(
    idDevice: 'DEV-003',
    userId: 'USR-01',
    nameDevice: 'Standing Fan',
    roomId: 2, // Living room
    catId: 2, // Fan
    value: null,
    isOn: 0,
  ),
  const DeviceModel(
    idDevice: 'DEV-004',
    userId: 'USR-01',
    nameDevice: 'Temp & Humidity',
    roomId: 3, // Bedroom
    catId: 6, // Sensor
    value: 26.5,
    isOn: 1,
  ),
  const DeviceModel(
    idDevice: 'DEV-005',
    userId: 'USR-01',
    nameDevice: 'Front CCTV',
    roomId: 8, // Front yard
    catId: 4, // Camera
    value: null,
    isOn: 1,
  ),
  const DeviceModel(
    idDevice: 'DEV-006',
    userId: 'USR-01',
    nameDevice: 'Smart Plug TV',
    roomId: 2, // Living room
    catId: 5, // Plug
    value: 120,
    isOn: 0,
  ),
];