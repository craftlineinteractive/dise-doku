import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bg.dart';
import 'app_localizations_ca.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_hr.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_it.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sr.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bg'),
    Locale('ca'),
    Locale('cs'),
    Locale('da'),
    Locale('de'),
    Locale('el'),
    Locale('en'),
    Locale('es'),
    Locale('fi'),
    Locale('fr'),
    Locale('hi'),
    Locale('hr'),
    Locale('hu'),
    Locale('it'),
    Locale('nb'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('pt', 'PT'),
    Locale('ro'),
    Locale('ru'),
    Locale('sk'),
    Locale('sr'),
    Locale('sv'),
    Locale('tr'),
    Locale('uk'),
  ];

  /// The app name. It is the same in every language.
  ///
  /// In en, this message translates to:
  /// **'DiceDoku'**
  String get appTitle;

  /// The no button of a confirm dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Closes a dialog.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// The yes button of a confirm dialog.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// Confirms a reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get commonReset;

  /// Tries to load a page again.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// Back arrow tooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// Home button tooltip.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get commonHome;

  /// Moves to the next tutorial step.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// Closes the last tutorial step.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get commonGotIt;

  /// Spoken while a screen loads.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get commonLoading;

  /// Button that plays a rewarded ad.
  ///
  /// In en, this message translates to:
  /// **'Watch ad'**
  String get commonWatchAd;

  /// Toast when the ad layer is still a mock.
  ///
  /// In en, this message translates to:
  /// **'Ad is not connected in this build'**
  String get commonAdPlaying;

  /// Dismisses an offer.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get commonNotNow;

  /// The level title in the game HUD.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String commonLevelTitle(int level);

  /// The big play button on the home screen.
  ///
  /// In en, this message translates to:
  /// **'PLAY'**
  String get homePlay;

  /// Home button that opens the daily reward.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get homeReward;

  /// Home button that opens the shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get homeShop;

  /// Home button that opens the shop's remove ads item.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get homeNoAds;

  /// Settings button tooltip on the home screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeSettings;

  /// Countdown until the next heart comes back.
  ///
  /// In en, this message translates to:
  /// **'Next heart in {time}'**
  String homeNextHeartIn(String time);

  /// Toast shown on the first back press on home.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get homeExitHint;

  /// Settings page title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Music switch label.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get settingsMusic;

  /// Sound effects switch label.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get settingsSfx;

  /// Vibration switch label.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get settingsHaptics;

  /// Vibration switch subtitle.
  ///
  /// In en, this message translates to:
  /// **'Vibrate on taps and matches'**
  String get settingsHapticsSub;

  /// Reduce motion switch label.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get settingsReduceMotion;

  /// Reduce motion switch subtitle.
  ///
  /// In en, this message translates to:
  /// **'Skip page entrance animations'**
  String get settingsReduceMotionSub;

  /// Restores store purchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get settingsRestore;

  /// Privacy policy row.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacy;

  /// Row that opens the AdMob privacy options form.
  ///
  /// In en, this message translates to:
  /// **'Privacy settings'**
  String get settingsPrivacyOptions;

  /// Non-dismissable message while a rewarded ad loads.
  ///
  /// In en, this message translates to:
  /// **'Loading ad...'**
  String get adLoading;

  /// Toast when a rewarded ad did not return a reward.
  ///
  /// In en, this message translates to:
  /// **'Ad not available, try again later'**
  String get toastAdNotAvailable;

  /// Privacy policy dialog title.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacyTitle;

  /// Placeholder privacy text.
  ///
  /// In en, this message translates to:
  /// **'Mock policy text. The real policy page is added in a later step.'**
  String get settingsPrivacyBody;

  /// Terms of service row.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get settingsTerms;

  /// Terms dialog title.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get settingsTermsTitle;

  /// Placeholder terms text.
  ///
  /// In en, this message translates to:
  /// **'Mock terms text. The real terms page is added in a later step.'**
  String get settingsTermsBody;

  /// Opens the store rating.
  ///
  /// In en, this message translates to:
  /// **'Rate the game'**
  String get settingsRate;

  /// Reset progress button.
  ///
  /// In en, this message translates to:
  /// **'Reset progress'**
  String get settingsResetProgress;

  /// Reset confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Reset progress?'**
  String get settingsResetTitle;

  /// Reset confirmation body.
  ///
  /// In en, this message translates to:
  /// **'Mock reset. All mock coins, hearts and stars return to the starting values.'**
  String get settingsResetBody;

  /// Opens the language picker.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Title of the language picker sheet.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get settingsLanguageTitle;

  /// The picker option that follows the phone language.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get settingsLanguageSystem;

  /// Toast after a language is picked.
  ///
  /// In en, this message translates to:
  /// **'Language changed'**
  String get settingsLanguageChanged;

  /// Title of the dialog that offers a hint for an ad.
  ///
  /// In en, this message translates to:
  /// **'Free hint used'**
  String get hintFreeUsedTitle;

  /// Body of the dialog that offers a hint for an ad.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad to get one more hint on this level.'**
  String get hintFreeUsedBody;

  /// Toast after a hint die lands on the board.
  ///
  /// In en, this message translates to:
  /// **'Hint placed'**
  String get hintUnlocked;

  /// Spoken label on a booster that costs nothing this time.
  ///
  /// In en, this message translates to:
  /// **'Free use'**
  String get boosterFreeUse;

  /// Version label at the bottom of settings.
  ///
  /// In en, this message translates to:
  /// **'DiceDoku v1.0.0 (mock)'**
  String get settingsVersion;

  /// Credits page title.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get creditsTitle;

  /// Shown when the credits file fails to load.
  ///
  /// In en, this message translates to:
  /// **'Could not load credits'**
  String get creditsErrorTitle;

  /// Explains the credits load failure.
  ///
  /// In en, this message translates to:
  /// **'The credits file is missing or unreadable.'**
  String get creditsErrorBody;

  /// Shop page title.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopTitle;

  /// Shop tab with coin packs.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get shopTabCoins;

  /// Shop tab with booster bundles.
  ///
  /// In en, this message translates to:
  /// **'Boosters'**
  String get shopTabBoosters;

  /// Shop tab with remove ads and hearts.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get shopTabSpecial;

  /// Restore purchases button in the shop.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get shopRestore;

  /// Corner badge on the best shop offer.
  ///
  /// In en, this message translates to:
  /// **'BEST VALUE'**
  String get shopBadgeBest;

  /// Corner badge with a discount.
  ///
  /// In en, this message translates to:
  /// **'-30%'**
  String get shopBadgeDiscount;

  /// Coin pack title.
  ///
  /// In en, this message translates to:
  /// **'500 coins'**
  String get shopCoins500Title;

  /// Coin pack subtitle.
  ///
  /// In en, this message translates to:
  /// **'A small pouch'**
  String get shopCoins500Sub;

  /// Coin pack title.
  ///
  /// In en, this message translates to:
  /// **'1,500 coins'**
  String get shopCoins1500Title;

  /// Coin pack subtitle.
  ///
  /// In en, this message translates to:
  /// **'Plus 200 bonus'**
  String get shopCoins1500Sub;

  /// Coin pack title.
  ///
  /// In en, this message translates to:
  /// **'4,000 coins'**
  String get shopCoins4000Title;

  /// Coin pack subtitle.
  ///
  /// In en, this message translates to:
  /// **'Plus 800 bonus'**
  String get shopCoins4000Sub;

  /// Booster bundle title.
  ///
  /// In en, this message translates to:
  /// **'5 hints'**
  String get shopHintsTitle;

  /// Booster bundle subtitle.
  ///
  /// In en, this message translates to:
  /// **'Reveal a die'**
  String get shopHintsSub;

  /// Booster bundle title.
  ///
  /// In en, this message translates to:
  /// **'3 clear decoys'**
  String get shopClearTitle;

  /// Booster bundle subtitle.
  ///
  /// In en, this message translates to:
  /// **'Remove wrong dice'**
  String get shopClearSub;

  /// Remove ads product title.
  ///
  /// In en, this message translates to:
  /// **'Remove ads'**
  String get shopNoAdsTitle;

  /// Remove ads product subtitle.
  ///
  /// In en, this message translates to:
  /// **'Play without breaks'**
  String get shopNoAdsSub;

  /// Hearts product title.
  ///
  /// In en, this message translates to:
  /// **'Unlimited hearts'**
  String get shopHeartsTitle;

  /// Hearts product subtitle.
  ///
  /// In en, this message translates to:
  /// **'7 days of retries'**
  String get shopHeartsSub;

  /// A price paid in coins.
  ///
  /// In en, this message translates to:
  /// **'{coins} coins'**
  String shopPriceCoins(int coins);

  /// Daily reward dialog title.
  ///
  /// In en, this message translates to:
  /// **'Daily reward'**
  String get rewardDailyTitle;

  /// Explains the daily reward.
  ///
  /// In en, this message translates to:
  /// **'Come back every day for a bigger reward.'**
  String get rewardDailyIntro;

  /// Title of the reward dialog after a claim.
  ///
  /// In en, this message translates to:
  /// **'Day {day} reward'**
  String rewardDayTitle(int day);

  /// Claims a daily reward that is not coins.
  ///
  /// In en, this message translates to:
  /// **'Claim reward'**
  String get rewardClaimReward;

  /// Claims today's reward.
  ///
  /// In en, this message translates to:
  /// **'Claim {amount}'**
  String rewardClaim(int amount);

  /// Shown when today's reward is already claimed.
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow'**
  String get rewardComeBack;

  /// A day cell in the reward calendar.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String rewardDay(int day);

  /// Spoken claimed day cell.
  ///
  /// In en, this message translates to:
  /// **'Day {day}, claimed'**
  String rewardDayClaimed(int day);

  /// Spoken day cell for today.
  ///
  /// In en, this message translates to:
  /// **'Day {day}, today, {amount} coins'**
  String rewardDayToday(int day, int amount);

  /// Spoken locked day cell.
  ///
  /// In en, this message translates to:
  /// **'Day {day}, locked'**
  String rewardDayLocked(int day);

  /// Leaving the level confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Leave level?'**
  String get gameLeaveTitle;

  /// Leaving the level confirmation body.
  ///
  /// In en, this message translates to:
  /// **'Your progress in this level will be lost.'**
  String get gameLeaveBody;

  /// Confirms leaving the level.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get gameLeaveConfirm;

  /// Restart confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Restart level?'**
  String get gameRestartTitle;

  /// Restart confirmation body.
  ///
  /// In en, this message translates to:
  /// **'You will lose a heart. (Mock: no heart is spent.)'**
  String get gameRestartBody;

  /// Confirms a restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get gameRestartConfirm;

  /// Restart button tooltip in the HUD.
  ///
  /// In en, this message translates to:
  /// **'Restart level'**
  String get gameRestartTooltip;

  /// Small caption under the moves number.
  ///
  /// In en, this message translates to:
  /// **'MOVES'**
  String get gameMovesCaption;

  /// Spoken moves count.
  ///
  /// In en, this message translates to:
  /// **'{count} moves left'**
  String gameMovesLeft(int count);

  /// Spoken state of an unlimited level.
  ///
  /// In en, this message translates to:
  /// **'Unlimited moves'**
  String get gameUnlimitedMoves;

  /// Spoken hearts count.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} hearts left'**
  String gameHeartsLeft(int count, int max);

  /// Spoken state when hearts are unlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited hearts'**
  String get gameUnlimitedHearts;

  /// Toast after tapping a locked booster.
  ///
  /// In en, this message translates to:
  /// **'Unlocks at level {level}'**
  String gameUnlocksAtLevel(int level);

  /// Toast after a booster worked.
  ///
  /// In en, this message translates to:
  /// **'{booster} used'**
  String gameBoosterUsed(String booster);

  /// Hint that asks for a die back.
  ///
  /// In en, this message translates to:
  /// **'Take this die back'**
  String get gameHintTakeBack;

  /// First tutorial step.
  ///
  /// In en, this message translates to:
  /// **'Tap a die, then an empty cell to place it.'**
  String get gameTutorialPlace;

  /// Second tutorial step.
  ///
  /// In en, this message translates to:
  /// **'Stuck? Boosters help you out of a corner.'**
  String get gameTutorialBoosters;

  /// Hint booster label.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get boosterHint;

  /// Undo booster label.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get boosterUndo;

  /// Clear decoys booster label.
  ///
  /// In en, this message translates to:
  /// **'Clear Decoys'**
  String get boosterClearDecoys;

  /// Reveal booster label.
  ///
  /// In en, this message translates to:
  /// **'Reveal'**
  String get boosterReveal;

  /// Badge on a locked booster, for example Lv12.
  ///
  /// In en, this message translates to:
  /// **'Lv{level}'**
  String boosterLockBadge(int level);

  /// Win dialog title.
  ///
  /// In en, this message translates to:
  /// **'Level complete!'**
  String get dialogWinTitle;

  /// Lose dialog title.
  ///
  /// In en, this message translates to:
  /// **'Out of moves'**
  String get dialogLoseTitle;

  /// No hearts dialog title.
  ///
  /// In en, this message translates to:
  /// **'Out of hearts'**
  String get dialogNoHeartsTitle;

  /// Title when a booster has no uses left.
  ///
  /// In en, this message translates to:
  /// **'No {booster} left'**
  String dialogBoosterEmptyTitle(String booster);

  /// Body when a booster has no uses left.
  ///
  /// In en, this message translates to:
  /// **'You have no {booster} left.'**
  String dialogBoosterEmptyBody(String booster);

  /// Stat label in the win dialog.
  ///
  /// In en, this message translates to:
  /// **'MOVES'**
  String get winMoves;

  /// Stat label for the par moves.
  ///
  /// In en, this message translates to:
  /// **'PAR'**
  String get winPar;

  /// Goes to the next level.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get winNextLevel;

  /// Spoken label of the next level button.
  ///
  /// In en, this message translates to:
  /// **'Next level, level {level}'**
  String winNextLevelSemantics(int level);

  /// Rewarded ad for double coins.
  ///
  /// In en, this message translates to:
  /// **'x2 coins · Ad'**
  String get winDoubleCoins;

  /// Spoken label of the double coins button.
  ///
  /// In en, this message translates to:
  /// **'Double coins with a rewarded ad'**
  String get winDoubleCoinsSemantics;

  /// Replay button tooltip in the win dialog.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get winReplay;

  /// Retry button in the lose dialog.
  ///
  /// In en, this message translates to:
  /// **'Retry · 1 heart'**
  String get loseRetry;

  /// Extra moves button in the lose dialog.
  ///
  /// In en, this message translates to:
  /// **'+3 moves · Watch ad'**
  String get loseExtraMoves;

  /// Spoken label of the extra moves button.
  ///
  /// In en, this message translates to:
  /// **'Get three extra moves with a rewarded ad'**
  String get loseExtraMovesSemantics;

  /// Watch an ad for one more booster.
  ///
  /// In en, this message translates to:
  /// **'Watch ad · +1'**
  String get buttonWatchAdPlusOne;

  /// Buy a booster with coins.
  ///
  /// In en, this message translates to:
  /// **'Buy · {coins} coins'**
  String buttonBuyCoins(int coins);

  /// Countdown in the no hearts dialog.
  ///
  /// In en, this message translates to:
  /// **'Next heart in {time}'**
  String noHeartsNextIn(String time);

  /// Refill hearts with coins.
  ///
  /// In en, this message translates to:
  /// **'Refill · {cost}'**
  String noHeartsRefill(int cost);

  /// Fallback countdown text.
  ///
  /// In en, this message translates to:
  /// **'Next heart in 12:00'**
  String get noHeartsDefaultTimer;

  /// Refused action: locked die.
  ///
  /// In en, this message translates to:
  /// **'That die is locked'**
  String get rejectLocked;

  /// Refused action: no die of that value.
  ///
  /// In en, this message translates to:
  /// **'No dice of that value left'**
  String get rejectNoDice;

  /// Refused action: out of moves.
  ///
  /// In en, this message translates to:
  /// **'No moves left'**
  String get rejectNoMoves;

  /// Refused action: nothing to undo.
  ///
  /// In en, this message translates to:
  /// **'Nothing to undo'**
  String get rejectNothingToUndo;

  /// Refused action: no decoys.
  ///
  /// In en, this message translates to:
  /// **'No decoys to clear'**
  String get rejectNoDecoys;

  /// Refused action: reveal with no hidden clue.
  ///
  /// In en, this message translates to:
  /// **'All clues are visible'**
  String get rejectAllCluesVisible;

  /// Refused action: no hint found.
  ///
  /// In en, this message translates to:
  /// **'No hint available'**
  String get rejectNoHint;

  /// Refused action: the player tried to move or replace a hint die.
  ///
  /// In en, this message translates to:
  /// **'A hint die stays where it is'**
  String get rejectHintDie;

  /// Placeholder toast for ad buttons.
  ///
  /// In en, this message translates to:
  /// **'Ad flow not connected yet'**
  String get toastAdNotConnected;

  /// Placeholder toast for shop buttons.
  ///
  /// In en, this message translates to:
  /// **'Shop not connected yet'**
  String get toastShopNotConnected;

  /// Placeholder toast for store calls.
  ///
  /// In en, this message translates to:
  /// **'Store not connected yet'**
  String get toastStoreNotConnected;

  /// Placeholder toast for a purchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase flow not connected yet'**
  String get toastPurchaseNotConnected;

  /// Placeholder toast for the rating row.
  ///
  /// In en, this message translates to:
  /// **'Store rating is not connected yet'**
  String get toastRatingNotConnected;

  /// Toast after the mock reset.
  ///
  /// In en, this message translates to:
  /// **'Mock progress reset'**
  String get toastMockReset;

  /// Spoken die.
  ///
  /// In en, this message translates to:
  /// **'Die {value}'**
  String dieNormal(int value);

  /// Spoken locked die.
  ///
  /// In en, this message translates to:
  /// **'Die {value}, locked'**
  String dieLocked(int value);

  /// Spoken decoy die.
  ///
  /// In en, this message translates to:
  /// **'Decoy die {value}'**
  String dieDecoy(int value);

  /// Spoken used-up tray die.
  ///
  /// In en, this message translates to:
  /// **'Die {value}, used up'**
  String dieUsedUp(int value);

  /// Spoken tray die with its count.
  ///
  /// In en, this message translates to:
  /// **'Die {value}, {count} left'**
  String trayDieLeft(int value, int count);

  /// Spoken reusable tray die.
  ///
  /// In en, this message translates to:
  /// **'Die {value}, reusable'**
  String trayDieReusable(int value);

  /// Spoken empty board cell.
  ///
  /// In en, this message translates to:
  /// **'Row {row}, column {column}, empty'**
  String boardCellEmpty(int row, int column);

  /// Spoken board cell with a die.
  ///
  /// In en, this message translates to:
  /// **'Row {row}, column {column}, die {value}'**
  String boardCellDie(int row, int column, int value);

  /// Spoken board cell with a locked die.
  ///
  /// In en, this message translates to:
  /// **'Row {row}, column {column}, die {value}, locked'**
  String boardCellDieLocked(int row, int column, int value);

  /// Spoken row clue that is not matched.
  ///
  /// In en, this message translates to:
  /// **'Row {row}, target {target}, current {current}, not matched'**
  String clueRowNotMatched(int row, int target, int current);

  /// Spoken row clue that is matched.
  ///
  /// In en, this message translates to:
  /// **'Row {row}, target {target}, current {current}, matched'**
  String clueRowMatched(int row, int target, int current);

  /// Spoken row clue past its target.
  ///
  /// In en, this message translates to:
  /// **'Row {row}, target {target}, current {current}, over target'**
  String clueRowOver(int row, int target, int current);

  /// Spoken row clue under its target.
  ///
  /// In en, this message translates to:
  /// **'Row {row}, target {target}, current {current}, under target'**
  String clueRowUnder(int row, int target, int current);

  /// Spoken hidden row clue.
  ///
  /// In en, this message translates to:
  /// **'Row {row}, hidden clue'**
  String clueRowHidden(int row);

  /// Spoken column clue that is not matched.
  ///
  /// In en, this message translates to:
  /// **'Column {column}, target {target}, current {current}, not matched'**
  String clueColumnNotMatched(int column, int target, int current);

  /// Spoken column clue that is matched.
  ///
  /// In en, this message translates to:
  /// **'Column {column}, target {target}, current {current}, matched'**
  String clueColumnMatched(int column, int target, int current);

  /// Spoken column clue past its target.
  ///
  /// In en, this message translates to:
  /// **'Column {column}, target {target}, current {current}, over target'**
  String clueColumnOver(int column, int target, int current);

  /// Spoken column clue under its target.
  ///
  /// In en, this message translates to:
  /// **'Column {column}, target {target}, current {current}, under target'**
  String clueColumnUnder(int column, int target, int current);

  /// Spoken hidden column clue.
  ///
  /// In en, this message translates to:
  /// **'Column {column}, hidden clue'**
  String clueColumnHidden(int column);

  /// Spoken star rating.
  ///
  /// In en, this message translates to:
  /// **'{value} of {max} stars'**
  String starsSemantics(int value, int max);

  /// Spoken coin count.
  ///
  /// In en, this message translates to:
  /// **'{value} coins'**
  String coinsSemantics(int value);

  /// Button that opens the shop to buy coins.
  ///
  /// In en, this message translates to:
  /// **'Add coins'**
  String get addCoins;

  /// Close button tooltip on dialogs.
  ///
  /// In en, this message translates to:
  /// **'Close dialog'**
  String get closeDialog;

  /// Small capsule on a new feature chip.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get featureNew;

  /// Name of the limited moves feature.
  ///
  /// In en, this message translates to:
  /// **'Limited moves'**
  String get featureLimitedMoves;

  /// Name of the decoy dice feature.
  ///
  /// In en, this message translates to:
  /// **'Decoys'**
  String get featureDecoys;

  /// Name of the chest feature.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get featureChest;

  /// Name of the clear decoys feature.
  ///
  /// In en, this message translates to:
  /// **'Clear Decoys'**
  String get featureClearDecoys;

  /// Name of the reveal feature.
  ///
  /// In en, this message translates to:
  /// **'Reveal'**
  String get featureReveal;

  /// Speech bubble of the forced level 12 tutorial.
  ///
  /// In en, this message translates to:
  /// **'Clear Decoys removes the wrong dice. Try it now, it is free.'**
  String get gameClearDecoysTutorial;

  /// Word under the huge level number on the completed screen.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get levelCompleteWord;

  /// Starts the next level from the completed screen.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get levelContinue;

  /// End of the game after the last level.
  ///
  /// In en, this message translates to:
  /// **'All levels completed'**
  String get allLevelsCompleted;

  /// Title of the chest card.
  ///
  /// In en, this message translates to:
  /// **'A chest every 10 levels'**
  String get chestEveryTen;

  /// Chest card before the feature starts.
  ///
  /// In en, this message translates to:
  /// **'Chest unlocks at level {level}'**
  String chestLocked(int level);

  /// Progress text of the chest bar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 level to the chest} other{{count} levels to the chest}}'**
  String chestLevelsToChest(int count);

  /// The chest is ready.
  ///
  /// In en, this message translates to:
  /// **'Tap to open'**
  String get chestTapToOpen;

  /// Title of the reward dialog after a chest opens.
  ///
  /// In en, this message translates to:
  /// **'Chest reward'**
  String get chestTitle;

  /// Toast after the player resets progress.
  ///
  /// In en, this message translates to:
  /// **'Progress reset'**
  String get toastProgressReset;

  /// Toast when the player cannot pay in coins.
  ///
  /// In en, this message translates to:
  /// **'Not enough coins'**
  String get toastNotEnoughCoins;

  /// Shown in the no-hearts dialog when a heart is available.
  ///
  /// In en, this message translates to:
  /// **'A heart is back'**
  String get noHeartsReady;

  /// Subtitle of the 1,500 coin pack.
  ///
  /// In en, this message translates to:
  /// **'A big pouch'**
  String get shopCoins1500PackSub;

  /// Subtitle of the 4,000 coin pack.
  ///
  /// In en, this message translates to:
  /// **'A huge pouch'**
  String get shopCoins4000PackSub;

  /// Title of the booster bundle product.
  ///
  /// In en, this message translates to:
  /// **'Booster bundle'**
  String get shopBoosterBundleTitle;

  /// Subtitle of the booster bundle product.
  ///
  /// In en, this message translates to:
  /// **'Undo, Clear Decoys and Reveal'**
  String get shopBoosterBundleSub;

  /// Subtitle of the 24 hour unlimited hearts product.
  ///
  /// In en, this message translates to:
  /// **'24 hours of retries'**
  String get shopHearts24hSub;

  /// Reward summary for a coin pack.
  ///
  /// In en, this message translates to:
  /// **'+{amount} coins'**
  String shopRewardCoins(String amount);

  /// Reward summary for the booster bundle.
  ///
  /// In en, this message translates to:
  /// **'+{undo} Undo, +{clear} Clear Decoys, +{reveal} Reveal'**
  String shopRewardBoosters(String undo, String clear, String reveal);

  /// Reward summary for remove ads.
  ///
  /// In en, this message translates to:
  /// **'No banner or full-screen ads'**
  String get shopRewardNoAds;

  /// Reward summary for unlimited hearts.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours of unlimited hearts'**
  String shopRewardHearts(String hours);

  /// Title of the reward dialog after a purchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase complete'**
  String get shopRewardTitle;

  /// Claim button of the purchase reward dialog.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get shopRewardClaim;

  /// Compact reward amount in the booster bundle dialog.
  ///
  /// In en, this message translates to:
  /// **'+{undo} / +{clear} / +{reveal}'**
  String shopBoosterRewardAmount(String undo, String clear, String reveal);

  /// Toast after remove ads is granted.
  ///
  /// In en, this message translates to:
  /// **'Ads removed'**
  String get shopNoAdsActive;

  /// Toast after unlimited hearts are granted.
  ///
  /// In en, this message translates to:
  /// **'Unlimited hearts for 24 hours'**
  String get shopUnlimitedHeartsActive;

  /// Toast when a purchase fails.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed. Try again.'**
  String get shopPurchaseFailed;

  /// Toast when the purchase grant could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Could not save the purchase. Try again.'**
  String get shopPurchaseSaveFailed;

  /// Toast when receipt verification fails.
  ///
  /// In en, this message translates to:
  /// **'Could not verify the purchase.'**
  String get shopPurchaseVerifyFailed;

  /// Flat panel title when the store cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'Store not available'**
  String get shopStoreUnavailable;

  /// Flat panel body when the store cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get shopStoreUnavailableBody;

  /// Loading message while store products load.
  ///
  /// In en, this message translates to:
  /// **'Loading products...'**
  String get shopLoading;

  /// Product state while a purchase is pending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment'**
  String get shopWaitingForPayment;

  /// Label on an owned product.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get shopOwned;

  /// Label on a product missing from the store.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get shopNotAvailable;

  /// Restore button label while restoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring...'**
  String get shopRestoring;

  /// Toast after a restore found items.
  ///
  /// In en, this message translates to:
  /// **'Restored {count} items'**
  String shopRestoreDone(String count);

  /// Toast when restore finds nothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to restore'**
  String get shopRestoreNothing;

  /// Toast when restore fails.
  ///
  /// In en, this message translates to:
  /// **'Could not restore purchases'**
  String get shopRestoreFailed;

  /// Button label while a purchase is starting.
  ///
  /// In en, this message translates to:
  /// **'Buying...'**
  String get shopBuying;

  /// Home button that opens the level map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get homeMap;

  /// Title in the map header. {n} is the section number from 1 to 100.
  ///
  /// In en, this message translates to:
  /// **'Section {n}'**
  String mapSectionTitle(int n);

  /// How many levels of the visible section are completed.
  ///
  /// In en, this message translates to:
  /// **'{done}/100'**
  String mapProgress(int done);

  /// How many lucky spots of the visible section are found.
  ///
  /// In en, this message translates to:
  /// **'{found}/3'**
  String mapLuckyProgress(int found);

  /// Spoken label of a lucky spot on the map.
  ///
  /// In en, this message translates to:
  /// **'Lucky spot'**
  String get mapLuckySpot;

  /// Toast after the last lucky spot of a section is found.
  ///
  /// In en, this message translates to:
  /// **'All lucky spots found!'**
  String get mapLuckyAllFound;

  /// Toast after tapping a locked map node. {n} is the current level.
  ///
  /// In en, this message translates to:
  /// **'Complete level {n} first'**
  String mapCompleteFirst(int n);

  /// Button in the level start sheet.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get mapPlay;

  /// Title of the dialog before starting another level from the map.
  ///
  /// In en, this message translates to:
  /// **'Leave your current level progress?'**
  String get mapLeaveProgressTitle;

  /// Body of the dialog before starting another level from the map.
  ///
  /// In en, this message translates to:
  /// **'Your saved progress on level {level} will be lost.'**
  String mapLeaveProgressBody(int level);

  /// Tooltip of the floating button that scrolls to the current level.
  ///
  /// In en, this message translates to:
  /// **'Go to current level'**
  String get mapGoToCurrent;

  /// Spoken level number on the map.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String mapNodeLevel(int level);

  /// Spoken locked map node.
  ///
  /// In en, this message translates to:
  /// **'Level {level}, locked'**
  String mapNodeLocked(int level);

  /// Spoken current map node.
  ///
  /// In en, this message translates to:
  /// **'Level {level}, current level'**
  String mapNodeCurrent(int level);

  /// Spoken completed map node.
  ///
  /// In en, this message translates to:
  /// **'Level {level}, {stars} stars'**
  String mapNodeCompleted(int level, int stars);

  /// Name of map theme 1.
  ///
  /// In en, this message translates to:
  /// **'Sunny Meadow'**
  String get mapThemeSunnyMeadow;

  /// Name of map theme 2.
  ///
  /// In en, this message translates to:
  /// **'Sandy Shore'**
  String get mapThemeSandyShore;

  /// Name of map theme 3.
  ///
  /// In en, this message translates to:
  /// **'Pine Forest'**
  String get mapThemePineForest;

  /// Name of map theme 4.
  ///
  /// In en, this message translates to:
  /// **'Snowy Peaks'**
  String get mapThemeSnowyPeaks;

  /// Name of map theme 5.
  ///
  /// In en, this message translates to:
  /// **'Desert Dunes'**
  String get mapThemeDesertDunes;

  /// Name of map theme 6.
  ///
  /// In en, this message translates to:
  /// **'Cherry Garden'**
  String get mapThemeCherryGarden;

  /// Name of map theme 7.
  ///
  /// In en, this message translates to:
  /// **'Cloud Kingdom'**
  String get mapThemeCloudKingdom;

  /// Name of map theme 8.
  ///
  /// In en, this message translates to:
  /// **'Crystal Caves'**
  String get mapThemeCrystalCaves;

  /// Name of map theme 9.
  ///
  /// In en, this message translates to:
  /// **'Autumn Hills'**
  String get mapThemeAutumnHills;

  /// Name of map theme 10.
  ///
  /// In en, this message translates to:
  /// **'Night Sky'**
  String get mapThemeNightSky;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bg',
    'ca',
    'cs',
    'da',
    'de',
    'el',
    'en',
    'es',
    'fi',
    'fr',
    'hi',
    'hr',
    'hu',
    'it',
    'nb',
    'nl',
    'pl',
    'pt',
    'ro',
    'ru',
    'sk',
    'sr',
    'sv',
    'tr',
    'uk',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
          case 'PT':
            return AppLocalizationsPtPt();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bg':
      return AppLocalizationsBg();
    case 'ca':
      return AppLocalizationsCa();
    case 'cs':
      return AppLocalizationsCs();
    case 'da':
      return AppLocalizationsDa();
    case 'de':
      return AppLocalizationsDe();
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fi':
      return AppLocalizationsFi();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'hr':
      return AppLocalizationsHr();
    case 'hu':
      return AppLocalizationsHu();
    case 'it':
      return AppLocalizationsIt();
    case 'nb':
      return AppLocalizationsNb();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
    case 'sr':
      return AppLocalizationsSr();
    case 'sv':
      return AppLocalizationsSv();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
