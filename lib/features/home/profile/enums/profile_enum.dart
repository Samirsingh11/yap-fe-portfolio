enum ProductTypeEnum {
  microTransaction,
  planTransaction,
  coinTransaction;

  static ProductTypeEnum fromName(String name) {
    switch (name) {
      case 'micro_transaction':
        return ProductTypeEnum.microTransaction;
      case 'plan_transaction':
        return ProductTypeEnum.planTransaction;
      case 'coin_transaction':
        return ProductTypeEnum.coinTransaction;
      default:
        throw ArgumentError('Invalid ProductTypeEnum value: $name');
    }
  }

  String toJson() {
    switch (this) {
      case ProductTypeEnum.microTransaction:
        return 'micro_transaction';
      case ProductTypeEnum.planTransaction:
        return 'plan_transaction';
      case ProductTypeEnum.coinTransaction:
        return 'coin_transaction';
    }
  }
}

enum ProductMainFeaturesEnum {
  coins,
  reveal,
  hint,
  dCoins,
  anonMode,
  sendAQ,
  sendAD,
  unlockPolls,
  premium,
  rewind;

  static ProductMainFeaturesEnum fromName(String name) {
    switch (name) {
      case 'coins':
        return ProductMainFeaturesEnum.coins;
      case 'reveal':
        return ProductMainFeaturesEnum.reveal;
      case 'hint':
        return ProductMainFeaturesEnum.hint;
      case 'd_coins':
        return ProductMainFeaturesEnum.dCoins;
      case 'anon_mode':
        return ProductMainFeaturesEnum.anonMode;
      case 'send_a_q':
        return ProductMainFeaturesEnum.sendAQ;
      case 'send_a_d':
        return ProductMainFeaturesEnum.sendAD;
      case 'unlock_polls':
        return ProductMainFeaturesEnum.unlockPolls;
      case 'premium':
        return ProductMainFeaturesEnum.premium;
      case 'rewind':
        return ProductMainFeaturesEnum.rewind;
      default:
        throw ArgumentError('Invalid ProductMainFeaturesEnum value: $name');
    }
  }

  String toJson() {
    switch (this) {
      case ProductMainFeaturesEnum.coins:
        return 'coins';
      case ProductMainFeaturesEnum.rewind:
        return 'rewind';
      case ProductMainFeaturesEnum.reveal:
        return 'reveal';
      case ProductMainFeaturesEnum.hint:
        return 'hint';
      case ProductMainFeaturesEnum.dCoins:
        return 'd_coins';
      case ProductMainFeaturesEnum.anonMode:
        return 'anon_mode';
      case ProductMainFeaturesEnum.sendAQ:
        return 'send_a_q';
      case ProductMainFeaturesEnum.sendAD:
        return 'send_a_d';
      case ProductMainFeaturesEnum.unlockPolls:
        return 'unlock_polls';
      case ProductMainFeaturesEnum.premium:
        return 'premium';
    }
  }
}
