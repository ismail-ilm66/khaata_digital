import 'package:meta/meta.dart';

import 'account_type.dart';

/// A curated bank / wallet for the add-account picker (spec 3.1 #2), listed
/// per country.
@immutable
class AccountPreset {
  const AccountPreset({
    required this.key,
    required this.name,
    required this.type,
    required this.color,
    required this.monogram,
    this.aliases = const [],
  });

  /// Stable id stored as the account's `icon`.
  final String key;
  final String name;
  final AccountType type;

  /// Brand-adjacent ARGB colour for the monogram badge.
  final int color;
  final String monogram;

  /// Other spellings seen in the wild (e.g. Hysab Kytab exports).
  final List<String> aliases;

  bool matches(String accountName) {
    final n = _norm(accountName);
    return _norm(name) == n || aliases.any((a) => _norm(a) == n);
  }

  /// How well [accountName] names this preset, 0 for not at all (#203):
  /// its name or an alias appears as whole words in the account's name
  /// ("Meezan Savings", "HBL - Salary 2", "Easy Paisa"); longer matches
  /// score higher, an exact name highest. Words aren't dropped, so "Habib
  /// Metro" and "Bank Al Habib" don't read as Habib Bank.
  int score(String accountName) {
    if (matches(accountName)) return 1 << 20;
    final runs = _runs(_words(accountName));
    var best = 0;
    for (final phrase in [name, ...aliases]) {
      final n = _norm(phrase);
      if (n.length >= 2 && n.length > best && runs.contains(n)) best = n.length;
    }
    return best;
  }

  static String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  static List<String> _words(String s) => s
      .toLowerCase()
      .split(RegExp(r'[^a-z0-9]+'))
      .where((w) => w.isNotEmpty)
      .toList();

  /// Every run of consecutive words joined, so "easy paisa" meets
  /// "easypaisa" and "meezan savings" contains "meezan".
  static Set<String> _runs(List<String> words) => {
    for (var i = 0; i < words.length; i++)
      for (var j = i + 1; j <= words.length && j - i <= 6; j++)
        words.sublist(i, j).join(),
  };
}

abstract final class AccountPresets {
  static const cash = AccountPreset(
    key: 'cash',
    name: 'Cash',
    type: AccountType.cash,
    color: 0xFF5F6B7A,
    monogram: 'Rs',
  );

  /// Pakistan.
  static const List<AccountPreset> pakistan = [
    AccountPreset(
      key: 'easypaisa',
      name: 'Easypaisa',
      type: AccountType.wallet,
      color: 0xFF1FA84F,
      monogram: 'EP',
    ),
    AccountPreset(
      key: 'jazzcash',
      name: 'JazzCash',
      type: AccountType.wallet,
      color: 0xFFC8102E,
      monogram: 'JC',
    ),
    AccountPreset(
      key: 'sadapay',
      name: 'SadaPay',
      type: AccountType.wallet,
      color: 0xFF00A88F,
      monogram: 'SP',
    ),
    AccountPreset(
      key: 'nayapay',
      name: 'NayaPay',
      type: AccountType.wallet,
      color: 0xFFE8641B,
      monogram: 'NP',
    ),
    AccountPreset(
      key: 'zindigi',
      name: 'Zindigi',
      type: AccountType.wallet,
      color: 0xFF16A34A,
      monogram: 'Z',
    ),
    AccountPreset(
      key: 'upaisa',
      name: 'UPaisa',
      type: AccountType.wallet,
      color: 0xFF6A1B9A,
      monogram: 'UP',
      aliases: ['U Paisa'],
    ),
    AccountPreset(
      key: 'keenu',
      name: 'Keenu',
      type: AccountType.wallet,
      color: 0xFFF57C00,
      monogram: 'K',
    ),
    AccountPreset(
      key: 'meezan',
      name: 'Meezan Bank',
      type: AccountType.bank,
      color: 0xFF6A1B6E,
      monogram: 'MB',
      aliases: ['Meezan'],
    ),
    AccountPreset(
      key: 'hbl',
      name: 'HBL',
      type: AccountType.bank,
      color: 0xFF00836B,
      monogram: 'HBL',
      aliases: ['Habib Bank', 'Habib Bank Limited'],
    ),
    AccountPreset(
      key: 'ubl',
      name: 'UBL',
      type: AccountType.bank,
      color: 0xFF0055A5,
      monogram: 'UBL',
      aliases: ['United Bank', 'United Bank Limited'],
    ),
    AccountPreset(
      key: 'mcb',
      name: 'MCB',
      type: AccountType.bank,
      color: 0xFF0B7A4B,
      monogram: 'MCB',
      aliases: ['MCB Bank', 'Muslim Commercial Bank'],
    ),
    AccountPreset(
      key: 'allied',
      name: 'Allied Bank',
      type: AccountType.bank,
      color: 0xFF0F4C81,
      monogram: 'ABL',
      aliases: ['ABL', 'Allied', 'Allied Bank Limited'],
    ),
    AccountPreset(
      key: 'alfalah',
      name: 'Bank Alfalah',
      type: AccountType.bank,
      color: 0xFFB01E23,
      monogram: 'BAF',
      aliases: ['Alfalah'],
    ),
    AccountPreset(
      key: 'askari',
      name: 'Askari Bank',
      type: AccountType.bank,
      color: 0xFF0067B1,
      monogram: 'AKB',
      aliases: ['Askari'],
    ),
    AccountPreset(
      key: 'scb',
      name: 'Standard Chartered',
      type: AccountType.bank,
      color: 0xFF0473EA,
      monogram: 'SC',
      aliases: ['Standard Chartered Bank', 'SCB'],
    ),
    AccountPreset(
      key: 'faysal',
      name: 'Faysal Bank',
      type: AccountType.bank,
      color: 0xFF00845A,
      monogram: 'FBL',
      aliases: ['Faysal', 'FBL', 'Faysal Bank Limited', 'Faysal DigiBank'],
    ),
    AccountPreset(
      key: 'bahl',
      name: 'Bank Al Habib',
      type: AccountType.bank,
      color: 0xFFC8102E,
      monogram: 'BAH',
      aliases: ['BAHL', 'Al Habib', 'Bank Al Habib Limited'],
    ),
    AccountPreset(
      key: 'habibmetro',
      name: 'Habib Metro',
      type: AccountType.bank,
      color: 0xFF00704A,
      monogram: 'HM',
      aliases: [
        'HabibMetro',
        'Habib Metropolitan',
        'Habib Metropolitan Bank',
        'HMB',
      ],
    ),
    AccountPreset(
      key: 'nbp',
      name: 'National Bank of Pakistan',
      type: AccountType.bank,
      color: 0xFF00703C,
      monogram: 'NBP',
      aliases: ['NBP', 'National Bank'],
    ),
    AccountPreset(
      key: 'bop',
      name: 'Bank of Punjab',
      type: AccountType.bank,
      color: 0xFF005BAA,
      monogram: 'BOP',
      aliases: ['BOP', 'The Bank of Punjab', 'digiBOP'],
    ),
    AccountPreset(
      key: 'bankislami',
      name: 'BankIslami',
      type: AccountType.bank,
      color: 0xFF00A19A,
      monogram: 'BI',
      aliases: ['Bank Islami', 'BankIslami Pakistan'],
    ),
    AccountPreset(
      key: 'dibpk',
      name: 'Dubai Islamic Bank Pakistan',
      type: AccountType.bank,
      color: 0xFF00573F,
      monogram: 'DIB',
      aliases: ['DIB Pakistan', 'DIB'],
    ),
    AccountPreset(
      key: 'jsbank',
      name: 'JS Bank',
      type: AccountType.bank,
      color: 0xFF00539B,
      monogram: 'JS',
      aliases: ['JSBL', 'JS Bank Limited'],
    ),
    AccountPreset(
      key: 'soneri',
      name: 'Soneri Bank',
      type: AccountType.bank,
      color: 0xFFC99A2E,
      monogram: 'SB',
      aliases: ['Soneri'],
    ),
    AccountPreset(
      key: 'silkbank',
      name: 'Silkbank',
      type: AccountType.bank,
      color: 0xFF8A1538,
      monogram: 'SB',
      aliases: ['Silk Bank'],
    ),
    AccountPreset(
      key: 'makramah',
      name: 'Bank Makramah',
      type: AccountType.bank,
      color: 0xFF1F4E9E,
      monogram: 'BML',
      aliases: ['Summit Bank', 'BML', 'Bank Makramah Limited'],
    ),
    AccountPreset(
      key: 'mcbislamic',
      name: 'MCB Islamic',
      type: AccountType.bank,
      color: 0xFF0B7A4B,
      monogram: 'MIB',
      aliases: ['MCB Islamic Bank'],
    ),
    AccountPreset(
      key: 'albaraka',
      name: 'Al Baraka Bank',
      type: AccountType.bank,
      color: 0xFF8C1D40,
      monogram: 'AB',
      aliases: ['Al Baraka', 'Albaraka', 'Al Baraka Bank Pakistan'],
    ),
    AccountPreset(
      key: 'bok',
      name: 'Bank of Khyber',
      type: AccountType.bank,
      color: 0xFF00704A,
      monogram: 'BOK',
      aliases: ['BOK', 'The Bank of Khyber'],
    ),
    AccountPreset(
      key: 'sindhbank',
      name: 'Sindh Bank',
      type: AccountType.bank,
      color: 0xFF0E7C3A,
      monogram: 'SB',
    ),
    AccountPreset(
      key: 'fwbl',
      name: 'First Women Bank',
      type: AccountType.bank,
      color: 0xFFC2185B,
      monogram: 'FWB',
      aliases: ['FWBL'],
    ),
    AccountPreset(
      key: 'ztbl',
      name: 'Zarai Taraqiati Bank',
      type: AccountType.bank,
      color: 0xFF2E7D32,
      monogram: 'ZTB',
      aliases: ['ZTBL'],
    ),
    AccountPreset(
      key: 'samba',
      name: 'Samba Bank',
      type: AccountType.bank,
      color: 0xFF0072BC,
      monogram: 'SMB',
      aliases: ['Samba'],
    ),
    AccountPreset(
      key: 'mashreqpk',
      name: 'Mashreq Pakistan',
      type: AccountType.bank,
      color: 0xFFF15A22,
      monogram: 'MQ',
      aliases: ['Mashreq Neo'],
    ),
    AccountPreset(
      key: 'raqami',
      name: 'Raqami',
      type: AccountType.bank,
      color: 0xFF4527A0,
      monogram: 'R',
      aliases: ['Raqami Islamic Digital Bank'],
    ),
    AccountPreset(
      key: 'mobilinkbank',
      name: 'Mobilink Bank',
      type: AccountType.bank,
      color: 0xFFE11B22,
      monogram: 'MB',
      aliases: ['Mobilink Microfinance Bank', 'MMBL'],
    ),
    AccountPreset(
      key: 'hblmfb',
      name: 'HBL Microfinance',
      type: AccountType.bank,
      color: 0xFF00836B,
      monogram: 'HMF',
      aliases: ['HBL MfB', 'HBL Microfinance Bank', 'FirstPay'],
    ),
    AccountPreset(
      key: 'khushhali',
      name: 'Khushhali Bank',
      type: AccountType.bank,
      color: 0xFF00897B,
      monogram: 'KB',
      aliases: ['Khushhali', 'Khushhali Microfinance Bank'],
    ),
    AccountPreset(
      key: 'cdns',
      name: 'National Savings',
      type: AccountType.savings,
      color: 0xFF1B5E20,
      monogram: 'NS',
      aliases: ['CDNS', 'Qaumi Bachat', 'National Savings Centre'],
    ),
    // Fuel cards (#227).
    AccountPreset(
      key: 'totalinfinity',
      name: 'Total Infinity Card',
      type: AccountType.card,
      color: 0xFFE4002B,
      monogram: 'TI',
      aliases: ['Total Infinity', 'TotalEnergies Card', 'Total Parco Card'],
    ),
    AccountPreset(
      key: 'psocard',
      name: 'PSO Card',
      type: AccountType.card,
      color: 0xFF00843D,
      monogram: 'PSO',
      aliases: ['PSO Cards', 'PSO Fleet Card'],
    ),
  ];

