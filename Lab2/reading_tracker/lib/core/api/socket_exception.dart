import 'socket_exception_stub.dart'
    if (dart.library.io) 'socket_exception_io.dart'
    as platform;

bool isSocketException(Object error) {
  return platform.isSocketException(error);
}
