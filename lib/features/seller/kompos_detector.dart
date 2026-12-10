// Pintu masuk tunggal untuk detektor kompos.
//
// tflite_flutter memakai dart:ffi, yang tidak ada di web. Jadi:
// - HP/desktop (ada ffi) -> kompos_detector_io.dart (model sungguhan)
// - web                  -> kompos_detector_stub.dart (selalu "lolos")
export 'kompos_check.dart';
export 'kompos_detector_stub.dart'
    if (dart.library.ffi) 'kompos_detector_io.dart';
