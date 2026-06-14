import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class PadelStatsApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
    }

    function onStop(state as Dictionary?) as Void {
    }

    // The main menu is the initial view.
    function getInitialView() as [Views] or [Views, InputDelegates] {
        var menu = new WatchUi.Menu2({ :title => WatchUi.loadResource(Rez.Strings.AppName) });
        menu.addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.new_session), null, :new_session, null));
        menu.addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.view_sessions), null, :view_sessions, null));
        return [menu, new MainMenuDelegate()];
    }

}

function getApp() as PadelStatsApp {
    return Application.getApp() as PadelStatsApp;
}
