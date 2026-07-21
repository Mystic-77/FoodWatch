import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class FoodWatchApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
    }

    function onStop(state as Dictionary?) as Void {
    }

    function getInitialView() as Array<Views or InputDelegates>? {
        var view = new FoodWatchView();
        var delegate = new FoodWatchDelegate(view);
        return [view, delegate] as Array<Views or InputDelegates>;
    }
}

function getApp() as FoodWatchApp {
    return Application.getApp() as FoodWatchApp;
}
