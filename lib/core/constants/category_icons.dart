import 'package:budgetti/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

enum CategoryIconGroupId {
  common,
  foodDrink,
  transport,
  shopping,
  entertainment,
  healthPersonal,
  homeUtilities,
  workFinance,
  travel,
}

class CategoryIconGroup {
  final CategoryIconGroupId id;
  final List<IconData> icons;

  const CategoryIconGroup(this.id, this.icons);

  /// The group's header, in the app's language.
  String label(AppLocalizations l10n) => switch (id) {
        CategoryIconGroupId.common => l10n.setIconGroupCommon,
        CategoryIconGroupId.foodDrink => l10n.setIconGroupFoodDrink,
        CategoryIconGroupId.transport => l10n.setIconGroupTransport,
        CategoryIconGroupId.shopping => l10n.setIconGroupShopping,
        CategoryIconGroupId.entertainment => l10n.setIconGroupEntertainment,
        CategoryIconGroupId.healthPersonal => l10n.setIconGroupHealthPersonal,
        CategoryIconGroupId.homeUtilities => l10n.setIconGroupHomeUtilities,
        CategoryIconGroupId.workFinance => l10n.setIconGroupWorkFinance,
        CategoryIconGroupId.travel => l10n.setIconGroupTravel,
      };
}

const List<CategoryIconGroup> categoryIconGroups = [
  CategoryIconGroup(CategoryIconGroupId.common, [
    Icons.shopping_bag,
    Icons.fastfood,
    Icons.directions_car,
    Icons.home,
    Icons.local_hospital,
    Icons.sports_soccer,
    Icons.movie,
    Icons.school,
    Icons.flight,
    Icons.pets,
    Icons.work,
    Icons.wifi,
    Icons.phone,
    Icons.monetization_on,
    Icons.account_balance,
  ]),
  CategoryIconGroup(CategoryIconGroupId.foodDrink, [
    Icons.restaurant,
    Icons.coffee,
    Icons.local_bar,
    Icons.bakery_dining,
    Icons.icecream,
    Icons.lunch_dining,
    Icons.local_pizza,
    Icons.liquor,
    Icons.egg_alt,
    Icons.kitchen,
  ]),
  CategoryIconGroup(CategoryIconGroupId.transport, [
    Icons.commute,
    Icons.directions_bus,
    Icons.directions_subway,
    Icons.directions_bike,
    Icons.local_taxi,
    Icons.electric_car,
    Icons.moped,
    Icons.pedal_bike,
    Icons.anchor,
    Icons.rocket_launch,
  ]),
  CategoryIconGroup(CategoryIconGroupId.shopping, [
    Icons.shopping_cart,
    Icons.store,
    Icons.checkroom,
    Icons.local_mall,
    Icons.card_giftcard,
    Icons.wallet,
    Icons.point_of_sale,
    Icons.redeem,
    Icons.inventory_2,
    Icons.qr_code_2,
  ]),
  CategoryIconGroup(CategoryIconGroupId.entertainment, [
    Icons.celebration,
    Icons.theater_comedy,
    Icons.music_note,
    Icons.videogame_asset,
    Icons.casino,
    Icons.camera_alt,
    Icons.stadium,
    Icons.local_activity,
    Icons.brush,
    Icons.piano,
  ]),
  CategoryIconGroup(CategoryIconGroupId.healthPersonal, [
    Icons.fitness_center,
    Icons.spa,
    Icons.medication,
    Icons.psychology,
    Icons.self_improvement,
    Icons.blind,
    Icons.clean_hands,
    Icons.bed,
    Icons.soap,
    Icons.face,
  ]),
  CategoryIconGroup(CategoryIconGroupId.homeUtilities, [
    Icons.electric_bolt,
    Icons.water_drop,
    Icons.propane,
    Icons.ac_unit,
    Icons.construction,
    Icons.cleaning_services,
    Icons.plumbing,
    Icons.security,
    Icons.grass,
    Icons.deck,
  ]),
  CategoryIconGroup(CategoryIconGroupId.workFinance, [
    Icons.laptop,
    Icons.print,
    Icons.terminal,
    Icons.trending_up,
    Icons.trending_down,
    Icons.savings,
    Icons.price_check,
    Icons.attach_money,
    Icons.euro,
    Icons.credit_card,
  ]),
  CategoryIconGroup(CategoryIconGroupId.travel, [
    Icons.hotel,
    Icons.map,
    Icons.explore,
    Icons.luggage,
    Icons.beach_access,
    Icons.landscape,
    Icons.navigation,
    Icons.backpack,
    Icons.train,
    Icons.castle,
  ]),
];