  /// Offered in every country (freelancers, remittances).
  static const List<AccountPreset> international = [
    AccountPreset(
      key: 'paypal',
      name: 'PayPal',
      type: AccountType.wallet,
      color: 0xFF003087,
      monogram: 'PP',
    ),
    AccountPreset(
      key: 'wise',
      name: 'Wise',
      type: AccountType.wallet,
      color: 0xFF163300,
      monogram: 'W',
      aliases: ['TransferWise'],
    ),
    AccountPreset(
      key: 'payoneer',
      name: 'Payoneer',
      type: AccountType.wallet,
      color: 0xFFFF4800,
      monogram: 'PO',
    ),
    // Dollar accounts and remittances for freelancers (#227).
    AccountPreset(
      key: 'elevatepay',
      name: 'Elevate Pay',
      type: AccountType.wallet,
      color: 0xFF2E37E6,
      monogram: 'EP',
      aliases: ['Elevate'],
    ),
    AccountPreset(
      key: 'nsave',
      name: 'Nsave',
      type: AccountType.wallet,
      color: 0xFFEE1C25,
      monogram: 'NS',
      aliases: ['N Save'],
    ),
    AccountPreset(
      key: 'acemoney',
      name: 'ACE Money Transfer',
      type: AccountType.wallet,
      color: 0xFFD7192D,
      monogram: 'ACE',
      aliases: ['ACE Money', 'ACE'],
    ),
  ];

  /// India.
  static const List<AccountPreset> _in = [
    AccountPreset(
      key: 'paytm',
      name: 'Paytm',
      type: AccountType.wallet,
      color: 0xFF00BAF2,
      monogram: 'PTM',
    ),
    AccountPreset(
      key: 'phonepe',
      name: 'PhonePe',
      type: AccountType.wallet,
      color: 0xFF5F259F,
      monogram: 'PP',
    ),
    AccountPreset(
      key: 'gpay_in',
      name: 'Google Pay',
      type: AccountType.wallet,
      color: 0xFF4285F4,
      monogram: 'GP',
      aliases: ['GPay'],
    ),
    AccountPreset(
      key: 'sbi',
      name: 'SBI',
      type: AccountType.bank,
      color: 0xFF2D6EB5,
      monogram: 'SBI',
      aliases: ['State Bank of India'],
    ),
    AccountPreset(
      key: 'hdfc',
      name: 'HDFC Bank',
      type: AccountType.bank,
      color: 0xFF004C8F,
      monogram: 'HDF',
      aliases: ['HDFC'],
    ),
    AccountPreset(
      key: 'icici',
      name: 'ICICI Bank',
      type: AccountType.bank,
      color: 0xFFB02A30,
      monogram: 'ICI',
      aliases: ['ICICI'],
    ),
    AccountPreset(
      key: 'axis',
      name: 'Axis Bank',
      type: AccountType.bank,
      color: 0xFF97144D,
      monogram: 'AX',
      aliases: ['Axis'],
    ),
    AccountPreset(
      key: 'kotak',
      name: 'Kotak Mahindra Bank',
      type: AccountType.bank,
      color: 0xFFED1C24,
      monogram: 'KMB',
      aliases: ['Kotak'],
    ),
  ];

