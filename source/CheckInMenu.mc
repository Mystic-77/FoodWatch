import Toybox.Lang;
import Toybox.WatchUi;

class CheckInMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => WatchUi.loadResource(Rez.Strings.MenuCheckIn)});

        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.MenuEnergyLevel) as String,
            "Low / Med / High",
            :energy,
            {}
        ));
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.MenuMoodTag) as String,
            null,
            :mood,
            {}
        ));
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.MenuConfirmWake) as String,
            null,
            :wake,
            {}
        ));
    }
}

class CheckInMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        var state = DayState.loadTodayState();

        if (id == :wake) {
            DayState.confirmWake(state);
        } else if (id == :energy) {
            // MVP: cycles a low/med/high placeholder value; a proper picker
            // (WatchUi.Picker) can replace this once the flow is validated.
            var current = state.get("energyCheckin");
            var next = (current == null) ? 1 : (current % 5) + 1;
            state.put("energyCheckin", next);
            DayState.save(state);
        } else if (id == :mood) {
            var moods = ["Stressed", "Bored", "Hungry", "None"];
            var current = state.get("moodTag");
            var idx = 0;
            if (current != null) {
                idx = (moods.indexOf(current) + 1) % moods.size();
            }
            state.put("moodTag", moods[idx]);
            DayState.save(state);
        }

        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
