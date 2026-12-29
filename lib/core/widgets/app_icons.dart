import 'package:flutter/widgets.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// An icon in its two weights: [regular] for resting states and lists,
/// [filled] for selected states and tinted badges.
@immutable
class AppIcon {
  const AppIcon(this.regular, this.filled);

  final IconData regular;
  final IconData filled;
}

/// Every icon the app draws, by meaning. Screens never reference an icon
/// font directly, so the whole app keeps one visual language (Phosphor).
abstract final class AppIcons {
  // Navigation
  static const home = AppIcon(
    PhosphorIconsRegular.house,
    PhosphorIconsFill.house,
  );
  static const transactions = AppIcon(
    PhosphorIconsRegular.receipt,
    PhosphorIconsFill.receipt,
  );
  static const reports = AppIcon(
    PhosphorIconsRegular.chartDonut,
    PhosphorIconsFill.chartDonut,
  );
  static const more = AppIcon(
    PhosphorIconsRegular.squaresFour,
    PhosphorIconsFill.squaresFour,
  );
  static const IconData add = PhosphorIconsBold.plus;

  /// Home's accounts: switch to a grid, or to a scrolling row.
  static const IconData accountsGrid = PhosphorIconsRegular.gridFour;
  static const IconData accountsRow = PhosphorIconsRegular.slideshow;

  // Settings & states
  static const theme = AppIcon(
    PhosphorIconsRegular.circleHalf,
    PhosphorIconsFill.circleHalf,
  );
  static const IconData globe = PhosphorIconsRegular.globeHemisphereEast;
  static const IconData guide = PhosphorIconsRegular.signpost;
  static const IconData sortByUse = PhosphorIconsRegular.sortDescending;

  /// How a list of entries is ordered.
  static const IconData sort = PhosphorIconsRegular.arrowsDownUp;

  /// Opens the whole list behind a row of chips (Transfer's From and To).
  static const IconData seeAll = PhosphorIconsRegular.listBullets;

  /// A part of one entry split across categories.
  static const IconData splitPart = PhosphorIconsRegular.arrowsSplit;
  static const IconData undo = PhosphorIconsRegular.arrowCounterClockwise;
  static const toPay = AppIcon(
    PhosphorIconsRegular.handCoins,
    PhosphorIconsFill.handCoins,
  );

  /// A warranty on something bought.
  static const warranty = AppIcon(
    PhosphorIconsRegular.shieldCheck,
    PhosphorIconsFill.shieldCheck,
  );

  static const language = AppIcon(
    PhosphorIconsRegular.translate,
    PhosphorIconsFill.translate,
  );
  static const quickAdd = AppIcon(
    PhosphorIconsRegular.lightning,
    PhosphorIconsFill.lightning,
  );

  // Actions & chrome
  static const IconData chevronDown = PhosphorIconsBold.caretDown;
  static const IconData chevronRight = PhosphorIconsBold.caretRight;
  static const IconData back = PhosphorIconsBold.arrowLeft;
  static const IconData close = PhosphorIconsBold.x;
  static const IconData check = PhosphorIconsBold.check;
  static const IconData backspace = PhosphorIconsRegular.backspace;
  static const IconData dragHandle = PhosphorIconsBold.dotsSixVertical;
  static const IconData arrowRight = PhosphorIconsBold.arrowRight;
  static const IconData search = PhosphorIconsRegular.magnifyingGlass;
  static const IconData filter = PhosphorIconsRegular.faders;
  static const IconData calendar = PhosphorIconsRegular.calendarBlank;
  static const IconData clock = PhosphorIconsRegular.clock;
  static const IconData note = PhosphorIconsRegular.notePencil;
  static const IconData feedback = PhosphorIconsRegular.chatCircleText;
  static const IconData idea = PhosphorIconsRegular.lightbulb;
  static const IconData bug = PhosphorIconsRegular.bug;
  static const IconData chat = PhosphorIconsRegular.chatCircle;
  static const IconData signOut = PhosphorIconsRegular.signOut;
  static const IconData camera = PhosphorIconsRegular.camera;
  static const IconData gallery = PhosphorIconsRegular.images;
  static const IconData receipt = PhosphorIconsRegular.receipt;
  static const IconData edit = PhosphorIconsRegular.pencilSimple;
  static const IconData delete = PhosphorIconsRegular.trash;
  static const IconData duplicate = PhosphorIconsRegular.copy;
  static const IconData calculator = PhosphorIconsRegular.calculator;
  static const IconData calcPlus = PhosphorIconsBold.plus;
  static const IconData calcMinus = PhosphorIconsBold.minus;
  static const IconData calcTimes = PhosphorIconsBold.x;
  static const IconData calcDivide = PhosphorIconsBold.divide;
  static const IconData calcEquals = PhosphorIconsBold.equals;
  static const IconData calcPercent = PhosphorIconsBold.percent;
  static const IconData compactLists = PhosphorIconsFill.rows;
  static const IconData archive = PhosphorIconsRegular.archive;
  static const IconData restore = PhosphorIconsRegular.arrowCounterClockwise;
  static const IconData show = PhosphorIconsRegular.eye;
  static const IconData hide = PhosphorIconsRegular.eyeSlash;
  static const IconData plus = PhosphorIconsBold.plus;
  static const IconData tag = PhosphorIconsRegular.tag;
  static const IconData transfer = PhosphorIconsBold.arrowsLeftRight;
  static const accounts = AppIcon(
    PhosphorIconsRegular.wallet,
    PhosphorIconsFill.wallet,
  );
  static const people = AppIcon(
    PhosphorIconsRegular.users,
    PhosphorIconsFill.users,
  );
  static const budgets = AppIcon(
    PhosphorIconsRegular.target,
    PhosphorIconsFill.target,
  );
  static const recurring = AppIcon(
    PhosphorIconsRegular.arrowsClockwise,
    PhosphorIconsFill.arrowsClockwise,
  );
  static const reminder = AppIcon(
    PhosphorIconsRegular.bell,
    PhosphorIconsFill.bell,
  );
  static const monthStart = AppIcon(
    PhosphorIconsRegular.calendarDots,
    PhosphorIconsFill.calendarDots,
  );
  static const IconData overflow = PhosphorIconsBold.dotsThreeVertical;
  static const IconData share = PhosphorIconsRegular.export;
  static const IconData download = PhosphorIconsRegular.downloadSimple;
  static const IconData arrowUpRight = PhosphorIconsBold.arrowUpRight;