  /// Bangladesh.
  static const List<AccountPreset> _bd = [
    AccountPreset(
      key: 'bkash',
      name: 'bKash',
      type: AccountType.wallet,
      color: 0xFFE2136E,
      monogram: 'bK',
    ),
    AccountPreset(
      key: 'nagad',
      name: 'Nagad',
      type: AccountType.wallet,
      color: 0xFFF15A22,
      monogram: 'NG',
    ),
    AccountPreset(
      key: 'rocket',
      name: 'Rocket',
      type: AccountType.wallet,
      color: 0xFF8C3494,
      monogram: 'RK',
      aliases: ['DBBL Rocket'],
    ),
    AccountPreset(
      key: 'upay',
      name: 'Upay',
      type: AccountType.wallet,
      color: 0xFF0B4DA2,
      monogram: 'UP',
    ),
    AccountPreset(
      key: 'dbbl',
      name: 'Dutch-Bangla Bank',
      type: AccountType.bank,
      color: 0xFF00843D,
      monogram: 'DBB',
      aliases: ['DBBL', 'Dutch Bangla Bank'],
    ),
    AccountPreset(
      key: 'bracbank',
      name: 'BRAC Bank',
      type: AccountType.bank,
      color: 0xFF1B3F8B,
      monogram: 'BRC',
      aliases: ['BRAC'],
    ),
    AccountPreset(
      key: 'islamibd',
      name: 'Islami Bank Bangladesh',
      type: AccountType.bank,
      color: 0xFF006A4E,
      monogram: 'IBB',
      aliases: ['IBBL', 'Islami Bank'],
    ),
    AccountPreset(
      key: 'citybd',
      name: 'City Bank',
      type: AccountType.bank,
      color: 0xFFD7182A,
      monogram: 'CB',
      aliases: ['The City Bank'],
    ),
  ];

  /// Indonesia.
  static const List<AccountPreset> _id = [
    AccountPreset(
      key: 'gopay',
      name: 'GoPay',
      type: AccountType.wallet,
      color: 0xFF00AED6,
      monogram: 'GO',
    ),
    AccountPreset(
      key: 'ovo',
      name: 'OVO',
      type: AccountType.wallet,
      color: 0xFF4C3494,
      monogram: 'OVO',
    ),
    AccountPreset(
      key: 'dana',
      name: 'DANA',
      type: AccountType.wallet,
      color: 0xFF118EEA,
      monogram: 'DA',
    ),
    AccountPreset(
      key: 'shopeepay',
      name: 'ShopeePay',
      type: AccountType.wallet,
      color: 0xFFEE4D2D,
      monogram: 'SP',
    ),
    AccountPreset(
      key: 'bca',
      name: 'BCA',
      type: AccountType.bank,
      color: 0xFF0060AF,
      monogram: 'BCA',
      aliases: ['Bank Central Asia'],
    ),
    AccountPreset(
      key: 'mandiri',
      name: 'Bank Mandiri',
      type: AccountType.bank,
      color: 0xFF003D79,
      monogram: 'MDR',
      aliases: ['Mandiri'],
    ),
    AccountPreset(
      key: 'bri',
      name: 'BRI',
      type: AccountType.bank,
      color: 0xFF00529C,
      monogram: 'BRI',
      aliases: ['Bank Rakyat Indonesia'],
    ),
    AccountPreset(
      key: 'bni',
      name: 'BNI',
      type: AccountType.bank,
      color: 0xFFF26522,
      monogram: 'BNI',
      aliases: ['Bank Negara Indonesia'],
    ),
  ];

  /// Nepal.
  static const List<AccountPreset> _np = [
    AccountPreset(
      key: 'esewa',
      name: 'eSewa',
      type: AccountType.wallet,
      color: 0xFF60BB46,
      monogram: 'eS',
    ),
    AccountPreset(
      key: 'khalti',
      name: 'Khalti',
      type: AccountType.wallet,
      color: 0xFF5C2D91,
      monogram: 'KH',
    ),
    AccountPreset(
      key: 'imepay',
      name: 'IME Pay',
      type: AccountType.wallet,
      color: 0xFFD7182A,
      monogram: 'IME',
    ),
    AccountPreset(
      key: 'nabil',
      name: 'Nabil Bank',
      type: AccountType.bank,
      color: 0xFF00843D,
      monogram: 'NB',
      aliases: ['Nabil'],
    ),
    AccountPreset(
      key: 'nicasia',
      name: 'NIC Asia Bank',
      type: AccountType.bank,
      color: 0xFF003F87,
      monogram: 'NIC',
      aliases: ['NIC Asia'],
    ),
    AccountPreset(
      key: 'globalime',
      name: 'Global IME Bank',
      type: AccountType.bank,
      color: 0xFFC8102E,
      monogram: 'GIB',
      aliases: ['Global IME', 'GIBL'],
    ),
    AccountPreset(
      key: 'nimb',
      name: 'Nepal Investment Mega Bank',
      type: AccountType.bank,
      color: 0xFF006B3F,
      monogram: 'NIM',
      aliases: ['NIMB', 'Nepal Investment Bank', 'NIBL', 'Mega Bank'],
    ),
    AccountPreset(
      key: 'himalayan',
      name: 'Himalayan Bank',
      type: AccountType.bank,
      color: 0xFF00539B,
      monogram: 'HB',
      aliases: ['Himalayan Bank Limited'],
    ),
    AccountPreset(
      key: 'rbb',
      name: 'Rastriya Banijya Bank',
      type: AccountType.bank,
      color: 0xFFB5121B,
      monogram: 'RBB',
      aliases: ['RBB', 'Rashtriya Banijya Bank'],
    ),
    AccountPreset(
      key: 'nepalbank',
      name: 'Nepal Bank',
      type: AccountType.bank,
      color: 0xFF1F3C88,
      monogram: 'NBL',
      aliases: ['Nepal Bank Limited'],
    ),
    AccountPreset(
      key: 'scbnepal',
      name: 'Standard Chartered Nepal',
      type: AccountType.bank,
      color: 0xFF0473EA,
      monogram: 'SC',
      aliases: ['Standard Chartered Bank Nepal'],
    ),
    AccountPreset(
      key: 'everest',
      name: 'Everest Bank',
      type: AccountType.bank,
      color: 0xFF0E4C92,
      monogram: 'EB',
    ),
    AccountPreset(
      key: 'kumari',
      name: 'Kumari Bank',
      type: AccountType.bank,
      color: 0xFF8B1E3F,
      monogram: 'KB',
    ),
    AccountPreset(
      key: 'siddhartha',
      name: 'Siddhartha Bank',
      type: AccountType.bank,
      color: 0xFFF37021,
      monogram: 'SB',
    ),
  ];

