// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Legia Gym Tracker';

  @override
  String get navHome => 'Home';

  @override
  String get navWorkouts => 'Workouts';

  @override
  String get navHistory => 'History';

  @override
  String get navProgress => 'Progress';

  @override
  String get navMore => 'More';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get remove => 'Remove';

  @override
  String get done => 'Done';

  @override
  String get finish => 'Finish';

  @override
  String get resume => 'Resume';

  @override
  String get discard => 'Discard';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get skip => 'Skip';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get reset => 'Reset';

  @override
  String get restore => 'Restore';

  @override
  String get all => 'All';

  @override
  String get custom => 'Custom';

  @override
  String get current => 'Current';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get seeAll => 'See all';

  @override
  String get compare => 'Compare';

  @override
  String get calendar => 'Calendar';

  @override
  String get schedule => 'Schedule';

  @override
  String get settings => 'Settings';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String genericError(Object details) {
    return 'Error: $details';
  }

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get enterPositiveNumber => 'Enter a number greater than 0';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'In $_temp0';
  }

  @override
  String get muscleChest => 'Chest';

  @override
  String get muscleBack => 'Back';

  @override
  String get muscleShoulders => 'Shoulders';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleLegs => 'Legs';

  @override
  String get muscleAbs => 'Abs';

  @override
  String get muscleForearms => 'Forearms';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get equipMachine => 'Machine';

  @override
  String get equipDumbbell => 'Dumbbells';

  @override
  String get equipBarbell => 'Barbell';

  @override
  String get equipCable => 'Cable machine';

  @override
  String get equipBodyweight => 'Bodyweight';

  @override
  String get equipCardio => 'Cardio equipment';

  @override
  String get equipOther => 'Other';

  @override
  String get recordMaxWeight => 'Heaviest weight';

  @override
  String get recordE1rm => 'Est. 1RM';

  @override
  String get recordMaxReps => 'Most reps';

  @override
  String get recordSetVolume => 'Best set volume';

  @override
  String get trendImproved => 'Improved';

  @override
  String get trendMaintained => 'Maintained';

  @override
  String get trendDecreased => 'Decreased';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get quickStart => 'Quick Start';

  @override
  String get quickStartHint => 'Pick a template or start empty';

  @override
  String get resumeWorkout => 'Resume workout';

  @override
  String startNamed(Object name) {
    return 'Start $name';
  }

  @override
  String get scheduledForToday => 'Scheduled for today';

  @override
  String get currentStreak => 'Current streak';

  @override
  String get longestStreak => 'Longest streak';

  @override
  String get workoutsThisWeek => 'Workouts this week';

  @override
  String get volumeThisWeek => 'Volume this week';

  @override
  String get nextWorkout => 'Next workout';

  @override
  String get noScheduleShort => 'Set up your weekly training schedule';

  @override
  String get recentWorkouts => 'Recent workouts';

  @override
  String get personalRecords => 'Personal records';

  @override
  String get noRecordsShort =>
      'Your records will appear here after your first workouts.';

  @override
  String get welcomeTitle => 'Welcome to Legia Gym Tracker';

  @override
  String get welcomeMessage =>
      'Start your first workout to begin tracking progress.';

  @override
  String get welcomeNoTemplates =>
      'Create a workout template (e.g. Push Day) so every gym visit starts with one tap.';

  @override
  String streakValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workout streak',
      one: '1 workout streak',
    );
    return '$_temp0';
  }

  @override
  String get workoutsTitle => 'Workouts';

  @override
  String get myTemplates => 'My templates';

  @override
  String get newTemplate => 'New template';

  @override
  String get editTemplate => 'Edit template';

  @override
  String get createTemplate => 'Create template';

  @override
  String get addStarterTemplates =>
      'Add starter templates (Push / Pull / Legs / Full Body)';

  @override
  String starterTemplatesCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count templates created',
      one: '1 template created',
      zero: 'Starter templates already exist',
    );
    return '$_temp0';
  }

  @override
  String get noTemplatesTitle => 'No templates yet';

  @override
  String get noTemplatesMessage =>
      'Templates hold your exercises, sets and reps so you never set up a workout twice.';

  @override
  String get templateName => 'Template name';

  @override
  String get templateNameHint => 'e.g. Push Day';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get templateNeedsExercise => 'Add at least one exercise';

  @override
  String get templateDuplicated => 'Template duplicated';

  @override
  String copyOf(Object name) {
    return '$name (copy)';
  }

  @override
  String get deleteTemplateTitle => 'Delete template?';

  @override
  String deleteTemplateMessage(Object name) {
    return '\"$name\" will be deleted. Your workout history is kept.';
  }

  @override
  String get noExercisesInTemplate => 'No exercises';

  @override
  String get noExercisesInTemplateHint =>
      'Tap \"Add exercises\" and drag to reorder.';

  @override
  String exercisesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String setsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String get sets => 'Sets';

  @override
  String get reps => 'Reps';

  @override
  String get targetReps => 'Reps';

  @override
  String get restDefault => 'Default rest';

  @override
  String restSeconds(int seconds) {
    return '${seconds}s rest';
  }

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesMessage => 'Your unsaved changes will be lost.';

  @override
  String get startWorkout => 'Start workout';

  @override
  String get emptyWorkout => 'Empty workout';

  @override
  String get emptyWorkoutHint => 'Add exercises as you go';

  @override
  String get emptyWorkoutName => 'Workout';

  @override
  String get workoutInProgressTitle => 'Workout in progress';

  @override
  String workoutInProgressMessage(Object name) {
    return '\"$name\" is still running. Resume it or discard it and start a new one?';
  }

  @override
  String get discardAndStartNew => 'Discard & start new';

  @override
  String get addExercise => 'Add exercise';

  @override
  String get addExercises => 'Add exercises';

  @override
  String get noExercisesYet => 'No exercises yet';

  @override
  String get noExercisesYetHint => 'Add the exercises you are doing today.';

  @override
  String get renameWorkout => 'Rename workout';

  @override
  String get workoutNotes => 'Workout notes';

  @override
  String get editDateAndDuration => 'Edit date & duration';

  @override
  String get cancelWorkout => 'Cancel workout';

  @override
  String get cancelWorkoutTitle => 'Cancel workout?';

  @override
  String get cancelWorkoutMessage =>
      'Everything logged in this workout will be discarded.';

  @override
  String get discardWorkout => 'Discard workout';

  @override
  String get nothingLoggedTitle => 'Nothing logged';

  @override
  String get nothingLoggedMessage =>
      'No sets were completed. Discard this workout?';

  @override
  String get uncheckedSetsTitle => 'Unchecked sets';

  @override
  String uncheckedSetsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets have values but are not marked done.',
      one: '1 set has values but is not marked done.',
    );
    return '$_temp0 Count them as completed?';
  }

  @override
  String get keepTraining => 'Keep training';

  @override
  String get discardThem => 'Discard them';

  @override
  String get countThem => 'Count them';

  @override
  String setsProgress(int done, int total) {
    return '$done/$total sets';
  }

  @override
  String get editingHistory => 'Editing';

  @override
  String get duration => 'Duration';

  @override
  String minutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get exerciseNotes => 'Exercise notes';

  @override
  String get restTime => 'Rest time';

  @override
  String get skipExercise => 'Skip exercise';

  @override
  String get unskip => 'Undo skip';

  @override
  String get skipped => 'Skipped';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get viewHistory => 'View history';

  @override
  String get setShort => 'SET';

  @override
  String get previous => 'PREVIOUS';

  @override
  String get repsShort => 'reps';

  @override
  String get addSet => 'Add set';

  @override
  String get copyPreviousSet => 'Add previous set';

  @override
  String get markDone => 'Mark set done';

  @override
  String get markNotDone => 'Mark set not done';

  @override
  String get firstTimeExercise =>
      'First time doing this exercise — no previous data yet.';

  @override
  String lastTime(Object date) {
    return 'LAST TIME · $date';
  }

  @override
  String get workoutComplete => 'Workout complete!';

  @override
  String get volume => 'Volume';

  @override
  String get newPersonalRecords => 'New personal records';

  @override
  String get exercises => 'Exercises';

  @override
  String get rest => 'Rest';

  @override
  String get restOver => 'Rest over';

  @override
  String get timeToLift => 'Time to lift!';

  @override
  String get restTimer => 'Rest timer';

  @override
  String get restTimerSubtitle => 'Start, pause and reset your rest';

  @override
  String ofDuration(Object duration) {
    return 'of $duration';
  }

  @override
  String get notifRestOverTitle => 'Rest is over';

  @override
  String get notifRestOverBody => 'Time for your next set.';

  @override
  String get exerciseLibrary => 'Exercise library';

  @override
  String get searchExercises => 'Search exercises';

  @override
  String get filterEquipment => 'Filter by equipment';

  @override
  String get allEquipment => 'All equipment';

  @override
  String get createExercise => 'Create exercise';

  @override
  String addSelected(int count) {
    return 'Add $count';
  }

  @override
  String get noExercisesFound => 'No exercises found';

  @override
  String get noExercisesFoundHint =>
      'Create a custom exercise for the machines at your gym.';

  @override
  String get newExercise => 'New exercise';

  @override
  String get editExercise => 'Edit exercise';

  @override
  String get exerciseName => 'Exercise name';

  @override
  String get exerciseNameExists => 'An exercise with this name already exists';

  @override
  String get primaryMuscle => 'Primary muscle group';

  @override
  String get secondaryMuscles => 'Secondary muscle groups';

  @override
  String get equipment => 'Equipment';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get deleteExerciseTitle => 'Delete exercise?';

  @override
  String deleteExerciseMessage(Object name) {
    return '\"$name\" will be removed from the library and templates. Past workouts that used it are kept.';
  }

  @override
  String get exerciseArchived =>
      'Exercise removed from library (kept in history)';

  @override
  String get exerciseDeleted => 'Exercise deleted';

  @override
  String get progressTitle => 'Progress';

  @override
  String get periodDay => 'Day';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodYear => 'Year';

  @override
  String get periodAll => 'All time';

  @override
  String get noProgressTitle => 'No data yet';

  @override
  String get noProgressMessage =>
      'Statistics are calculated from your completed workouts. Finish a workout to see them here.';

  @override
  String get totalWorkouts => 'Workouts';

  @override
  String get totalVolume => 'Total volume';

  @override
  String get totalSets => 'Sets';

  @override
  String get totalReps => 'Reps';

  @override
  String get avgDuration => 'Avg. duration';

  @override
  String get workoutsPerWeek => 'Workouts / week';

  @override
  String get trainingVolume => 'Training volume';

  @override
  String get weeklyFrequency => 'Weekly workout frequency';

  @override
  String get monthlyActivity => 'Monthly activity';

  @override
  String weekOf(Object date) {
    return 'Week of $date';
  }

  @override
  String get muscleGroups => 'Muscle groups';

  @override
  String setsAndDays(int sets, int days) {
    return '$sets sets · $days×';
  }

  @override
  String get exerciseProgress => 'Exercise progress';

  @override
  String get chooseExercise => 'Choose exercise';

  @override
  String sessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String get noDataForPeriod => 'No data for this period';

  @override
  String get progression => 'Progression';

  @override
  String get metricStrength => 'Est. 1RM';

  @override
  String get metricWeight => 'Weight';

  @override
  String get metricVolume => 'Volume';

  @override
  String get metricReps => 'Reps';

  @override
  String historyCount(int count) {
    return 'History ($count)';
  }

  @override
  String get noHistoryForExercise => 'You haven\'t done this exercise yet.';

  @override
  String get noRecordsForExercise => 'No records yet for this exercise.';

  @override
  String e1rmExplanation(int maxReps) {
    return 'Est. 1RM (Epley) estimates strength from sets of 1–$maxReps reps, so a heavier set with far fewer reps only counts as progress if it really means you got stronger.';
  }

  @override
  String get historyTitle => 'History';

  @override
  String get listView => 'List view';

  @override
  String get calendarView => 'Calendar view';

  @override
  String get noHistoryTitle => 'No workouts yet';

  @override
  String get noHistoryMessage => 'Completed workouts will be listed here.';

  @override
  String get allWorkouts => 'All workouts';

  @override
  String get withoutTemplate => 'Without template';

  @override
  String get anyDate => 'Any date';

  @override
  String get noMatchingWorkouts => 'No matching workouts';

  @override
  String get noMatchingWorkoutsHint => 'Try changing the filters.';

  @override
  String noWorkoutsOnDay(Object date) {
    return 'No workouts on $date';
  }

  @override
  String workoutsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
    );
    return '$_temp0';
  }

  @override
  String prCount(int count) {
    return '$count PR';
  }

  @override
  String get pr => 'PR';

  @override
  String get repeatWorkout => 'Repeat this workout';

  @override
  String get deleteWorkoutTitle => 'Delete workout?';

  @override
  String get deleteWorkoutMessage =>
      'This workout and all its sets will be permanently deleted.';

  @override
  String get nothingToCompare =>
      'There are no other workouts to compare with yet.';

  @override
  String get compareWith => 'Compare with';

  @override
  String comparedWith(Object date) {
    return 'Right column: previous session on $date';
  }

  @override
  String get records => 'Records';

  @override
  String get scheduleTitle => 'Schedule & streak';

  @override
  String get editSchedule => 'Edit schedule';

  @override
  String get weeklyPlan => 'Weekly plan';

  @override
  String get trainingDay => 'Training day';

  @override
  String get restDay => 'Rest day';

  @override
  String get workoutTemplate => 'Workout template';

  @override
  String get anyWorkout => 'Any workout';

  @override
  String get scheduleEditHint =>
      'Choose the days you normally train. Rest days never break your streak. Changes apply from today, past days keep the plan that was active then.';

  @override
  String get noScheduleTitle => 'No schedule yet';

  @override
  String get noScheduleMessage =>
      'Pick your training days so the app can track your streak without forcing you to train every day.';

  @override
  String get setUpSchedule => 'Set up schedule';

  @override
  String get weeklyCompletion => 'This week';

  @override
  String get monthlyConsistency => 'Month consistency';

  @override
  String ofPlanned(int done, int planned) {
    return '$done of $planned planned';
  }

  @override
  String get totalCompleted => 'Total completed';

  @override
  String get trainingFrequency => 'Frequency';

  @override
  String perWeek(Object value) {
    return '$value/wk';
  }

  @override
  String get last4Weeks => 'Last 4 weeks';

  @override
  String get legendCompleted => 'Completed';

  @override
  String get legendMissed => 'Missed';

  @override
  String get legendToday => 'Today';

  @override
  String get legendPlanned => 'Planned';

  @override
  String get streakRulesExplanation =>
      'Each workout adds 1 to your streak. Missing a scheduled training day resets it. Rest days never break it, and today\'s workout counts until midnight.';

  @override
  String get membershipTitle => 'Membership';

  @override
  String get legiaMembership => 'Legia Gym membership';

  @override
  String get addMembership => 'Add membership';

  @override
  String get editMembership => 'Edit membership';

  @override
  String get renewMembership => 'Renew membership';

  @override
  String get newExpirationDate => 'New expiration date';

  @override
  String membershipRenewed(Object date) {
    return 'Membership renewed until $date';
  }

  @override
  String get noMembershipTitle => 'No membership added';

  @override
  String get noMembershipMessage =>
      'Enter your Legia Gym membership dates to get a countdown and reminders before it expires.';

  @override
  String get noMembershipShort => 'Add your membership expiration date';

  @override
  String get membershipActive => 'Active';

  @override
  String get membershipExpiringSoon => 'Expiring soon';

  @override
  String get membershipExpiresToday => 'Expires today';

  @override
  String get membershipExpired => 'Expired';

  @override
  String get membershipNone => 'Not set';

  @override
  String daysRemaining(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days remaining',
      one: 'day remaining',
      zero: 'expires today',
    );
    return '$_temp0';
  }

  @override
  String daysAgoExpired(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days since expiration',
      one: 'day since expiration',
    );
    return '$_temp0';
  }

  @override
  String expiresOn(Object date) {
    return 'Valid through $date';
  }

  @override
  String get reminders => 'Reminders';

  @override
  String get expirationReminders => 'Expiration reminders';

  @override
  String remindAt(Object time) {
    return 'Local notification at $time';
  }

  @override
  String get onExpirationDay => 'On the day';

  @override
  String daysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String get noReminderDays => 'No reminder days selected';

  @override
  String get membershipHistory => 'Membership history';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get deletePeriodTitle => 'Delete membership period?';

  @override
  String get deletePeriodMessage =>
      'This period will be removed from your membership history.';

  @override
  String get startDate => 'Start date';

  @override
  String get expirationDate => 'Expiration date';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get expirationBeforeStart =>
      'Expiration must not be before the start date';

  @override
  String get notifMembershipTitle => 'Legia Gym membership';

  @override
  String notifMembershipBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your membership expires in $days days.',
      one: 'Your membership expires tomorrow.',
    );
    return '$_temp0 Time to renew!';
  }

  @override
  String get notifMembershipTodayTitle => 'Membership expires today';

  @override
  String get notifMembershipTodayBody =>
      'Your Legia Gym membership expires today. Renew it to keep training.';

  @override
  String get recordsAndGoals => 'Records & goals';

  @override
  String get recordsSubtitle => 'Personal records, goals and achievements';

  @override
  String get goals => 'Goals';

  @override
  String get achievements => 'Achievements';

  @override
  String get noRecordsTitle => 'No records yet';

  @override
  String get noRecordsMessage =>
      'Records are detected automatically from your completed sets.';

  @override
  String get previousRecords => 'Previous strength records';

  @override
  String get addGoal => 'Add goal';

  @override
  String get newGoal => 'New goal';

  @override
  String get target => 'Target';

  @override
  String get deadlineOptional => 'Deadline (optional)';

  @override
  String deadlineValue(Object date) {
    return 'by $date';
  }

  @override
  String get noGoalsTitle => 'No goals yet';

  @override
  String get noGoalsMessage =>
      'Set a target like \"Bench Press 100 kg\" and track your progress towards it.';

  @override
  String get noGoalsForExercise => 'No goals for this exercise.';

  @override
  String goalAchievedOn(Object date) {
    return 'Achieved on $date';
  }

  @override
  String achievementsUnlocked(int unlocked, int total) {
    return '$unlocked of $total unlocked';
  }

  @override
  String achWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: 'First workout',
    );
    return '$_temp0';
  }

  @override
  String achStreak(int count) {
    return '$count-workout streak';
  }

  @override
  String achVolume(Object volume) {
    return '$volume lifted';
  }

  @override
  String achRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count strength PRs',
      one: 'First strength PR',
    );
    return '$_temp0';
  }

  @override
  String get settingsSubtitle => 'Theme, units, timer, notifications, backup';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get units => 'Units';

  @override
  String get kilograms => 'Kilograms (kg)';

  @override
  String get pounds => 'Pounds (lb)';

  @override
  String get defaultRestTime => 'Default rest time';

  @override
  String get autoStartRest => 'Auto-start after a set';

  @override
  String get autoStartRestHint =>
      'Starts the rest timer when you mark a set done';

  @override
  String get vibration => 'Vibration';

  @override
  String get sound => 'Sound';

  @override
  String get openRestTimer => 'Open rest timer';

  @override
  String get notifications => 'Notifications';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get dataBackup => 'Data & backup';

  @override
  String get exportBackup => 'Export backup';

  @override
  String get exportBackupHint => 'Save all data as a JSON file';

  @override
  String get importBackup => 'Restore backup';

  @override
  String get importBackupHint => 'Replace all data with a backup file';

  @override
  String get exportCsv => 'Export sets as CSV';

  @override
  String get exportCsvHint => 'For spreadsheets';

  @override
  String get invalidBackup => 'This file is not a valid backup';

  @override
  String get restoreBackupTitle => 'Restore backup?';

  @override
  String restoreBackupMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
    );
    return 'All current data will be replaced with the backup ($_temp0). This cannot be undone.';
  }

  @override
  String get backupRestored => 'Backup restored';

  @override
  String get about => 'About';

  @override
  String versionValue(Object version) {
    return 'Version $version';
  }

  @override
  String get aboutText =>
      'A personal, offline workout tracker for Legia Gym. All data is stored only on this device.';
}
