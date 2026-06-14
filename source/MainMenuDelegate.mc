import Toybox.Lang;
import Toybox.WatchUi;

// Handles the main menu: start a session or browse saved ones.
class MainMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        if (item.getId() == :new_session) {
            var model = new SessionModel();
            var view = new SessionView(model);
            WatchUi.pushView(view, new SessionDelegate(view, model), WatchUi.SLIDE_LEFT);
        } else if (item.getId() == :view_sessions) {
            WatchUi.pushView(SessionsList.buildMenu(), new SessionsListDelegate(), WatchUi.SLIDE_LEFT);
        }
    }
}
