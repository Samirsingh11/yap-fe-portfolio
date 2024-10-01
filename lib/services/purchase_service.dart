import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/model/inventory.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/settings/models/transaction_model.dart';
import 'package:yap/services/models/payment_create.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_snack_bar.dart';

class PurchaseService {
  PurchaseService._();

  static final PurchaseService _instance = PurchaseService._();

  static PurchaseService get instance => _instance;

  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  List<ProductDetails> _products = [];
  Map<String, ProductDetails> productMap = {};
  Map<ProductMainFeaturesEnum, Inventory> alreadyBoughtProducts = {};

  List<ProductDetails> get products => _products;

  Map<String, ProductMainFeaturesEnum> appleToProductMainFeatureMap = {};

  int loadingStates = 0;

  late InventoryBloc purchaseBloc;

  void setPurchaseBloc(InventoryBloc bloc) {
    purchaseBloc = bloc;
  }

  Future<void> initialize() async {
    final Stream<List<PurchaseDetails>> purchaseUpdated =
        _inAppPurchase.purchaseStream;
    _subscription =
        purchaseUpdated.listen(_listenToPurchaseUpdated, onDone: () {
      _subscription?.cancel();
    }, onError: (error) {
      handleError(error);
    });
  }

  Future<void> fetchProducts(Set<String> productIds,
      Map<String, ProductMainFeaturesEnum> features) async {
    appleToProductMainFeatureMap = features;
    if (await _inAppPurchase.isAvailable()) {
      final ProductDetailsResponse response =
          await _inAppPurchase.queryProductDetails(productIds);

      if (response.notFoundIDs.isNotEmpty) {}

      _products = response.productDetails;
      for (final product in response.productDetails) {
        productMap[product.id] = product;
      }
    } else {
      showErrorSnackBar('Store is not available');
    }
  }

  Future<void> buyProduct(
      ProductDetails product, ProductMainFeaturesEnum feature) async {
    purchaseBloc.add(InventoryEventLoading(toLoad: [feature]));
    final PurchaseParam purchaseParam = PurchaseParam(productDetails: product);
    try {
      if (loadingStates <= 0) {
        Globals.mixpannel?.track('buy product action', properties: {
          'inbox_top_share_btn': false,
          'product_id': product.id,
          'product_title': product.title,
          'status': 'initiate'
        });
        if (Constants.trackFacebookLoginSignupEvents) {
          Globals.facebookAppEventsClient?.logEvent(
            name: 'buy_initiate_event',
          );
        }
        await _inAppPurchase.buyConsumable(purchaseParam: purchaseParam);
        loadingStates += 1;
      }
    } catch (e) {
      loadingStates -= 1;
      purchaseBloc.add(InventoryEventInit());
      showErrorSnackBar('Error making purchase! please try again in sometime');
    }
  }

  Future<void> restorePurchases() async {
    // await _inAppPurchase.restorePurchases();
  }

  void _listenToPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) {
    bool valid = false;
    purchaseDetailsList.forEach((PurchaseDetails purchaseDetails) async {
      if (purchaseDetails.status == PurchaseStatus.purchased) {
        valid = await _verifyPurchase(purchaseDetails);
        if (purchaseDetails.pendingCompletePurchase && valid) {
          await _inAppPurchase.completePurchase(purchaseDetails);
          Globals.mixpannel?.track('buy product action', properties: {
            'inbox_top_share_btn': false,
            'product_id': purchaseDetails.productID,
            'product_title': null,
            'status': purchaseDetails.status.toString()
          });
          if (Constants.trackFacebookLoginSignupEvents) {
            Globals.facebookAppEventsClient?.logEvent(
              name: 'buy_${purchaseDetails.status.toString()}_event',
            );
          }
        }
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          showErrorSnackBar('Payment failed!');
        }
        if (purchaseDetails.pendingCompletePurchase) {
          if (loadingStates > 0) {
            loadingStates -= 1;
            purchaseBloc.add(InventoryEventInit());
          }
          await _inAppPurchase.completePurchase(purchaseDetails);
          Globals.mixpannel?.track('buy product action', properties: {
            'inbox_top_share_btn': false,
            'product_id': purchaseDetails.productID,
            'product_title': null,
            'status': purchaseDetails.status.toString()
          });
          if (Constants.trackFacebookLoginSignupEvents) {
            Globals.facebookAppEventsClient?.logEvent(
              name: 'buy_${purchaseDetails.status.toString()}_event',
            );
          }
        }
      }
      // if (purchaseDetails.status == PurchaseStatus.pending) {
      //   // showErrorSnackBar('we are processing the pending payment!');
      // } else {
      //   if (purchaseDetails.status == PurchaseStatus.error) {
      //     showErrorSnackBar('Payment failed!');
      //   } else if (purchaseDetails.status == PurchaseStatus.purchased ||
      //       purchaseDetails.status == PurchaseStatus.restored) {
      //     valid = await _verifyPurchase(purchaseDetails);
      //     if (purchaseDetails.pendingCompletePurchase && valid) {
      //       await _inAppPurchase.completePurchase(purchaseDetails);
      //     }
      //   } else {
      //     if (purchaseDetails.pendingCompletePurchase) {
      //       await _inAppPurchase.completePurchase(purchaseDetails);
      //     }
      //   }
      // }
    });
  }

  Future<bool> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    try {
      if (appleToProductMainFeatureMap[purchaseDetails.productID] != null) {
        purchaseBloc.add(InventoryEventLoading(toLoad: [
          appleToProductMainFeatureMap[purchaseDetails.productID]!
        ]));
      } else {
        purchaseBloc.add(InventoryEventLoading(toLoad: []));
      }
      final response = await PurchaseRepository.instance.verifyIap({
        'serverVerificationData':
            purchaseDetails.verificationData.serverVerificationData,
        'purchase_id': purchaseDetails.purchaseID
      });

      loadingStates -= 1;

      if (response.success && response.features != null) {
        purchaseBloc.add(InventoryEventInit());
      } else {
        if (response.message != null) {
          showErrorSnackBar(response.message ?? Constants.errorMessage);
        }
        purchaseBloc.add(InventoryEventInit());
      }
      return true;
    } catch (e) {
      loadingStates -= 1;
      purchaseBloc.add(InventoryEventInit());
      return false;
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}

class PurchaseRepository with BaseRepository {
  const PurchaseRepository._();

  static const instance = PurchaseRepository._();

  Future<PaymentCreateApple> verifyIap(dynamic purchaseDetails) async {
    try {
      final response = await dio.post('/transactions/iap',
          data: {'purchase_details': purchaseDetails});

      return PaymentCreateApple.fromJson(response.data);
    } catch (e, s) {
      handleError(e, stackTrace: s);
      rethrow;
    }
  }

  Future<List<TransactionRecipt>> getTransactionHistory() async {
    try {
      final response = await dio.post('/transactions/history');

      return (response.data as List)
          .map((r) => TransactionRecipt.fromJson(r))
          .toList();
    } catch (e, s) {
      handleError(e, stackTrace: s);
      rethrow;
    }
  }
}