  /// Opens outside Kharcha (a store page).
  static const IconData external = PhosphorIconsRegular.arrowSquareOut;
  static const IconData arrowDownLeft = PhosphorIconsBold.arrowDownLeft;

  /// Home's quick actions: a loan given, money put into savings.
  static const IconData loan = PhosphorIconsFill.handshake;
  static const IconData invest = PhosphorIconsBold.trendUp;

  /// A debt let go (written off, or forgiven).
  static const IconData writeOff = PhosphorIconsBold.prohibit;

  /// More: tell a friend, rate on Google Play.
  static const IconData shareApp = PhosphorIconsRegular.shareNetwork;
  static const IconData star = PhosphorIconsRegular.star;
  static const IconData starFilled = PhosphorIconsFill.star;

  /// A person's starting balance: what was owed before the app.
  static const IconData flag = PhosphorIconsBold.flag;

  // Backup, restore and import.
  static const backup = AppIcon(
    PhosphorIconsRegular.cloudArrowUp,
    PhosphorIconsFill.cloudArrowUp,
  );
  static const IconData drive = PhosphorIconsRegular.googleDriveLogo;
  static const IconData file = PhosphorIconsRegular.fileArrowDown;
  static const IconData importFile = PhosphorIconsRegular.fileArrowUp;
  static const IconData device = PhosphorIconsRegular.deviceMobile;
  static const IconData lock = PhosphorIconsRegular.lockSimple;
  static const IconData shield = PhosphorIconsRegular.shieldCheck;
  static const IconData warning = PhosphorIconsRegular.warningCircle;
  static const IconData info = PhosphorIconsRegular.info;
  static const IconData history = PhosphorIconsRegular.clockCounterClockwise;
  static const IconData wifi = PhosphorIconsRegular.wifiHigh;
  static const IconData haptics = PhosphorIconsFill.vibrate;
  static const IconData fingerprint = PhosphorIconsRegular.fingerprint;
  static const IconData faceId = PhosphorIconsRegular.userFocus;
  static const IconData timer = PhosphorIconsRegular.timer;
  static const IconData key = PhosphorIconsRegular.password;

  /// Account types → icon, for accounts without a preset monogram.
  static const Map<String, AppIcon> accountTypes = {
    'cash': AppIcon(PhosphorIconsRegular.money, PhosphorIconsFill.money),
    'bank': AppIcon(PhosphorIconsRegular.bank, PhosphorIconsFill.bank),
    'wallet': AppIcon(PhosphorIconsRegular.wallet, PhosphorIconsFill.wallet),
    'card': AppIcon(
      PhosphorIconsRegular.creditCard,
      PhosphorIconsFill.creditCard,
    ),
    'savings': AppIcon(PhosphorIconsRegular.vault, PhosphorIconsFill.vault),
  };

  // Categories — keys are the stable values stored in `categories.icon`.
  static const fallback = AppIcon(
    PhosphorIconsRegular.tag,
    PhosphorIconsFill.tag,
  );