  /// Iraq.
  static const List<AccountPreset> _iq = [
    AccountPreset(
      key: 'zaincash',
      name: 'Zain Cash',
      type: AccountType.wallet,
      color: 0xFF1D1D1B,
      monogram: 'ZC',
    ),
    AccountPreset(
      key: 'fastpay',
      name: 'FastPay',
      type: AccountType.wallet,
      color: 0xFFE6007E,
      monogram: 'FP',
    ),
    AccountPreset(
      key: 'asiapay',
      name: 'AsiaPay',
      type: AccountType.wallet,
      color: 0xFFE30613,
      monogram: 'AP',
      aliases: ['AsiaHawala', 'Asia Pay'],
    ),
    AccountPreset(
      key: 'qicard',
      name: 'Qi Card',
      type: AccountType.card,
      color: 0xFFF7941D,
      monogram: 'Qi',
      aliases: ['Qi'],
    ),
    AccountPreset(
      key: 'rafidain',
      name: 'Rafidain Bank',
      type: AccountType.bank,
      color: 0xFF00704A,
      monogram: 'RB',
      aliases: ['Rafidain', 'Al-Rafidain Bank'],
    ),
    AccountPreset(
      key: 'rasheed',
      name: 'Rasheed Bank',
      type: AccountType.bank,
      color: 0xFF005B96,
      monogram: 'RSB',
      aliases: ['Rasheed', 'Al-Rasheed Bank'],
    ),
    AccountPreset(
      key: 'tbi',
      name: 'Trade Bank of Iraq',
      type: AccountType.bank,
      color: 0xFF00467F,
      monogram: 'TBI',
      aliases: ['TBI'],
    ),
    AccountPreset(
      key: 'bankofbaghdad',
      name: 'Bank of Baghdad',
      type: AccountType.bank,
      color: 0xFF003B71,
      monogram: 'BOB',
    ),
    AccountPreset(
      key: 'kib',
      name: 'Kurdistan International Bank',
      type: AccountType.bank,
      color: 0xFF00843D,
      monogram: 'KIB',
      aliases: ['KIB'],
    ),
    AccountPreset(
      key: 'cihan',
      name: 'Cihan Bank',
      type: AccountType.bank,
      color: 0xFF0071BC,
      monogram: 'CB',
    ),
  ];

  /// United Arab Emirates.
  static const List<AccountPreset> _ae = [
    AccountPreset(
      key: 'enbd',
      name: 'Emirates NBD',
      type: AccountType.bank,
      color: 0xFF072F5F,
      monogram: 'ENB',
      aliases: ['ENBD'],
    ),
    AccountPreset(
      key: 'fab',
      name: 'First Abu Dhabi Bank',
      type: AccountType.bank,
      color: 0xFF00205B,
      monogram: 'FAB',
      aliases: ['FAB'],
    ),
    AccountPreset(
      key: 'adcb',
      name: 'ADCB',
      type: AccountType.bank,
      color: 0xFFC8102E,
      monogram: 'ADC',
      aliases: ['Abu Dhabi Commercial Bank'],
    ),
    AccountPreset(
      key: 'mashreq',
      name: 'Mashreq',
      type: AccountType.bank,
      color: 0xFFF15A22,
      monogram: 'MQ',
      aliases: ['Mashreq Bank'],
    ),
    AccountPreset(
      key: 'dib',
      name: 'Dubai Islamic Bank',
      type: AccountType.bank,
      color: 0xFF00573F,
      monogram: 'DIB',
      aliases: ['DIB'],
    ),
    AccountPreset(
      key: 'careempay',
      name: 'Careem Pay',
      type: AccountType.wallet,
      color: 0xFF2D7A4F,
      monogram: 'CP',
    ),
  ];

  /// Saudi Arabia.
  static const List<AccountPreset> _sa = [
    AccountPreset(
      key: 'alrajhi',
      name: 'Al Rajhi Bank',
      type: AccountType.bank,
      color: 0xFF1F3C88,
      monogram: 'AR',
      aliases: ['Al Rajhi'],
    ),
    AccountPreset(
      key: 'snb',
      name: 'SNB',
      type: AccountType.bank,
      color: 0xFF00704A,
      monogram: 'SNB',
      aliases: ['Saudi National Bank', 'AlAhli'],
    ),
    AccountPreset(
      key: 'riyad',
      name: 'Riyad Bank',
      type: AccountType.bank,
      color: 0xFF005BAA,
      monogram: 'RB',
    ),
    AccountPreset(
      key: 'sab',
      name: 'SAB',
      type: AccountType.bank,
      color: 0xFFDB0011,
      monogram: 'SAB',
      aliases: ['Saudi Awwal Bank', 'SABB'],
    ),
    AccountPreset(
      key: 'alinma',
      name: 'Alinma Bank',
      type: AccountType.bank,
      color: 0xFF7A5C2E,
      monogram: 'AIB',
      aliases: ['Alinma'],
    ),
    AccountPreset(
      key: 'stcpay',
      name: 'stc pay',
      type: AccountType.wallet,
      color: 0xFF4F008C,
      monogram: 'STC',
      aliases: ['STC Bank'],
    ),
  ];

  /// Qatar.
  static const List<AccountPreset> _qa = [
    AccountPreset(
      key: 'qnb',
      name: 'QNB',
      type: AccountType.bank,
      color: 0xFF5C2D91,
      monogram: 'QNB',
      aliases: ['Qatar National Bank'],
    ),
    AccountPreset(
      key: 'cbq',
      name: 'Commercial Bank',
      type: AccountType.bank,
      color: 0xFFC8102E,
      monogram: 'CBQ',
    ),
    AccountPreset(
      key: 'qib',
      name: 'QIB',
      type: AccountType.bank,
      color: 0xFF8B6D2F,
      monogram: 'QIB',
      aliases: ['Qatar Islamic Bank'],
    ),
    AccountPreset(
      key: 'dohabank',
      name: 'Doha Bank',
      type: AccountType.bank,
      color: 0xFF0055A4,
      monogram: 'DB',
    ),
  ];

  /// Oman.
  static const List<AccountPreset> _om = [
    AccountPreset(
      key: 'bankmuscat',
      name: 'Bank Muscat',
      type: AccountType.bank,
      color: 0xFF00A3E0,
      monogram: 'BM',
    ),
    AccountPreset(
      key: 'nbo',
      name: 'NBO',
      type: AccountType.bank,
      color: 0xFF005EB8,
      monogram: 'NBO',
      aliases: ['National Bank of Oman'],
    ),
    AccountPreset(
      key: 'dhofar',
      name: 'Bank Dhofar',
      type: AccountType.bank,
      color: 0xFF00704A,
      monogram: 'BD',
    ),
    AccountPreset(
      key: 'sohar',
      name: 'Sohar International',
      type: AccountType.bank,
      color: 0xFF1C2F5E,
      monogram: 'SI',
    ),
  ];

  /// Kuwait.
  static const List<AccountPreset> _kw = [
    AccountPreset(
      key: 'nbk',
      name: 'NBK',
      type: AccountType.bank,
      color: 0xFF003DA5,
      monogram: 'NBK',
      aliases: ['National Bank of Kuwait'],
    ),
    AccountPreset(
      key: 'kfh',
      name: 'KFH',
      type: AccountType.bank,
      color: 0xFF00843D,
      monogram: 'KFH',
      aliases: ['Kuwait Finance House'],
    ),
    AccountPreset(
      key: 'gulfbank',
      name: 'Gulf Bank',
      type: AccountType.bank,
      color: 0xFF0071BC,
      monogram: 'GB',
    ),
    AccountPreset(
      key: 'burgan',
      name: 'Burgan Bank',
      type: AccountType.bank,
      color: 0xFF003B71,
      monogram: 'BB',
    ),
  ];

  /// Bahrain.
  static const List<AccountPreset> _bh = [
    AccountPreset(
      key: 'nbb',
      name: 'NBB',
      type: AccountType.bank,
      color: 0xFFB2142E,
      monogram: 'NBB',
      aliases: ['National Bank of Bahrain'],
    ),
    AccountPreset(
      key: 'bbk',
      name: 'BBK',
      type: AccountType.bank,
      color: 0xFF003A70,
      monogram: 'BBK',
      aliases: ['Bank of Bahrain and Kuwait'],
    ),
    AccountPreset(
      key: 'benefitpay',
      name: 'BenefitPay',
      type: AccountType.wallet,
      color: 0xFFD71920,
      monogram: 'BP',
    ),
  ];

