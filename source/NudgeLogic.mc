import Toybox.Lang;
import Toybox.ActivityMonitor;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Placeholder nudge decision logic per the FoodWatch LLD "evaluateSlot" spec.
// Messages/thresholds are stubbed for now and easy to tune later.
module NudgeLogic {

    const SLEEP_THRESHOLD_MIN = 360; // below this = "sleepy"

    function activityLoadTier() as String {
        var info = ActivityMonitor.getInfo();
        var steps = info.steps != null ? info.steps : 0;
        if (steps > 10000) {
            return "heavy";
        } else if (steps > 4000) {
            return "light";
        }
        return "rest";
    }

    function isCheatDay() as Boolean {
        var cheatDay = Application.Properties.getValue("cheatDay");
        if (cheatDay == null) {
            return false;
        }
        var d = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        // Time.Gregorian day_of_week: 1=Sunday..7=Saturday
        return (d.day_of_week - 1) == cheatDay;
    }

    function messageFor(slot as String, state as Dictionary) as String {
        if (slot.equals(DayState.SLOT_COFFEE)) {
            return WatchUi.loadResource(Rez.Strings.MsgSleepyCoffee) as String;
        }

        if (isCheatDay()) {
            return WatchUi.loadResource(Rez.Strings.MsgCheatDayOk) as String;
        }

        if (slot.equals(DayState.SLOT_SNACK)) {
            return WatchUi.loadResource(Rez.Strings.MsgFruitSnack) as String;
        }

        var tier = activityLoadTier();
        var mood = state.get("moodTag");

        if (tier.equals("heavy")) {
            if (slot.equals(DayState.SLOT_BREAKFAST)) {
                return WatchUi.loadResource(Rez.Strings.MsgEarnedItBreakfast) as String;
            } else if (slot.equals(DayState.SLOT_LUNCH)) {
                return WatchUi.loadResource(Rez.Strings.MsgEarnedItLunch) as String;
            } else {
                return WatchUi.loadResource(Rez.Strings.MsgEarnedItDinner) as String;
            }
        }

        if (mood != null && (mood.equals("Stressed") || mood.equals("Bored"))) {
            if (slot.equals(DayState.SLOT_BREAKFAST)) {
                return WatchUi.loadResource(Rez.Strings.MsgMindfulPauseBreakfast) as String;
            } else if (slot.equals(DayState.SLOT_LUNCH)) {
                return WatchUi.loadResource(Rez.Strings.MsgMindfulPauseLunch) as String;
            } else {
                return WatchUi.loadResource(Rez.Strings.MsgMindfulPauseDinner) as String;
            }
        }

        if (slot.equals(DayState.SLOT_BREAKFAST)) {
            return WatchUi.loadResource(Rez.Strings.MsgMindfulDefaultBreakfast) as String;
        } else if (slot.equals(DayState.SLOT_LUNCH)) {
            return WatchUi.loadResource(Rez.Strings.MsgMindfulDefaultLunch) as String;
        }
        return WatchUi.loadResource(Rez.Strings.MsgMindfulDefaultDinner) as String;
    }

    function shouldFireCoffee(state as Dictionary) as Boolean {
        var energy = state.get("energyCheckin");
        var now = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        if (now.hour >= 15) {
            return false; // don't fire late, protects tonight's sleep
        }
        if (energy != null && energy <= 2) {
            return true;
        }
        // sleep-duration based trigger will hook in once SleepMonitor data is wired up
        return false;
    }
}
