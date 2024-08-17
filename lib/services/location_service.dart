import 'dart:async';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' hide ServiceStatus;
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_snack_bar.dart';

class LocationService {
  const LocationService._();

  static const _permission = Permission.locationWhenInUse;

  static Future<bool> isGpsEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  static Future<bool> openLocationSettings() async {
    return await Geolocator.openLocationSettings();
  }

  static Future<bool> hasPermanentlyDeniedLocation() async {
    return await _permission.status.isPermanentlyDenied;
  }

  static Future<bool> hasLocationAccess() async {
    final gpsEnabled = await isGpsEnabled();
    if (!gpsEnabled) return false;

    return await _permission.status.isGranted;
  }

  static StreamSubscription<ServiceStatus>? _serviceSubscription;

  static StreamSubscription<ServiceStatus>? get serviceSubscription =>
      _serviceSubscription;

  static StreamSubscription<Position>? _locationSubscription;

  static void listenToServiceChanges({
    VoidCallback? onServiceEnabled,
    VoidCallback? onServiceDisabled,
  }) async {
    final serviceStream = Geolocator.getServiceStatusStream();

    _serviceSubscription = serviceStream.listen((status) {
      switch (status) {
        case ServiceStatus.enabled:
          onServiceEnabled?.call();
          break;
        case ServiceStatus.disabled:
          onServiceDisabled?.call();
          break;
      }
    });
  }

  static void listenToLocationChanges({
    required int distanceFilter,
    void Function(void)? onResponse,
  }) async {
    final locationStream = Geolocator.getPositionStream(
      locationSettings: LocationSettings(distanceFilter: distanceFilter),
    );

    _locationSubscription?.cancel();
    _locationSubscription = locationStream.listen((currentLocation) async {
      final res = await AuthRepository.instance.updateCoordinates(
        latitude: currentLocation.latitude,
        longitude: currentLocation.longitude,
      );

      onResponse?.call(res);
    });
  }

  static void dispose() {
    _locationSubscription?.cancel();
    _serviceSubscription?.cancel();
  }

  static Future<bool> requestPermission({bool? locationStrict}) async {
    // final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
    // if (!isServiceEnabled) return false;

    return await handlePermission(_permission, locationStrict: locationStrict);
  }

  static Future<Position> _getCurrentLocation() async {
    try {
      return await Geolocator.getCurrentPosition(
        timeLimit: const Duration(seconds: 5),
      );
    } catch (_) {}

    await Future.delayed(const Duration(seconds: 1));

    try {
      return await Geolocator.getCurrentPosition();
    } catch (_) {
      showErrorSnackBar(
        'unable to get your current location!',
      );
      rethrow;
    }
  }

  static Future<bool> updateCurrentLocationCompleteHandler(
      {bool? locationStrict}) async {
    final isLocationPermissionGranted =
        await LocationService.hasLocationAccess();
    if (!isLocationPermissionGranted) {
      final isGpsEnabled = await LocationService.isGpsEnabled();
      if (!isGpsEnabled) {
        await LocationService.openLocationSettings();
      } else {
        final hasLocationPermission = await LocationService.requestPermission(
            locationStrict: locationStrict);

        if (!hasLocationPermission) {
          // showErrorSnackBar(
          //   Constants.locationRejectMessage,
          // );
          return false;
        }
      }
    }
    return true;
  }

  static Future<void> updateCurrentLocation(
      {ValueChanged<Position>? updateLocation, bool? locationStrict}) async {
    final data = await updateCurrentLocationCompleteHandler(
        locationStrict: locationStrict);
    if (data == false && locationStrict == true) {
      Globals.locationStrict = true;
      Globals.editProductLocationCallBack = () async {
        final data = await updateCurrentLocationCompleteHandler(
            locationStrict: locationStrict);
        final currLocationData = await _getCurrentLocation();
        if (data == true) {
          Globals.locationStrict = false;
        }

        await AuthRepository.instance.updateCoordinates(
          latitude: currLocationData.latitude,
          longitude: currLocationData.longitude,
        );

        updateLocation?.call(currLocationData);
      };
      return;
    } else if (data == false && locationStrict != true) {
      return;
    }
    final currLocationData = await _getCurrentLocation();

    await AuthRepository.instance.updateCoordinates(
      latitude: currLocationData.latitude,
      longitude: currLocationData.longitude,
    );

    updateLocation?.call(currLocationData);
  }
}