  /// United Kingdom.
  static const List<AccountPreset> _gb = [
    AccountPreset(
      key: 'barclays',
      name: 'Barclays',
      type: AccountType.bank,
      color: 0xFF00AEEF,
      monogram: 'BAR',
    ),
    AccountPreset(
      key: 'hsbcuk',
      name: 'HSBC UK',
      type: AccountType.bank,
      color: 0xFFDB0011,
      monogram: 'HS',
      aliases: ['HSBC'],
    ),
    AccountPreset(
      key: 'lloyds',
      name: 'Lloyds Bank',
      type: AccountType.bank,
      color: 0xFF006A4D,
      monogram: 'LB',
      aliases: ['Lloyds'],
    ),
    AccountPreset(
      key: 'natwest',
      name: 'NatWest',
      type: AccountType.bank,
      color: 0xFF5A287D,
      monogram: 'NW',
    ),
    AccountPreset(
      key: 'santanderuk',
      name: 'Santander UK',
      type: AccountType.bank,
      color: 0xFFEC0000,
      monogram: 'SAN',
      aliases: ['Santander'],
    ),
    AccountPreset(
      key: 'monzo',
      name: 'Monzo',
      type: AccountType.bank,
      color: 0xFFFF4F40,
      monogram: 'MZ',
    ),
    AccountPreset(
      key: 'starling',
      name: 'Starling Bank',
      type: AccountType.bank,
      color: 0xFF6935D3,
      monogram: 'SB',
      aliases: ['Starling'],
    ),
    AccountPreset(
      key: 'revolut',
      name: 'Revolut',
      type: AccountType.wallet,
      color: 0xFF191C1F,
      monogram: 'R',
    ),
  ];

  /// United States.
  static const List<AccountPreset> _us = [
    AccountPreset(
      key: 'chase',
      name: 'Chase',
      type: AccountType.bank,
      color: 0xFF117ACA,
      monogram: 'CH',
      aliases: ['JPMorgan Chase'],
    ),
    AccountPreset(
      key: 'bofa',
      name: 'Bank of America',
      type: AccountType.bank,
      color: 0xFFE31837,
      monogram: 'BoA',
      aliases: ['BofA'],
    ),
    AccountPreset(
      key: 'wellsfargo',
      name: 'Wells Fargo',
      type: AccountType.bank,
      color: 0xFFD71E28,
      monogram: 'WF',
    ),
    AccountPreset(
      key: 'citi',
      name: 'Citi',
      type: AccountType.bank,
      color: 0xFF056DAE,
      monogram: 'C',
      aliases: ['Citibank'],
    ),
    AccountPreset(
      key: 'capitalone',
      name: 'Capital One',
      type: AccountType.bank,
      color: 0xFF004977,
      monogram: 'C1',
    ),
    AccountPreset(
      key: 'venmo',
      name: 'Venmo',
      type: AccountType.wallet,
      color: 0xFF3D95CE,
      monogram: 'V',
    ),
    AccountPreset(
      key: 'cashapp',
      name: 'Cash App',
      type: AccountType.wallet,
      color: 0xFF00C244,
      monogram: 'CA',
    ),
  ];

  /// Canada.
  static const List<AccountPreset> _ca = [
    AccountPreset(
      key: 'rbc',
      name: 'RBC',
      type: AccountType.bank,
      color: 0xFF005DAA,
      monogram: 'RBC',
      aliases: ['Royal Bank of Canada'],
    ),
    AccountPreset(
      key: 'td',
      name: 'TD',
      type: AccountType.bank,
      color: 0xFF2E8B26,
      monogram: 'TD',
      aliases: ['TD Bank', 'TD Canada Trust'],
    ),
    AccountPreset(
      key: 'scotiabank',
      name: 'Scotiabank',
      type: AccountType.bank,
      color: 0xFFEC111A,
      monogram: 'SB',
    ),
    AccountPreset(
      key: 'bmo',
      name: 'BMO',
      type: AccountType.bank,
      color: 0xFF0079C1,
      monogram: 'BMO',
      aliases: ['Bank of Montreal'],
    ),
    AccountPreset(
      key: 'cibc',
      name: 'CIBC',
      type: AccountType.bank,
      color: 0xFFC41F3E,
      monogram: 'CI',
    ),
  ];

  /// Australia.
  static const List<AccountPreset> _au = [
    AccountPreset(
      key: 'commbank',
      name: 'CommBank',
      type: AccountType.bank,
      color: 0xFFC69214,
      monogram: 'CBA',
      aliases: ['Commonwealth Bank'],
    ),
    AccountPreset(
      key: 'westpac',
      name: 'Westpac',
      type: AccountType.bank,
      color: 0xFFDA1710,
      monogram: 'WP',
    ),
    AccountPreset(
      key: 'nab',
      name: 'NAB',
      type: AccountType.bank,
      color: 0xFF000000,
      monogram: 'NAB',
      aliases: ['National Australia Bank'],
    ),
    AccountPreset(
      key: 'anz',
      name: 'ANZ',
      type: AccountType.bank,
      color: 0xFF007DBA,
      monogram: 'ANZ',
    ),
  ];

  /// Malaysia.
  static const List<AccountPreset> _my = [
    AccountPreset(
      key: 'maybank',
      name: 'Maybank',
      type: AccountType.bank,
      color: 0xFFC29A1D,
      monogram: 'MB',
    ),
    AccountPreset(
      key: 'cimb',
      name: 'CIMB',
      type: AccountType.bank,
      color: 0xFFEC1C24,
      monogram: 'CI',
      aliases: ['CIMB Bank'],
    ),
    AccountPreset(
      key: 'publicbank',
      name: 'Public Bank',
      type: AccountType.bank,
      color: 0xFFD71920,
      monogram: 'PB',
    ),
    AccountPreset(
      key: 'rhb',
      name: 'RHB',
      type: AccountType.bank,
      color: 0xFF0067B1,
      monogram: 'RHB',
      aliases: ['RHB Bank'],
    ),
    AccountPreset(
      key: 'tng',
      name: 'Touch \'n Go eWallet',
      type: AccountType.wallet,
      color: 0xFF005ABB,
      monogram: 'TNG',
      aliases: ['TNG', 'Touch n Go'],
    ),
    AccountPreset(
      key: 'grabpay',
      name: 'GrabPay',
      type: AccountType.wallet,
      color: 0xFF00B14F,
      monogram: 'GP',
    ),
  ];

  /// Turkey.
  static const List<AccountPreset> _tr = [
    AccountPreset(
      key: 'ziraat',
      name: 'Ziraat Bankası',
      type: AccountType.bank,
      color: 0xFFE30A17,
      monogram: 'ZB',
      aliases: ['Ziraat'],
    ),
    AccountPreset(
      key: 'isbank',
      name: 'İş Bankası',
      type: AccountType.bank,
      color: 0xFF0C3C7C,
      monogram: 'İŞ',
      aliases: ['Is Bankasi', 'Isbank'],
    ),
    AccountPreset(
      key: 'garanti',
      name: 'Garanti BBVA',
      type: AccountType.bank,
      color: 0xFF1C8A43,
      monogram: 'GB',
      aliases: ['Garanti'],
    ),
    AccountPreset(
      key: 'akbank',
      name: 'Akbank',
      type: AccountType.bank,
      color: 0xFFE2001A,
      monogram: 'AK',
    ),
    AccountPreset(
      key: 'yapikredi',
      name: 'Yapı Kredi',
      type: AccountType.bank,
      color: 0xFF004990,
      monogram: 'YK',
      aliases: ['Yapi Kredi'],
    ),
    AccountPreset(
      key: 'papara',
      name: 'Papara',
      type: AccountType.wallet,
      color: 0xFF000000,
      monogram: 'PA',
    ),
  ];