  static const Map<String, AppIcon> byKey = {
    'payments': AppIcon(PhosphorIconsRegular.money, PhosphorIconsFill.money),
    'storefront': AppIcon(
      PhosphorIconsRegular.storefront,
      PhosphorIconsFill.storefront,
    ),
    'trending_up': AppIcon(
      PhosphorIconsRegular.trendUp,
      PhosphorIconsFill.trendUp,
    ),
    'percent': AppIcon(PhosphorIconsRegular.percent, PhosphorIconsFill.percent),
    'elderly': AppIcon(
      PhosphorIconsRegular.armchair,
      PhosphorIconsFill.armchair,
    ),
    'wallet': AppIcon(PhosphorIconsRegular.wallet, PhosphorIconsFill.wallet),
    'redeem': AppIcon(PhosphorIconsRegular.sparkle, PhosphorIconsFill.sparkle),
    'local_taxi': AppIcon(PhosphorIconsRegular.taxi, PhosphorIconsFill.taxi),
    'toll': AppIcon(PhosphorIconsRegular.coins, PhosphorIconsFill.coins),
    'laptop': AppIcon(PhosphorIconsRegular.laptop, PhosphorIconsFill.laptop),
    'menu_book': AppIcon(
      PhosphorIconsRegular.chalkboardTeacher,
      PhosphorIconsFill.chalkboardTeacher,
    ),
    'card_giftcard': AppIcon(PhosphorIconsRegular.gift, PhosphorIconsFill.gift),
    'key': AppIcon(PhosphorIconsRegular.key, PhosphorIconsFill.key),
    'call_received': AppIcon(
      PhosphorIconsRegular.handCoins,
      PhosphorIconsFill.handCoins,
    ),
    'add_circle': AppIcon(
      PhosphorIconsRegular.plusCircle,
      PhosphorIconsFill.plusCircle,
    ),
    'savings': AppIcon(
      PhosphorIconsRegular.piggyBank,
      PhosphorIconsFill.piggyBank,
    ),
    'person': AppIcon(PhosphorIconsRegular.user, PhosphorIconsFill.user),
    'restaurant': AppIcon(
      PhosphorIconsRegular.forkKnife,
      PhosphorIconsFill.forkKnife,
    ),
    'directions_bus': AppIcon(PhosphorIconsRegular.bus, PhosphorIconsFill.bus),
    'shopping_basket': AppIcon(
      PhosphorIconsRegular.basket,
      PhosphorIconsFill.basket,
    ),
    'flight': AppIcon(
      PhosphorIconsRegular.airplaneTilt,
      PhosphorIconsFill.airplaneTilt,
    ),
    'movie': AppIcon(PhosphorIconsRegular.popcorn, PhosphorIconsFill.popcorn),
    'local_gas_station': AppIcon(
      PhosphorIconsRegular.gasPump,
      PhosphorIconsFill.gasPump,
    ),
    'receipt': AppIcon(
      PhosphorIconsRegular.lightbulb,
      PhosphorIconsFill.lightbulb,
    ),
    'medical_services': AppIcon(
      PhosphorIconsRegular.firstAidKit,
      PhosphorIconsFill.firstAidKit,
    ),
    'shopping_bag': AppIcon(
      PhosphorIconsRegular.shoppingBag,
      PhosphorIconsFill.shoppingBag,
    ),
    'school': AppIcon(
      PhosphorIconsRegular.graduationCap,
      PhosphorIconsFill.graduationCap,
    ),
    'work': AppIcon(
      PhosphorIconsRegular.briefcase,
      PhosphorIconsFill.briefcase,
    ),
    'home': AppIcon(PhosphorIconsRegular.house, PhosphorIconsFill.house),
    'house': AppIcon(
      PhosphorIconsRegular.buildings,
      PhosphorIconsFill.buildings,
    ),
    'call_made': AppIcon(
      PhosphorIconsRegular.arrowUpRight,
      PhosphorIconsFill.arrowUpRight,
    ),
    'volunteer_activism': AppIcon(
      PhosphorIconsRegular.handHeart,
      PhosphorIconsFill.handHeart,
    ),
    'family_restroom': AppIcon(
      PhosphorIconsRegular.usersThree,
      PhosphorIconsFill.usersThree,
    ),
    'fitness_center': AppIcon(
      PhosphorIconsRegular.barbell,
      PhosphorIconsFill.barbell,
    ),
    'celebration': AppIcon(
      PhosphorIconsRegular.confetti,
      PhosphorIconsFill.confetti,
    ),
    'smartphone': AppIcon(
      PhosphorIconsRegular.deviceMobile,
      PhosphorIconsFill.deviceMobile,
    ),
    'devices': AppIcon(PhosphorIconsRegular.monitor, PhosphorIconsFill.monitor),
    'shield': AppIcon(
      PhosphorIconsRegular.shieldCheck,
      PhosphorIconsFill.shieldCheck,
    ),
    'groups': AppIcon(
      PhosphorIconsRegular.usersFour,
      PhosphorIconsFill.usersFour,
    ),
    'event_repeat': AppIcon(
      PhosphorIconsRegular.calendarCheck,
      PhosphorIconsFill.calendarCheck,
    ),
    'more_horiz': AppIcon(
      PhosphorIconsRegular.dotsThreeCircle,
      PhosphorIconsFill.dotsThreeCircle,
    ),
  };

  static AppIcon of(String? key) => byKey[key] ?? fallback;
}

/// An arrow/chevron that points the right way in both LTR and RTL layouts.
class DirectionalIcon extends StatelessWidget {
  const DirectionalIcon(this.icon, {super.key, this.size, this.color});

  final IconData icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Transform.flip(
      flipX: rtl,
      child: Icon(icon, size: size, color: color),
    );
  }
}
