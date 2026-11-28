import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Legia Gym Tracker'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get navWorkouts;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @compare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compare;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Error: {details}'**
  String genericError(Object details);

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @enterPositiveNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number greater than 0'**
  String get enterPositiveNumber;

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'In {days, plural, =1{1 day} other{{days} days}}'**
  String inDays(int days);

  /// No description provided for @muscleChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get muscleChest;

  /// No description provided for @muscleBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get muscleBack;

  /// No description provided for @muscleShoulders.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get muscleShoulders;

  /// No description provided for @muscleBiceps.
  ///
  /// In en, this message translates to:
  /// **'Biceps'**
  String get muscleBiceps;

  /// No description provided for @muscleTriceps.
  ///
  /// In en, this message translates to:
  /// **'Triceps'**
  String get muscleTriceps;

  /// No description provided for @muscleLegs.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get muscleLegs;

  /// No description provided for @muscleAbs.
  ///
  /// In en, this message translates to:
  /// **'Abs'**
  String get muscleAbs;

  /// No description provided for @muscleForearms.
  ///
  /// In en, this message translates to:
  /// **'Forearms'**
  String get muscleForearms;

  /// No description provided for @muscleCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get muscleCardio;

  /// No description provided for @equipMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get equipMachine;

  /// No description provided for @equipDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Dumbbells'**
  String get equipDumbbell;

  /// No description provided for @equipBarbell.
  ///
  /// In en, this message translates to:
  /// **'Barbell'**
  String get equipBarbell;

  /// No description provided for @equipCable.
  ///
  /// In en, this message translates to:
  /// **'Cable machine'**
  String get equipCable;

  /// No description provided for @equipBodyweight.
  ///
  /// In en, this message translates to:
  /// **'Bodyweight'**
  String get equipBodyweight;

  /// No description provided for @equipCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio equipment'**
  String get equipCardio;

  /// No description provided for @equipOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get equipOther;

  /// No description provided for @recordMaxWeight.
  ///
  /// In en, this message translates to:
  /// **'Heaviest weight'**
  String get recordMaxWeight;

  /// No description provided for @recordE1rm.
  ///
  /// In en, this message translates to:
  /// **'Est. 1RM'**
  String get recordE1rm;

  /// No description provided for @recordMaxReps.
  ///
  /// In en, this message translates to:
  /// **'Most reps'**
  String get recordMaxReps;

  /// No description provided for @recordSetVolume.
  ///
  /// In en, this message translates to:
  /// **'Best set volume'**
  String get recordSetVolume;

  /// No description provided for @trendImproved.
  ///
  /// In en, this message translates to:
  /// **'Improved'**
  String get trendImproved;

  /// No description provided for @trendMaintained.
  ///
  /// In en, this message translates to:
  /// **'Maintained'**
  String get trendMaintained;

  /// No description provided for @trendDecreased.
  ///
  /// In en, this message translates to:
  /// **'Decreased'**
  String get trendDecreased;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @quickStart.
  ///
  /// In en, this message translates to:
  /// **'Quick Start'**
  String get quickStart;

  /// No description provided for @quickStartHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a template or start empty'**
  String get quickStartHint;

  /// No description provided for @resumeWorkout.
  ///
  /// In en, this message translates to:
  /// **'Resume workout'**
  String get resumeWorkout;

  /// No description provided for @startNamed.
  ///
  /// In en, this message translates to:
  /// **'Start {name}'**
  String startNamed(Object name);

  /// No description provided for @scheduledForToday.
  ///
  /// In en, this message translates to:
  /// **'Scheduled for today'**
  String get scheduledForToday;

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreak;

  /// No description provided for @longestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get longestStreak;

  /// No description provided for @workoutsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Workouts this week'**
  String get workoutsThisWeek;

  /// No description provided for @volumeThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Volume this week'**
  String get volumeThisWeek;

  /// No description provided for @nextWorkout.
  ///
  /// In en, this message translates to:
  /// **'Next workout'**
  String get nextWorkout;

  /// No description provided for @noScheduleShort.
  ///
  /// In en, this message translates to:
  /// **'Set up your weekly training schedule'**
  String get noScheduleShort;

  /// No description provided for @recentWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Recent workouts'**
  String get recentWorkouts;

  /// No description provided for @personalRecords.
  ///
  /// In en, this message translates to:
  /// **'Personal records'**
  String get personalRecords;

  /// No description provided for @noRecordsShort.
  ///
  /// In en, this message translates to:
  /// **'Your records will appear here after your first workouts.'**
  String get noRecordsShort;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Legia Gym Tracker'**
  String get welcomeTitle;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Start your first workout to begin tracking progress.'**
  String get welcomeMessage;

  /// No description provided for @welcomeNoTemplates.
  ///
  /// In en, this message translates to:
  /// **'Create a workout template (e.g. Push Day) so every gym visit starts with one tap.'**
  String get welcomeNoTemplates;

  /// No description provided for @streakValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 workout streak} other{{count} workout streak}}'**
  String streakValue(int count);

  /// No description provided for @workoutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get workoutsTitle;

  /// No description provided for @myTemplates.
  ///
  /// In en, this message translates to:
  /// **'My templates'**
  String get myTemplates;

  /// No description provided for @newTemplate.
  ///
  /// In en, this message translates to:
  /// **'New template'**
  String get newTemplate;

  /// No description provided for @editTemplate.
  ///
  /// In en, this message translates to:
  /// **'Edit template'**
  String get editTemplate;

  /// No description provided for @createTemplate.
  ///
  /// In en, this message translates to:
  /// **'Create template'**
  String get createTemplate;

  /// No description provided for @addStarterTemplates.
  ///
  /// In en, this message translates to:
  /// **'Add starter templates (Push / Pull / Legs / Full Body)'**
  String get addStarterTemplates;

  /// No description provided for @starterTemplatesCreated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Starter templates already exist} =1{1 template created} other{{count} templates created}}'**
  String starterTemplatesCreated(int count);

  /// No description provided for @noTemplatesTitle.
  ///
  /// In en, this message translates to:
  /// **'No templates yet'**
  String get noTemplatesTitle;

  /// No description provided for @noTemplatesMessage.
  ///
  /// In en, this message translates to:
  /// **'Templates hold your exercises, sets and reps so you never set up a workout twice.'**
  String get noTemplatesMessage;

  /// No description provided for @templateName.
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get templateName;

  /// No description provided for @templateNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Push Day'**
  String get templateNameHint;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @templateNeedsExercise.
  ///
  /// In en, this message translates to:
  /// **'Add at least one exercise'**
  String get templateNeedsExercise;

  /// No description provided for @templateDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Template duplicated'**
  String get templateDuplicated;

  /// No description provided for @copyOf.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String copyOf(Object name);

  /// No description provided for @deleteTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete template?'**
  String get deleteTemplateTitle;

  /// No description provided for @deleteTemplateMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be deleted. Your workout history is kept.'**
  String deleteTemplateMessage(Object name);

  /// No description provided for @noExercisesInTemplate.
  ///
  /// In en, this message translates to:
  /// **'No exercises'**
  String get noExercisesInTemplate;

  /// No description provided for @noExercisesInTemplateHint.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add exercises\" and drag to reorder.'**
  String get noExercisesInTemplateHint;

  /// No description provided for @exercisesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 exercise} other{{count} exercises}}'**
  String exercisesCount(int count);

  /// No description provided for @setsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 set} other{{count} sets}}'**
  String setsCount(int count);

  /// No description provided for @sets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get sets;

  /// No description provided for @reps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get reps;

  /// No description provided for @targetReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get targetReps;

  /// No description provided for @restDefault.
  ///
  /// In en, this message translates to:
  /// **'Default rest'**
  String get restDefault;

  /// No description provided for @restSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s rest'**
  String restSeconds(int seconds);

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost.'**
  String get discardChangesMessage;

  /// No description provided for @startWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get startWorkout;

  /// No description provided for @emptyWorkout.
  ///
  /// In en, this message translates to:
  /// **'Empty workout'**
  String get emptyWorkout;

  /// No description provided for @emptyWorkoutHint.
  ///
  /// In en, this message translates to:
  /// **'Add exercises as you go'**
  String get emptyWorkoutHint;

  /// No description provided for @emptyWorkoutName.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get emptyWorkoutName;

  /// No description provided for @workoutInProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout in progress'**
  String get workoutInProgressTitle;

  /// No description provided for @workoutInProgressMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is still running. Resume it or discard it and start a new one?'**
  String workoutInProgressMessage(Object name);

  /// No description provided for @discardAndStartNew.
  ///
  /// In en, this message translates to:
  /// **'Discard & start new'**
  String get discardAndStartNew;

  /// No description provided for @addExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get addExercise;

  /// No description provided for @addExercises.
  ///
  /// In en, this message translates to:
  /// **'Add exercises'**
  String get addExercises;

  /// No description provided for @noExercisesYet.
  ///
  /// In en, this message translates to:
  /// **'No exercises yet'**
  String get noExercisesYet;

  /// No description provided for @noExercisesYetHint.
  ///
  /// In en, this message translates to:
  /// **'Add the exercises you are doing today.'**
  String get noExercisesYetHint;

  /// No description provided for @renameWorkout.
  ///
  /// In en, this message translates to:
  /// **'Rename workout'**
  String get renameWorkout;

  /// No description provided for @workoutNotes.
  ///
  /// In en, this message translates to:
  /// **'Workout notes'**
  String get workoutNotes;

  /// No description provided for @editDateAndDuration.
  ///
  /// In en, this message translates to:
  /// **'Edit date & duration'**
  String get editDateAndDuration;

  /// No description provided for @cancelWorkout.
  ///
  /// In en, this message translates to:
  /// **'Cancel workout'**
  String get cancelWorkout;

  /// No description provided for @cancelWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel workout?'**
  String get cancelWorkoutTitle;

  /// No description provided for @cancelWorkoutMessage.
  ///
  /// In en, this message translates to:
  /// **'Everything logged in this workout will be discarded.'**
  String get cancelWorkoutMessage;

  /// No description provided for @discardWorkout.
  ///
  /// In en, this message translates to:
  /// **'Discard workout'**
  String get discardWorkout;

  /// No description provided for @nothingLoggedTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged'**
  String get nothingLoggedTitle;

  /// No description provided for @nothingLoggedMessage.
  ///
  /// In en, this message translates to:
  /// **'No sets were completed. Discard this workout?'**
  String get nothingLoggedMessage;

  /// No description provided for @uncheckedSetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Unchecked sets'**
  String get uncheckedSetsTitle;

  /// No description provided for @uncheckedSetsMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 set has values but is not marked done.} other{{count} sets have values but are not marked done.}} Count them as completed?'**
  String uncheckedSetsMessage(int count);

  /// No description provided for @keepTraining.
  ///
  /// In en, this message translates to:
  /// **'Keep training'**
  String get keepTraining;

  /// No description provided for @discardThem.
  ///
  /// In en, this message translates to:
  /// **'Discard them'**
  String get discardThem;

  /// No description provided for @countThem.
  ///
  /// In en, this message translates to:
  /// **'Count them'**
  String get countThem;

  /// No description provided for @setsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} sets'**
  String setsProgress(int done, int total);

  /// No description provided for @editingHistory.
  ///
  /// In en, this message translates to:
  /// **'Editing'**
  String get editingHistory;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @minutesValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesValue(int minutes);

  /// No description provided for @exerciseNotes.
  ///
  /// In en, this message translates to:
  /// **'Exercise notes'**
  String get exerciseNotes;

  /// No description provided for @restTime.
  ///
  /// In en, this message translates to:
  /// **'Rest time'**
  String get restTime;

  /// No description provided for @skipExercise.
  ///
  /// In en, this message translates to:
  /// **'Skip exercise'**
  String get skipExercise;

  /// No description provided for @unskip.
  ///
  /// In en, this message translates to:
  /// **'Undo skip'**
  String get unskip;

  /// No description provided for @skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @viewHistory.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get viewHistory;

  /// No description provided for @setShort.
  ///
  /// In en, this message translates to:
  /// **'SET'**
  String get setShort;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'PREVIOUS'**
  String get previous;

  /// No description provided for @repsShort.
  ///
  /// In en, this message translates to:
  /// **'reps'**
  String get repsShort;

  /// No description provided for @addSet.
  ///
  /// In en, this message translates to:
  /// **'Add set'**
  String get addSet;

  /// No description provided for @copyPreviousSet.
  ///
  /// In en, this message translates to:
  /// **'Add previous set'**
  String get copyPreviousSet;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark set done'**
  String get markDone;

  /// No description provided for @markNotDone.
  ///
  /// In en, this message translates to:
  /// **'Mark set not done'**
  String get markNotDone;

  /// No description provided for @firstTimeExercise.
  ///
  /// In en, this message translates to:
  /// **'First time doing this exercise — no previous data yet.'**
  String get firstTimeExercise;

  /// No description provided for @lastTime.
  ///
  /// In en, this message translates to:
  /// **'LAST TIME · {date}'**
  String lastTime(Object date);

  /// No description provided for @workoutComplete.
  ///
  /// In en, this message translates to:
  /// **'Workout complete!'**
  String get workoutComplete;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @newPersonalRecords.
  ///
  /// In en, this message translates to:
  /// **'New personal records'**
  String get newPersonalRecords;

  /// No description provided for @exercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercises;

  /// No description provided for @rest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get rest;

  /// No description provided for @restOver.
  ///
  /// In en, this message translates to:
  /// **'Rest over'**
  String get restOver;

  /// No description provided for @timeToLift.
  ///
  /// In en, this message translates to:
  /// **'Time to lift!'**
  String get timeToLift;

  /// No description provided for @restTimer.
  ///
  /// In en, this message translates to:
  /// **'Rest timer'**
  String get restTimer;

  /// No description provided for @restTimerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start, pause and reset your rest'**
  String get restTimerSubtitle;

  /// No description provided for @ofDuration.
  ///
  /// In en, this message translates to:
  /// **'of {duration}'**
  String ofDuration(Object duration);

  /// No description provided for @notifRestOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest is over'**
  String get notifRestOverTitle;

  /// No description provided for @notifRestOverBody.
  ///
  /// In en, this message translates to:
  /// **'Time for your next set.'**
  String get notifRestOverBody;

  /// No description provided for @exerciseLibrary.
  ///
  /// In en, this message translates to:
  /// **'Exercise library'**
  String get exerciseLibrary;

  /// No description provided for @searchExercises.
  ///
  /// In en, this message translates to:
  /// **'Search exercises'**
  String get searchExercises;

  /// No description provided for @filterEquipment.
  ///
  /// In en, this message translates to:
  /// **'Filter by equipment'**
  String get filterEquipment;

  /// No description provided for @allEquipment.
  ///
  /// In en, this message translates to:
  /// **'All equipment'**
  String get allEquipment;

  /// No description provided for @createExercise.
  ///
  /// In en, this message translates to:
  /// **'Create exercise'**
  String get createExercise;

  /// No description provided for @addSelected.
  ///
  /// In en, this message translates to:
  /// **'Add {count}'**
  String addSelected(int count);

  /// No description provided for @noExercisesFound.
  ///
  /// In en, this message translates to:
  /// **'No exercises found'**
  String get noExercisesFound;

  /// No description provided for @noExercisesFoundHint.
  ///
  /// In en, this message translates to:
  /// **'Create a custom exercise for the machines at your gym.'**
  String get noExercisesFoundHint;

  /// No description provided for @newExercise.
  ///
  /// In en, this message translates to:
  /// **'New exercise'**
  String get newExercise;

  /// No description provided for @editExercise.
  ///
  /// In en, this message translates to:
  /// **'Edit exercise'**
  String get editExercise;

  /// No description provided for @exerciseName.
  ///
  /// In en, this message translates to:
  /// **'Exercise name'**
  String get exerciseName;

  /// No description provided for @exerciseNameExists.
  ///
  /// In en, this message translates to:
  /// **'An exercise with this name already exists'**
  String get exerciseNameExists;

  /// No description provided for @primaryMuscle.
  ///
  /// In en, this message translates to:
  /// **'Primary muscle group'**
  String get primaryMuscle;

  /// No description provided for @secondaryMuscles.
  ///
  /// In en, this message translates to:
  /// **'Secondary muscle groups'**
  String get secondaryMuscles;

  /// No description provided for @equipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipment;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @deleteExerciseTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete exercise?'**
  String get deleteExerciseTitle;

  /// No description provided for @deleteExerciseMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from the library and templates. Past workouts that used it are kept.'**
  String deleteExerciseMessage(Object name);

  /// No description provided for @exerciseArchived.
  ///
  /// In en, this message translates to:
  /// **'Exercise removed from library (kept in history)'**
  String get exerciseArchived;

  /// No description provided for @exerciseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Exercise deleted'**
  String get exerciseDeleted;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @periodDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get periodDay;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @periodYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get periodYear;

  /// No description provided for @periodAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get periodAll;

  /// No description provided for @noProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get noProgressTitle;

  /// No description provided for @noProgressMessage.
  ///
  /// In en, this message translates to:
  /// **'Statistics are calculated from your completed workouts. Finish a workout to see them here.'**
  String get noProgressMessage;

  /// No description provided for @totalWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get totalWorkouts;

  /// No description provided for @totalVolume.
  ///
  /// In en, this message translates to:
  /// **'Total volume'**
  String get totalVolume;

  /// No description provided for @totalSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get totalSets;

  /// No description provided for @totalReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get totalReps;

  /// No description provided for @avgDuration.
  ///
  /// In en, this message translates to:
  /// **'Avg. duration'**
  String get avgDuration;

  /// No description provided for @workoutsPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Workouts / week'**
  String get workoutsPerWeek;

  /// No description provided for @trainingVolume.
  ///
  /// In en, this message translates to:
  /// **'Training volume'**
  String get trainingVolume;

  /// No description provided for @weeklyFrequency.
  ///
  /// In en, this message translates to:
  /// **'Weekly workout frequency'**
  String get weeklyFrequency;

  /// No description provided for @monthlyActivity.
  ///
  /// In en, this message translates to:
  /// **'Monthly activity'**
  String get monthlyActivity;

  /// No description provided for @weekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String weekOf(Object date);

  /// No description provided for @muscleGroups.
  ///
  /// In en, this message translates to:
  /// **'Muscle groups'**
  String get muscleGroups;

  /// No description provided for @setsAndDays.
  ///
  /// In en, this message translates to:
  /// **'{sets} sets · {days}×'**
  String setsAndDays(int sets, int days);

  /// No description provided for @exerciseProgress.
  ///
  /// In en, this message translates to:
  /// **'Exercise progress'**
  String get exerciseProgress;

  /// No description provided for @chooseExercise.
  ///
  /// In en, this message translates to:
  /// **'Choose exercise'**
  String get chooseExercise;

  /// No description provided for @sessionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String sessionsCount(int count);

  /// No description provided for @noDataForPeriod.
  ///
  /// In en, this message translates to:
  /// **'No data for this period'**
  String get noDataForPeriod;

  /// No description provided for @progression.
  ///
  /// In en, this message translates to:
  /// **'Progression'**
  String get progression;

  /// No description provided for @metricStrength.
  ///
  /// In en, this message translates to:
  /// **'Est. 1RM'**
  String get metricStrength;

  /// No description provided for @metricWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get metricWeight;

  /// No description provided for @metricVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get metricVolume;

  /// No description provided for @metricReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get metricReps;

  /// No description provided for @historyCount.
  ///
  /// In en, this message translates to:
  /// **'History ({count})'**
  String historyCount(int count);

  /// No description provided for @noHistoryForExercise.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t done this exercise yet.'**
  String get noHistoryForExercise;

  /// No description provided for @noRecordsForExercise.
  ///
  /// In en, this message translates to:
  /// **'No records yet for this exercise.'**
  String get noRecordsForExercise;

  /// No description provided for @e1rmExplanation.
  ///
  /// In en, this message translates to:
  /// **'Est. 1RM (Epley) estimates strength from sets of 1–{maxReps} reps, so a heavier set with far fewer reps only counts as progress if it really means you got stronger.'**
  String e1rmExplanation(int maxReps);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @listView.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get listView;

  /// No description provided for @calendarView.
  ///
  /// In en, this message translates to:
  /// **'Calendar view'**
  String get calendarView;

  /// No description provided for @noHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet'**
  String get noHistoryTitle;

  /// No description provided for @noHistoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Completed workouts will be listed here.'**
  String get noHistoryMessage;

  /// No description provided for @allWorkouts.
  ///
  /// In en, this message translates to:
  /// **'All workouts'**
  String get allWorkouts;

  /// No description provided for @withoutTemplate.
  ///
  /// In en, this message translates to:
  /// **'Without template'**
  String get withoutTemplate;

  /// No description provided for @anyDate.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get anyDate;

  /// No description provided for @noMatchingWorkouts.
  ///
  /// In en, this message translates to:
  /// **'No matching workouts'**
  String get noMatchingWorkouts;

  /// No description provided for @noMatchingWorkoutsHint.
  ///
  /// In en, this message translates to:
  /// **'Try changing the filters.'**
  String get noMatchingWorkoutsHint;

  /// No description provided for @noWorkoutsOnDay.
  ///
  /// In en, this message translates to:
  /// **'No workouts on {date}'**
  String noWorkoutsOnDay(Object date);

  /// No description provided for @workoutsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 workout} other{{count} workouts}}'**
  String workoutsCount(int count);

  /// No description provided for @prCount.
  ///
  /// In en, this message translates to:
  /// **'{count} PR'**
  String prCount(int count);

  /// No description provided for @pr.
  ///
  /// In en, this message translates to:
  /// **'PR'**
  String get pr;

  /// No description provided for @repeatWorkout.
  ///
  /// In en, this message translates to:
  /// **'Repeat this workout'**
  String get repeatWorkout;

  /// No description provided for @deleteWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete workout?'**
  String get deleteWorkoutTitle;

  /// No description provided for @deleteWorkoutMessage.
  ///
  /// In en, this message translates to:
  /// **'This workout and all its sets will be permanently deleted.'**
  String get deleteWorkoutMessage;

  /// No description provided for @nothingToCompare.
  ///
  /// In en, this message translates to:
  /// **'There are no other workouts to compare with yet.'**
  String get nothingToCompare;

  /// No description provided for @compareWith.
  ///
  /// In en, this message translates to:
  /// **'Compare with'**
  String get compareWith;

  /// No description provided for @comparedWith.
  ///
  /// In en, this message translates to:
  /// **'Right column: previous session on {date}'**
  String comparedWith(Object date);

  /// No description provided for @records.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get records;

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule & streak'**
  String get scheduleTitle;

  /// No description provided for @editSchedule.
  ///
  /// In en, this message translates to:
  /// **'Edit schedule'**
  String get editSchedule;

  /// No description provided for @weeklyPlan.
  ///
  /// In en, this message translates to:
  /// **'Weekly plan'**
  String get weeklyPlan;

  /// No description provided for @trainingDay.
  ///
  /// In en, this message translates to:
  /// **'Training day'**
  String get trainingDay;

  /// No description provided for @restDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get restDay;

  /// No description provided for @workoutTemplate.
  ///
  /// In en, this message translates to:
  /// **'Workout template'**
  String get workoutTemplate;

  /// No description provided for @anyWorkout.
  ///
  /// In en, this message translates to:
  /// **'Any workout'**
  String get anyWorkout;

  /// No description provided for @scheduleEditHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the days you normally train. Rest days never break your streak. Changes apply from today, past days keep the plan that was active then.'**
  String get scheduleEditHint;

  /// No description provided for @noScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'No schedule yet'**
  String get noScheduleTitle;

  /// No description provided for @noScheduleMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick your training days so the app can track your streak without forcing you to train every day.'**
  String get noScheduleMessage;

  /// No description provided for @setUpSchedule.
  ///
  /// In en, this message translates to:
  /// **'Set up schedule'**
  String get setUpSchedule;

  /// No description provided for @weeklyCompletion.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get weeklyCompletion;

  /// No description provided for @monthlyConsistency.
  ///
  /// In en, this message translates to:
  /// **'Month consistency'**
  String get monthlyConsistency;

  /// No description provided for @ofPlanned.
  ///
  /// In en, this message translates to:
  /// **'{done} of {planned} planned'**
  String ofPlanned(int done, int planned);

  /// No description provided for @totalCompleted.
  ///
  /// In en, this message translates to:
  /// **'Total completed'**
  String get totalCompleted;

  /// No description provided for @trainingFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get trainingFrequency;

  /// No description provided for @perWeek.
  ///
  /// In en, this message translates to:
  /// **'{value}/wk'**
  String perWeek(Object value);

  /// No description provided for @last4Weeks.
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks'**
  String get last4Weeks;

  /// No description provided for @legendCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get legendCompleted;

  /// No description provided for @legendMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get legendMissed;

  /// No description provided for @legendToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get legendToday;

  /// No description provided for @legendPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get legendPlanned;

  /// No description provided for @streakRulesExplanation.
  ///
  /// In en, this message translates to:
  /// **'Each workout adds 1 to your streak. Missing a scheduled training day resets it. Rest days never break it, and today\'s workout counts until midnight.'**
  String get streakRulesExplanation;

  /// No description provided for @membershipTitle.
  ///
  /// In en, this message translates to:
  /// **'Membership'**
  String get membershipTitle;

  /// No description provided for @legiaMembership.
  ///
  /// In en, this message translates to:
  /// **'Legia Gym membership'**
  String get legiaMembership;

  /// No description provided for @addMembership.
  ///
  /// In en, this message translates to:
  /// **'Add membership'**
  String get addMembership;

  /// No description provided for @editMembership.
  ///
  /// In en, this message translates to:
  /// **'Edit membership'**
  String get editMembership;

  /// No description provided for @renewMembership.
  ///
  /// In en, this message translates to:
  /// **'Renew membership'**
  String get renewMembership;

  /// No description provided for @newExpirationDate.
  ///
  /// In en, this message translates to:
  /// **'New expiration date'**
  String get newExpirationDate;

  /// No description provided for @membershipRenewed.
  ///
  /// In en, this message translates to:
  /// **'Membership renewed until {date}'**
  String membershipRenewed(Object date);

  /// No description provided for @noMembershipTitle.
  ///
  /// In en, this message translates to:
  /// **'No membership added'**
  String get noMembershipTitle;

  /// No description provided for @noMembershipMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter your Legia Gym membership dates to get a countdown and reminders before it expires.'**
  String get noMembershipMessage;

  /// No description provided for @noMembershipShort.
  ///
  /// In en, this message translates to:
  /// **'Add your membership expiration date'**
  String get noMembershipShort;

  /// No description provided for @membershipActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get membershipActive;

  /// No description provided for @membershipExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get membershipExpiringSoon;

  /// No description provided for @membershipExpiresToday.
  ///
  /// In en, this message translates to:
  /// **'Expires today'**
  String get membershipExpiresToday;

  /// No description provided for @membershipExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get membershipExpired;

  /// No description provided for @membershipNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get membershipNone;

  /// No description provided for @daysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{expires today} =1{day remaining} other{days remaining}}'**
  String daysRemaining(int days);

  /// No description provided for @daysAgoExpired.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{day since expiration} other{days since expiration}}'**
  String daysAgoExpired(int days);

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Valid through {date}'**
  String expiresOn(Object date);

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @expirationReminders.
  ///
  /// In en, this message translates to:
  /// **'Expiration reminders'**
  String get expirationReminders;

  /// No description provided for @remindAt.
  ///
  /// In en, this message translates to:
  /// **'Local notification at {time}'**
  String remindAt(Object time);

  /// No description provided for @onExpirationDay.
  ///
  /// In en, this message translates to:
  /// **'On the day'**
  String get onExpirationDay;

  /// No description provided for @daysBefore.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day before} other{{days} days before}}'**
  String daysBefore(int days);

  /// No description provided for @noReminderDays.
  ///
  /// In en, this message translates to:
  /// **'No reminder days selected'**
  String get noReminderDays;

  /// No description provided for @membershipHistory.
  ///
  /// In en, this message translates to:
  /// **'Membership history'**
  String get membershipHistory;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// No description provided for @deletePeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete membership period?'**
  String get deletePeriodTitle;

  /// No description provided for @deletePeriodMessage.
  ///
  /// In en, this message translates to:
  /// **'This period will be removed from your membership history.'**
  String get deletePeriodMessage;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @expirationDate.
  ///
  /// In en, this message translates to:
  /// **'Expiration date'**
  String get expirationDate;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @expirationBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'Expiration must not be before the start date'**
  String get expirationBeforeStart;

  /// No description provided for @notifMembershipTitle.
  ///
  /// In en, this message translates to:
  /// **'Legia Gym membership'**
  String get notifMembershipTitle;

  /// No description provided for @notifMembershipBody.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Your membership expires tomorrow.} other{Your membership expires in {days} days.}} Time to renew!'**
  String notifMembershipBody(int days);

  /// No description provided for @notifMembershipTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Membership expires today'**
  String get notifMembershipTodayTitle;

  /// No description provided for @notifMembershipTodayBody.
  ///
  /// In en, this message translates to:
  /// **'Your Legia Gym membership expires today. Renew it to keep training.'**
  String get notifMembershipTodayBody;

  /// No description provided for @recordsAndGoals.
  ///
  /// In en, this message translates to:
  /// **'Records & goals'**
  String get recordsAndGoals;

  /// No description provided for @recordsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personal records, goals and achievements'**
  String get recordsSubtitle;

  /// No description provided for @goals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goals;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @noRecordsTitle.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get noRecordsTitle;

  /// No description provided for @noRecordsMessage.
  ///
  /// In en, this message translates to:
  /// **'Records are detected automatically from your completed sets.'**
  String get noRecordsMessage;

  /// No description provided for @previousRecords.
  ///
  /// In en, this message translates to:
  /// **'Previous strength records'**
  String get previousRecords;

  /// No description provided for @addGoal.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get addGoal;

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get newGoal;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @deadlineOptional.
  ///
  /// In en, this message translates to:
  /// **'Deadline (optional)'**
  String get deadlineOptional;

  /// No description provided for @deadlineValue.
  ///
  /// In en, this message translates to:
  /// **'by {date}'**
  String deadlineValue(Object date);

  /// No description provided for @noGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get noGoalsTitle;

  /// No description provided for @noGoalsMessage.
  ///
  /// In en, this message translates to:
  /// **'Set a target like \"Bench Press 100 kg\" and track your progress towards it.'**
  String get noGoalsMessage;

  /// No description provided for @noGoalsForExercise.
  ///
  /// In en, this message translates to:
  /// **'No goals for this exercise.'**
  String get noGoalsForExercise;

  /// No description provided for @goalAchievedOn.
  ///
  /// In en, this message translates to:
  /// **'Achieved on {date}'**
  String goalAchievedOn(Object date);

  /// No description provided for @achievementsUnlocked.
  ///
  /// In en, this message translates to:
  /// **'{unlocked} of {total} unlocked'**
  String achievementsUnlocked(int unlocked, int total);

  /// No description provided for @achWorkouts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{First workout} other{{count} workouts}}'**
  String achWorkouts(int count);

  /// No description provided for @achStreak.
  ///
  /// In en, this message translates to:
  /// **'{count}-workout streak'**
  String achStreak(int count);

  /// No description provided for @achVolume.
  ///
  /// In en, this message translates to:
  /// **'{volume} lifted'**
  String achVolume(Object volume);

  /// No description provided for @achRecords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{First strength PR} other{{count} strength PRs}}'**
  String achRecords(int count);

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme, units, timer, notifications, backup'**
  String get settingsSubtitle;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @kilograms.
  ///
  /// In en, this message translates to:
  /// **'Kilograms (kg)'**
  String get kilograms;

  /// No description provided for @pounds.
  ///
  /// In en, this message translates to:
  /// **'Pounds (lb)'**
  String get pounds;

  /// No description provided for @defaultRestTime.
  ///
  /// In en, this message translates to:
  /// **'Default rest time'**
  String get defaultRestTime;

  /// No description provided for @autoStartRest.
  ///
  /// In en, this message translates to:
  /// **'Auto-start after a set'**
  String get autoStartRest;

  /// No description provided for @autoStartRestHint.
  ///
  /// In en, this message translates to:
  /// **'Starts the rest timer when you mark a set done'**
  String get autoStartRestHint;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @openRestTimer.
  ///
  /// In en, this message translates to:
  /// **'Open rest timer'**
  String get openRestTimer;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @dataBackup.
  ///
  /// In en, this message translates to:
  /// **'Data & backup'**
  String get dataBackup;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get exportBackup;

  /// No description provided for @exportBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Save all data as a JSON file'**
  String get exportBackupHint;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get importBackup;

  /// No description provided for @importBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Replace all data with a backup file'**
  String get importBackupHint;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export sets as CSV'**
  String get exportCsv;

  /// No description provided for @exportCsvHint.
  ///
  /// In en, this message translates to:
  /// **'For spreadsheets'**
  String get exportCsvHint;

  /// No description provided for @invalidBackup.
  ///
  /// In en, this message translates to:
  /// **'This file is not a valid backup'**
  String get invalidBackup;

  /// No description provided for @restoreBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore backup?'**
  String get restoreBackupTitle;

  /// No description provided for @restoreBackupMessage.
  ///
  /// In en, this message translates to:
  /// **'All current data will be replaced with the backup ({count, plural, =1{1 workout} other{{count} workouts}}). This cannot be undone.'**
  String restoreBackupMessage(int count);

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get backupRestored;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @versionValue.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionValue(Object version);

  /// No description provided for @aboutText.
  ///
  /// In en, this message translates to:
  /// **'A personal, offline workout tracker for Legia Gym. All data is stored only on this device.'**
  String get aboutText;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