  /// China.
  static const List<AccountPreset> _cn = [
    AccountPreset(
      key: 'alipay',
      name: 'Alipay',
      type: AccountType.wallet,
      color: 0xFF1677FF,
      monogram: '支',
      aliases: ['Zhifubao'],
    ),
    AccountPreset(
      key: 'wechatpay',
      name: 'WeChat Pay',
      type: AccountType.wallet,
      color: 0xFF07C160,
      monogram: '微',
      aliases: ['WeChat'],
    ),
    AccountPreset(
      key: 'icbc',
      name: 'ICBC',
      type: AccountType.bank,
      color: 0xFFC7000B,
      monogram: '工',
    ),
    AccountPreset(
      key: 'ccb',
      name: 'China Construction Bank',
      type: AccountType.bank,
      color: 0xFF0066B3,
      monogram: '建',
      aliases: ['CCB'],
    ),
    AccountPreset(
      key: 'boc',
      name: 'Bank of China',
      type: AccountType.bank,
      color: 0xFFB81C22,
      monogram: '中',
      aliases: ['BOC'],
    ),
    AccountPreset(
      key: 'abc',
      name: 'Agricultural Bank of China',
      type: AccountType.bank,
      color: 0xFF009882,
      monogram: '农',
      aliases: ['ABC'],
    ),
  ];

  /// Euro area.
  static const List<AccountPreset> _eu = [
    AccountPreset(
      key: 'revolut',
      name: 'Revolut',
      type: AccountType.wallet,
      color: 0xFF191C1F,
      monogram: 'R',
    ),
    AccountPreset(
      key: 'n26',
      name: 'N26',
      type: AccountType.bank,
      color: 0xFF36A18B,
      monogram: 'N26',
    ),
    AccountPreset(
      key: 'bunq',
      name: 'bunq',
      type: AccountType.bank,
      color: 0xFF2D8C4E,
      monogram: 'bq',
    ),
  ];

  /// Uganda (#221).
  static const List<AccountPreset> _ug = [
    AccountPreset(
      key: 'mtnmomo',
      name: 'MTN MoMo',
      type: AccountType.wallet,
      color: 0xFFFFCB05,
      monogram: 'MTN',
      aliases: ['MTN Mobile Money', 'MoMo'],
    ),
    AccountPreset(
      key: 'airtelmoney',
      name: 'Airtel Money',
      type: AccountType.wallet,
      color: 0xFFE40000,
      monogram: 'AM',
    ),
    AccountPreset(
      key: 'stanbic',
      name: 'Stanbic Bank',
      type: AccountType.bank,
      color: 0xFF0033A1,
      monogram: 'SB',
      aliases: ['Stanbic'],
    ),
    AccountPreset(
      key: 'centenary',
      name: 'Centenary Bank',
      type: AccountType.bank,
      color: 0xFF1B3F8B,
      monogram: 'CB',
      aliases: ['Centenary', 'Cente'],
    ),
    AccountPreset(
      key: 'absa',
      name: 'Absa Bank',
      type: AccountType.bank,
      color: 0xFFDC0032,
      monogram: 'absa',
      aliases: ['Absa'],
    ),
    AccountPreset(
      key: 'dfcu',
      name: 'dfcu Bank',
      type: AccountType.bank,
      color: 0xFF00467F,
      monogram: 'dfcu',
      aliases: ['dfcu'],
    ),
    AccountPreset(
      key: 'equity',
      name: 'Equity Bank',
      type: AccountType.bank,
      color: 0xFFA32A29,
      monogram: 'EB',
    ),
    AccountPreset(
      key: 'scbug',
      name: 'Standard Chartered Uganda',
      type: AccountType.bank,
      color: 0xFF0473EA,
      monogram: 'SC',
    ),
  ];

  /// Sri Lanka (#221).
  static const List<AccountPreset> _lk = [
    AccountPreset(
      key: 'bankofceylon',
      name: 'Bank of Ceylon',
      type: AccountType.bank,
      color: 0xFFF7B500,
      monogram: 'BoC',
    ),
    AccountPreset(
      key: 'peoplesbank',
      name: 'People\'s Bank',
      type: AccountType.bank,
      color: 0xFF8B1A1A,
      monogram: 'PB',
    ),
    AccountPreset(
      key: 'combank',
      name: 'Commercial Bank of Ceylon',
      type: AccountType.bank,
      color: 0xFF005BAA,
      monogram: 'CB',
      aliases: ['ComBank'],
    ),
    AccountPreset(
      key: 'hnb',
      name: 'Hatton National Bank',
      type: AccountType.bank,
      color: 0xFFFDB913,
      monogram: 'HNB',
      aliases: ['HNB'],
    ),
    AccountPreset(
      key: 'sampath',
      name: 'Sampath Bank',
      type: AccountType.bank,
      color: 0xFFF26522,
      monogram: 'SB',
      aliases: ['Sampath'],
    ),
    AccountPreset(
      key: 'seylan',
      name: 'Seylan Bank',
      type: AccountType.bank,
      color: 0xFFC8102E,
      monogram: 'SL',
      aliases: ['Seylan'],
    ),
    AccountPreset(
      key: 'ndb',
      name: 'NDB Bank',
      type: AccountType.bank,
      color: 0xFF003B71,
      monogram: 'NDB',
    ),
    AccountPreset(
      key: 'ezcash',
      name: 'eZ Cash',
      type: AccountType.wallet,
      color: 0xFFE4002B,
      monogram: 'eZ',
    ),
    AccountPreset(
      key: 'frimi',
      name: 'FriMi',
      type: AccountType.wallet,
      color: 0xFFE6007E,
      monogram: 'FM',
    ),
  ];

  /// Afghanistan (#221).
  static const List<AccountPreset> _af = [
    AccountPreset(
      key: 'azizi',
      name: 'Azizi Bank',
      type: AccountType.bank,
      color: 0xFF00843D,
      monogram: 'AZ',
    ),
    AccountPreset(
      key: 'aib',
      name: 'Afghanistan International Bank',
      type: AccountType.bank,
      color: 0xFF003A70,
      monogram: 'AIB',
    ),
    AccountPreset(
      key: 'ghazanfar',
      name: 'Ghazanfar Bank',
      type: AccountType.bank,
      color: 0xFF1B75BC,
      monogram: 'GB',
    ),
    AccountPreset(
      key: 'millie',
      name: 'Bank-e-Millie Afghan',
      type: AccountType.bank,
      color: 0xFF006233,
      monogram: 'BMA',
      aliases: ['Millie Bank'],
    ),
    AccountPreset(
      key: 'iba',
      name: 'Islamic Bank of Afghanistan',
      type: AccountType.bank,
      color: 0xFF00703C,
      monogram: 'IBA',
    ),
    AccountPreset(
      key: 'mpaisa',
      name: 'M-Paisa',
      type: AccountType.wallet,
      color: 0xFFE2001A,
      monogram: 'MP',
      aliases: ['MPaisa'],
    ),
    AccountPreset(
      key: 'hesabpay',
      name: 'HesabPay',
      type: AccountType.wallet,
      color: 0xFF2E3192,
      monogram: 'HP',
    ),
  ];