/// Codepoints the icon picker actually offers.
///
/// A stored `iconCode` is trusted only if it is still on this menu. Legacy rows
/// carry codepoints from an older Material Icons build that now resolve to
/// unrelated glyphs — that is why "Shopping" was rendering as a boat — and
/// there is no way to tell a stale code from a deliberately chosen one except by
/// asking whether the picker could have produced it. This supersedes
/// `FinanceService._repairDefaultCategoryIcons`, which only ever covered ten
/// hardcoded names on ids shaped `${userId}_cat_<Name>`, so every user-created
/// category (UUID id) stayed broken.
///
/// Maps to the picker's own `const IconData` rather than rebuilding one from
/// the codepoint: `IconData(code)` is opaque to the icon tree-shaker, which
/// fails the release build outright.
final Map<int, IconData> _pickableIcons = {
  for (final group in categoryIconGroups)
    for (final icon in group.icons) icon.codePoint: icon,
};

/// Name fragment → glyph, first match wins, most specific first. Italian and
/// English both, because the user's own categories mix the two.
const List<(List<String>, IconData)> _keywordIcons = [
  (['grocer', 'spesa', 'supermerc', 'alimentar'], Icons.local_grocery_store),
  (
    ['eating', 'dining', 'restaur', 'ristor', 'pizz', 'food', 'cibo', 'bar', 'caff', 'coffee', 'sushi'],
    Icons.restaurant
  ),
  (
    ['fuel', 'carburant', 'benzin', 'diesel', 'gasol', 'distributor'],
    Icons.local_gas_station
  ),
  (
    ['transport', 'trasport', 'car', 'auto', 'train', 'treno', 'bus', 'taxi', 'metro', 'parch', 'parking'],
    Icons.directions_car
  ),
  (['shop', 'negoz', 'abbigl', 'cloth', 'vestit'], Icons.shopping_bag),
  (
    ['entertain', 'svago', 'movie', 'cinema', 'game', 'gioch', 'gioco', 'music', 'event', 'concert', 'teatro'],
    Icons.movie
  ),
  (
    ['health', 'salute', 'medic', 'pharma', 'farmac', 'doctor', 'dentist', 'ospedal'],
    Icons.local_hospital
  ),
  (
    ['bill', 'bollett', 'utenz', 'rent', 'affitt', 'mutuo', 'mortgage', 'insur', 'assicur', 'tax', 'tass'],
    Icons.receipt_long
  ),
  (['home', 'casa', 'house', 'furnit', 'mobil', 'arred'], Icons.home),
  (
    ['travel', 'viaggi', 'vacanz', 'vacation', 'hotel', 'flight', 'volo', 'aere'],
    Icons.flight
  ),
  (['pet', 'animal', 'cane', 'gatto'], Icons.pets),
  (['gym', 'sport', 'fitness', 'palestr'], Icons.fitness_center),
  (['school', 'scuola', 'educat', 'universit', 'cors', 'course', 'libr', 'book'], Icons.school),
  (['gift', 'regal', 'donaz', 'charit'], Icons.card_giftcard),
  (['subscri', 'abbonament', 'streaming', 'netflix', 'spotify'], Icons.subscriptions),
  (['phone', 'telefon', 'internet', 'wifi', 'mobile'], Icons.wifi),
  (['beauty', 'parrucchier', 'barber', 'estetic', 'cura'], Icons.content_cut),
  (['child', 'bambin', 'figli', 'kid', 'baby'], Icons.child_care),
  (['salar', 'stipend', 'paycheck', 'busta'], Icons.payments),
  (['freelance', 'consulen', 'partita'], Icons.laptop_mac),
  (['invest', 'dividend', 'interess', 'interest', 'azion'], Icons.trending_up),
  (['saving', 'risparmi'], Icons.savings),
  (['refund', 'rimbors'], Icons.undo),
  (['other', 'altro', 'misc', 'varie'], Icons.more_horiz),
];

/// Glyph for a category. Falls back to the name when the stored code cannot be
/// trusted, and to a neutral glyph when the name says nothing either — an
/// honest blank beats a confidently wrong boat.
IconData categoryIcon(String name, {int? iconCode, bool isIncome = false}) {
  final picked = iconCode == null ? null : _pickableIcons[iconCode];
  if (picked != null) return picked;
  final needle = name.toLowerCase();
  for (final (fragments, icon) in _keywordIcons) {
    for (final fragment in fragments) {
      if (needle.contains(fragment)) return icon;
    }
  }
  return isIncome ? Icons.payments : Icons.category_outlined;
}
