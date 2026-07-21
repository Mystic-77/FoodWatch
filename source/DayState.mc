import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Tracks today's nudge state and drives the AWAITING_WAKE / DAY_ACTIVE / DAY_COMPLETE
// state machine described in the FoodWatch LLD.
module DayState {

    const STATE_AWAITING_WAKE = 0;
    const STATE_DAY_ACTIVE = 1;
    const STATE_DAY_COMPLETE = 2;

    const SLOT_COFFEE = "coffee";
    const SLOT_BREAKFAST = "breakfast";
    const SLOT_SNACK = "snack";
    const SLOT_LUNCH = "lunch";
    const SLOT_DINNER = "dinner";

    function today() as String {
        var d = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        return Lang.format("$1$-$2$-$3$", [d.year, d.month, d.day]);
    }

    function loadTodayState() as Dictionary {
        var stored = Storage.getValue("todayState") as Dictionary?;
        if (stored != null && stored.get("date") != null && stored.get("date").equals(today())) {
            return stored;
        }
        return freshState();
    }

    function freshState() as Dictionary {
        return {
            "date" => today(),
            "phase" => STATE_AWAITING_WAKE,
            "wakeTime" => null,
            "slotsFired" => {
                SLOT_COFFEE => false,
                SLOT_BREAKFAST => false,
                SLOT_SNACK => false,
                SLOT_LUNCH => false,
                SLOT_DINNER => false,
            },
            "energyCheckin" => null,
            "moodTag" => null,
        };
    }

    function save(state as Dictionary) as Void {
        Storage.setValue("todayState", state);
    }

    function confirmWake(state as Dictionary) as Dictionary {
        state.put("phase", STATE_DAY_ACTIVE);
        state.put("wakeTime", Time.now().value());
        save(state);
        return state;
    }

    function markFired(state as Dictionary, slot as String) as Dictionary {
        var slots = state.get("slotsFired") as Dictionary;
        slots.put(slot, true);
        state.put("slotsFired", slots);
        save(state);
        return state;
    }

    function allSlotsFired(state as Dictionary) as Boolean {
        var slots = state.get("slotsFired") as Dictionary;
        var keys = slots.keys();
        for (var i = 0; i < keys.size(); i++) {
            if (!slots.get(keys[i])) {
                return false;
            }
        }
        return true;
    }

    function archiveAndReset(state as Dictionary) as Dictionary {
        var history = Storage.getValue("history") as Array?;
        if (history == null) {
            history = [];
        }
        history.add(state);
        // keep a rolling window per the LLD storage schema
        while (history.size() > 30) {
            history.remove(history[0]);
        }
        Storage.setValue("history", history);
        return freshState();
    }
}