  /// Egypt (#221).
  static const List<AccountPreset> _eg = [
    AccountPreset(
      key: 'nbe',
      name: 'National Bank of Egypt',
      type: AccountType.bank,
      color: 0xFF005A3C,
      monogram: 'NBE',
      aliases: ['NBE'],
    ),
    AccountPreset(
      key: 'banquemisr',
      name: 'Banque Misr',
      type: AccountType.bank,
      color: 0xFF8B1E3F,
      monogram: 'BM',
    ),
    AccountPreset(
      key: 'cib',
      name: 'CIB',
      type: AccountType.bank,
      color: 0xFF0060A9,
      monogram: 'CIB',
      aliases: ['Commercial International Bank'],
    ),
    AccountPreset(
      key: 'banqueducaire',
      name: 'Banque du Caire',
      type: AccountType.bank,
      color: 0xFF0072BC,
      monogram: 'BdC',
    ),
    AccountPreset(
      key: 'instapay',
      name: 'InstaPay',
      type: AccountType.wallet,
      color: 0xFF4B1F6F,
      monogram: 'IP',
    ),
    AccountPreset(
      key: 'vodafonecash',
      name: 'Vodafone Cash',
      type: AccountType.wallet,
      color: 0xFFE60000,
      monogram: 'VC',
    ),
    AccountPreset(
      key: 'fawry',
      name: 'Fawry',
      type: AccountType.wallet,
      color: 0xFF004B8D,
      monogram: 'FW',
    ),
  ];

  /// Jordan (#221).
  static const List<AccountPreset> _jo = [
    AccountPreset(
      key: 'arabbank',
      name: 'Arab Bank',
      type: AccountType.bank,
      color: 0xFF00539B,
      monogram: 'AB',
    ),
    AccountPreset(
      key: 'housingbank',
      name: 'Housing Bank',
      type: AccountType.bank,
      color: 0xFFF58220,
      monogram: 'HB',
      aliases: ['HBTF'],
    ),
    AccountPreset(
      key: 'jib',
      name: 'Jordan Islamic Bank',
      type: AccountType.bank,
      color: 0xFF00843D,
      monogram: 'JIB',
    ),
    AccountPreset(
      key: 'bankofjordan',
      name: 'Bank of Jordan',
      type: AccountType.bank,
      color: 0xFF0055A5,
      monogram: 'BoJ',
    ),
    AccountPreset(
      key: 'cairoamman',
      name: 'Cairo Amman Bank',
      type: AccountType.bank,
      color: 0xFF00A3E0,
      monogram: 'CAB',
    ),
    AccountPreset(
      key: 'zaincash',
      name: 'Zain Cash',
      type: AccountType.wallet,
      color: 0xFF1D1D1B,
      monogram: 'ZC',
    ),
    AccountPreset(
      key: 'orangemoney',
      name: 'Orange Money',
      type: AccountType.wallet,
      color: 0xFFFF7900,
      monogram: 'OM',
    ),
  ];

  /// Philippines (#221).
  static const List<AccountPreset> _ph = [
    AccountPreset(
      key: 'gcash',
      name: 'GCash',
      type: AccountType.wallet,
      color: 0xFF007DFE,
      monogram: 'GC',
    ),
    AccountPreset(
      key: 'maya',
      name: 'Maya',
      type: AccountType.wallet,
      color: 0xFF00A651,
      monogram: 'MY',
      aliases: ['PayMaya'],
    ),
    AccountPreset(
      key: 'bdo',
      name: 'BDO',
      type: AccountType.bank,
      color: 0xFF0033A0,
      monogram: 'BDO',
      aliases: ['BDO Unibank'],
    ),
    AccountPreset(
      key: 'bpi',
      name: 'BPI',
      type: AccountType.bank,
      color: 0xFFB11116,
      monogram: 'BPI',
    ),
    AccountPreset(
      key: 'metrobank',
      name: 'Metrobank',
      type: AccountType.bank,
      color: 0xFF003DA5,
      monogram: 'MB',
    ),
    AccountPreset(
      key: 'landbank',
      name: 'Landbank',
      type: AccountType.bank,
      color: 0xFF008C45,
      monogram: 'LB',
    ),
    AccountPreset(
      key: 'unionbank',
      name: 'UnionBank',
      type: AccountType.bank,
      color: 0xFFF26F21,
      monogram: 'UB',
    ),
    AccountPreset(
      key: 'securitybank',
      name: 'Security Bank',
      type: AccountType.bank,
      color: 0xFF0A5BA8,
      monogram: 'SB',
    ),
    AccountPreset(
      key: 'gotyme',
      name: 'GoTyme Bank',
      type: AccountType.bank,
      color: 0xFF00C2B3,
      monogram: 'GT',
      aliases: ['GoTyme'],
    ),
  ];

  /// Kenya (#221).
  static const List<AccountPreset> _ke = [
    AccountPreset(
      key: 'mpesa',
      name: 'M-Pesa',
      type: AccountType.wallet,
      color: 0xFF00A94F,
      monogram: 'MP',
      aliases: ['MPesa'],
    ),
    AccountPreset(
      key: 'airtelmoney',
      name: 'Airtel Money',
      type: AccountType.wallet,
      color: 0xFFE40000,
      monogram: 'AM',
    ),
    AccountPreset(
      key: 'kcb',
      name: 'KCB',
      type: AccountType.bank,
      color: 0xFF006A4E,
      monogram: 'KCB',
      aliases: ['KCB Bank'],
    ),
    AccountPreset(
      key: 'equity',
      name: 'Equity Bank',
      type: AccountType.bank,
      color: 0xFFA32A29,
      monogram: 'EB',
    ),
    AccountPreset(
      key: 'coopbank',
      name: 'Co-operative Bank',
      type: AccountType.bank,
      color: 0xFF1B9E3E,
      monogram: 'Co-op',
      aliases: ['Co-op Bank'],
    ),
    AccountPreset(
      key: 'ncba',
      name: 'NCBA',
      type: AccountType.bank,
      color: 0xFF0E2D6B,
      monogram: 'NCBA',
    ),
    AccountPreset(
      key: 'absa',
      name: 'Absa Bank',
      type: AccountType.bank,
      color: 0xFFDC0032,
      monogram: 'absa',
      aliases: ['Absa'],
    ),
    AccountPreset(
      key: 'stanbic',
      name: 'Stanbic Bank',
      type: AccountType.bank,
      color: 0xFF0033A1,
      monogram: 'SB',
      aliases: ['Stanbic'],
    ),
  ];

  /// Nigeria (#221).
  static const List<AccountPreset> _ng = [
    AccountPreset(
      key: 'opay',
      name: 'OPay',
      type: AccountType.wallet,
      color: 0xFF1DCF9F,
      monogram: 'OP',
    ),
    AccountPreset(
      key: 'palmpay',
      name: 'PalmPay',
      type: AccountType.wallet,
      color: 0xFF6E2CF4,
      monogram: 'PP',
    ),
    AccountPreset(
      key: 'moniepoint',
      name: 'Moniepoint',
      type: AccountType.wallet,
      color: 0xFF0357EE,
      monogram: 'MP',
    ),
    AccountPreset(
      key: 'kuda',
      name: 'Kuda',
      type: AccountType.bank,
      color: 0xFF40196D,
      monogram: 'K',
    ),
    AccountPreset(
      key: 'accessbank',
      name: 'Access Bank',
      type: AccountType.bank,
      color: 0xFFF58220,
      monogram: 'AB',
    ),
    AccountPreset(
      key: 'gtbank',
      name: 'GTBank',
      type: AccountType.bank,
      color: 0xFFDD4F05,
      monogram: 'GT',
      aliases: ['GTB', 'Guaranty Trust Bank'],
    ),
    AccountPreset(
      key: 'zenith',
      name: 'Zenith Bank',
      type: AccountType.bank,
      color: 0xFFE30613,
      monogram: 'ZB',
    ),
    AccountPreset(
      key: 'firstbank',
      name: 'FirstBank',
      type: AccountType.bank,
      color: 0xFF003B65,
      monogram: 'FB',
      aliases: ['First Bank of Nigeria'],
    ),
    AccountPreset(
      key: 'uba',
      name: 'UBA',
      type: AccountType.bank,
      color: 0xFFD71E28,
      monogram: 'UBA',
      aliases: ['United Bank for Africa'],
    ),
  ];

