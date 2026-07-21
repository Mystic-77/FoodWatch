import Toybox.Lang;
import Toybox.WatchUi;

class FoodWatchDelegate extends WatchUi.BehaviorDelegate {

    private var _view as FoodWatchView;

    function initialize(view as FoodWatchView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        var state = DayState.loadTodayState();
        if (state.get("phase") == DayState.STATE_AWAITING_WAKE) {
            DayState.confirmWake(state);
            WatchUi.requestUpdate();
            return true;
        }

        WatchUi.pushView(new CheckInMenu(), new CheckInMenuDelegate(), WatchUi.SLIDE_UP);
        return true;
    }
}
