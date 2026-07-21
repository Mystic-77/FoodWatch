import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Time.Gregorian;

class FoodWatchView extends WatchUi.View {

    private var _state as Dictionary;
    private var _currentMessage as String;
    private var _timer as Timer.Timer?;

    function initialize() {
        View.initialize();
        _state = DayState.loadTodayState();
        _currentMessage = "";
    }

    function onLayout(dc as Graphics.Dc) as Void {
    }

    function onShow() as Void {
        _timer = new Timer.Timer();
        _timer.start(method(:onTick), 60000, true);
        onTick();
    }

    function onHide() as Void {
        if (_timer != null) {
            _timer.stop();
            _timer = null;
        }
    }

    function onTick() as Void {
        _state = DayState.loadTodayState();

        if (_state.get("phase") == DayState.STATE_AWAITING_WAKE) {
            _currentMessage = "Open Check In to log wake-up.";
            WatchUi.requestUpdate();
            return;
        }

        var fired = checkDueSlots(_state);
        if (fired != null) {
            _currentMessage = fired;
            Attention.vibrate([new Attention.VibeProfile(50, 500)]);
        }

        if (DayState.allSlotsFired(_state)) {
            _state = DayState.archiveAndReset(_state);
        }

        WatchUi.requestUpdate();
    }

    // Checks each unfired slot against the current time and returns the
    // message for the first slot that just became due, or null if none.
    private function checkDueSlots(state as Dictionary) as String? {
        var slots = state.get("slotsFired") as Dictionary;
        var wakeTime = state.get("wakeTime") as Number;
        var now = Time.now().value();
        var minutesSinceWake = (now - wakeTime) / 60;
        var nowInfo = Gregorian.info(Time.now(), Time.FORMAT_SHORT);

        if (!slots.get(DayState.SLOT_COFFEE) && NudgeLogic.shouldFireCoffee(state)) {
            DayState.markFired(state, DayState.SLOT_COFFEE);
            return NudgeLogic.messageFor(DayState.SLOT_COFFEE, state);
        }
        if (!slots.get(DayState.SLOT_BREAKFAST) && minutesSinceWake >= 30) {
            DayState.markFired(state, DayState.SLOT_BREAKFAST);
            return NudgeLogic.messageFor(DayState.SLOT_BREAKFAST, state);
        }
        if (!slots.get(DayState.SLOT_LUNCH) && minutesSinceWake >= 300) {
            DayState.markFired(state, DayState.SLOT_LUNCH);
            return NudgeLogic.messageFor(DayState.SLOT_LUNCH, state);
        }
        if (!slots.get(DayState.SLOT_SNACK) && nowInfo.hour >= 17) {
            DayState.markFired(state, DayState.SLOT_SNACK);
            return NudgeLogic.messageFor(DayState.SLOT_SNACK, state);
        }
        if (!slots.get(DayState.SLOT_DINNER) && nowInfo.hour >= 19 && nowInfo.min >= 30) {
            DayState.markFired(state, DayState.SLOT_DINNER);
            return NudgeLogic.messageFor(DayState.SLOT_DINNER, state);
        }
        return null;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        dc.drawText(
            dc.getWidth() / 2,
            dc.getHeight() / 2,
            Graphics.FONT_SMALL,
            _currentMessage.length() > 0 ? _currentMessage : "FoodWatch",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }
}