  /// Tanzania (#221).
  static const List<AccountPreset> _tz = [
    AccountPreset(
      key: 'mpesa',
      name: 'M-Pesa',
      type: AccountType.wallet,
      color: 0xFF00A94F,
      monogram: 'MP',
      aliases: ['MPesa'],
    ),
    AccountPreset(
      key: 'mixx',
      name: 'Mixx by Yas',
      type: AccountType.wallet,
      color: 0xFF00205B,
      monogram: 'Mixx',
      aliases: ['Tigo Pesa'],
    ),
    AccountPreset(
      key: 'airtelmoney',
      name: 'Airtel Money',
      type: AccountType.wallet,
      color: 0xFFE40000,
      monogram: 'AM',
    ),
    AccountPreset(
      key: 'halopesa',
      name: 'HaloPesa',
      type: AccountType.wallet,
      color: 0xFFF7941D,
      monogram: 'HP',
    ),
    AccountPreset(
      key: 'crdb',
      name: 'CRDB Bank',
      type: AccountType.bank,
      color: 0xFF2E7D32,
      monogram: 'CRDB',
      aliases: ['CRDB'],
    ),
    AccountPreset(
      key: 'nmb',
      name: 'NMB Bank',
      type: AccountType.bank,
      color: 0xFF00539F,
      monogram: 'NMB',
    ),
    AccountPreset(
      key: 'nbctz',
      name: 'NBC Bank',
      type: AccountType.bank,
      color: 0xFFC8102E,
      monogram: 'NBC',
    ),
  ];

  /// Singapore (#221).
  static const List<AccountPreset> _sg = [
    AccountPreset(
      key: 'dbs',
      name: 'DBS',
      type: AccountType.bank,
      color: 0xFFED1C24,
      monogram: 'DBS',
    ),
    AccountPreset(
      key: 'posb',
      name: 'POSB',
      type: AccountType.bank,
      color: 0xFF0B4EA2,
      monogram: 'POSB',
    ),
    AccountPreset(
      key: 'ocbc',
      name: 'OCBC',
      type: AccountType.bank,
      color: 0xFFD71920,
      monogram: 'OCBC',
    ),
    AccountPreset(
      key: 'uob',
      name: 'UOB',
      type: AccountType.bank,
      color: 0xFF0B3B8C,
      monogram: 'UOB',
    ),
    AccountPreset(
      key: 'paylah',
      name: 'DBS PayLah!',
      type: AccountType.wallet,
      color: 0xFFE2231A,
      monogram: 'PL',
      aliases: ['PayLah'],
    ),
    AccountPreset(
      key: 'grabpay',
      name: 'GrabPay',
      type: AccountType.wallet,
      color: 0xFF00B14F,
      monogram: 'GP',
    ),
    AccountPreset(
      key: 'trustbank',
      name: 'Trust Bank',
      type: AccountType.bank,
      color: 0xFF1C1C1C,
      monogram: 'T',
    ),
  ];

  /// New Zealand (#221).
  static const List<AccountPreset> _nz = [
    AccountPreset(
      key: 'anz',
      name: 'ANZ',
      type: AccountType.bank,
      color: 0xFF007DBA,
      monogram: 'ANZ',
    ),
    AccountPreset(
      key: 'asb',
      name: 'ASB',
      type: AccountType.bank,
      color: 0xFFFFCC00,
      monogram: 'ASB',
    ),
    AccountPreset(
      key: 'bnz',
      name: 'BNZ',
      type: AccountType.bank,
      color: 0xFF0018A8,
      monogram: 'BNZ',
    ),
    AccountPreset(
      key: 'westpac',
      name: 'Westpac',
      type: AccountType.bank,
      color: 0xFFDA1710,
      monogram: 'WP',
    ),
    AccountPreset(
      key: 'kiwibank',
      name: 'Kiwibank',
      type: AccountType.bank,
      color: 0xFF6CBE45,
      monogram: 'KB',
    ),
  ];

  static const Map<String, List<AccountPreset>> _byCountry = {
    'PK': pakistan,
    'IN': _in,
    'BD': _bd,
    'ID': _id,
    'NP': _np,
    'IQ': _iq,
    'AE': _ae,
    'SA': _sa,
    'QA': _qa,
    'OM': _om,
    'KW': _kw,
    'BH': _bh,
    'GB': _gb,
    'US': _us,
    'CA': _ca,
    'AU': _au,
    'MY': _my,
    'TR': _tr,
    'CN': _cn,
    'EU': _eu,
    'UG': _ug,
    'LK': _lk,
    'AF': _af,
    'EG': _eg,
    'JO': _jo,
    'PH': _ph,
    'KE': _ke,
    'NG': _ng,
    'TZ': _tz,
    'SG': _sg,
    'NZ': _nz,
  };

  /// What the add-account picker offers for [countryCode]: Cash, that
  /// country's banks and wallets, then the international ones.
  static List<AccountPreset> forCountry(String countryCode) => [
    cash,
    ...?_byCountry[countryCode],
    ...international,
  ];

  /// Every preset once, for badges and for matching imported names.
  static final List<AccountPreset> all = [
    cash,
    ...{
      for (final list in [..._byCountry.values, international])
        for (final p in list) p.key: p,
    }.values,
  ];

  static AccountPreset? byKey(String? key) {
    for (final p in all) {
      if (p.key == key) return p;
    }
    return null;
  }

  /// The preset an account's name refers to, if any (#203): the best
  /// [AccountPreset.score]; on a tie, the first listed.
  static AccountPreset? match(String accountName) {
    AccountPreset? best;
    var top = 0;
    for (final p in all) {
      final s = p.score(accountName);
      if (s > top) {
        top = s;
        best = p;
      }
    }
    return best;
  }

  static final _wallet = RegExp(
    r'easy\s?paisa|jazz\s?cash|sada\s?pay|naya\s?pay|upaisa|payoneer|paypal|'
    r'wallet|zindigi|keenu',
    caseSensitive: false,
  );
  static final _bank = RegExp(
    r'\bbank|\bhbl\b|\bubl\b|\bmcb\b|\babl\b|\bnbp\b|\bbop\b|meezan|'
    r'alfalah|askari|faysal|habib|allied|islami|soneri|summit|silk|'
    r'chartered|al\s?baraka|\bjs\b|limited|\bltd\b',
    caseSensitive: false,
  );
  static final _card = RegExp(
    r'\bcard\b|credit|visa|master',
    caseSensitive: false,
  );
  static final _savings = RegExp(
    r'saving|committee|\bbc\b|invest|fund|deposit',
    caseSensitive: false,
  );
  static final _cash = RegExp(
    r'\bcash\b|account|purse|pocket',
    caseSensitive: false,
  );

  /// Best-guess account type from a free-text name (spec 3.3 import rule):
  /// a known preset's type; else wallet brands → wallet, bank words and
  /// Pakistani bank names → bank, card → card, savings / committee →
  /// savings, otherwise cash.
  static AccountType guessType(String accountName) {
    final preset = match(accountName);
    if (preset != null) return preset.type;
    if (_wallet.hasMatch(accountName)) return AccountType.wallet;
    if (_bank.hasMatch(accountName)) return AccountType.bank;
    if (_card.hasMatch(accountName)) return AccountType.card;
    if (_savings.hasMatch(accountName)) return AccountType.savings;
    return AccountType.cash;
  }

  /// Whether a name sounds like a money account at all — used to tell
  /// Hysab Kytab's person "accounts" (Mudassir Bhai) from real ones.
  static bool looksLikeAccount(String name) =>
      match(name) != null ||
      [_wallet, _bank, _card, _savings, _cash].any((r) => r.hasMatch(name));
}
