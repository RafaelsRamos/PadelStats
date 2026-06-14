import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Application;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Builds the list of saved sessions (newest first).
module SessionsList {

    function loadSessions() as Array {
        var sessions = Application.Storage.getValue("sessions");
        if (!(sessions instanceof Array)) {
            return [];
        }
        return sessions;
    }

    function buildMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({ :title => WatchUi.loadResource(Rez.Strings.view_sessions) });
        var sessions = loadSessions();

        if (sessions.size() == 0) {
            menu.addItem(new WatchUi.MenuItem(
                WatchUi.loadResource(Rez.Strings.no_sessions), null, null, null));
            return menu;
        }

        // Newest first; the item id carries the index into the stored array.
        for (var i = sessions.size() - 1; i >= 0; i -= 1) {
            var rec = sessions[i];
            menu.addItem(new WatchUi.MenuItem(
                dateLabel(rec["date"]),
                setsLabel(rec["sets"]),
                i,
                null));
        }
        return menu;
    }

    function dateLabel(epoch as Number) as String {
        var info = Gregorian.info(new Time.Moment(epoch), Time.FORMAT_SHORT);
        return Lang.format("$1$-$2$-$3$ $4$:$5$", [
            info.year,
            info.month.format("%02d"),
            info.day.format("%02d"),
            info.hour.format("%02d"),
            info.min.format("%02d")
        ]);
    }

    function setsLabel(sets as Array) as String {
        var str = "";
        for (var i = 0; i < sets.size(); i += 1) {
            if (i > 0) { str += "  "; }
            str += Lang.format("$1$-$2$", [sets[i][0], sets[i][1]]);
        }
        return str;
    }
}

// Opens the chosen saved session in a read-only summary.
class SessionsListDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var rawId = item.getId();
        if (!(rawId instanceof Lang.Number)) {
            return;
        }
        var id = rawId as Number;
        var sessions = SessionsList.loadSessions();
        if (id >= 0 && id < sessions.size()) {
            WatchUi.pushView(new SummaryView(sessions[id]), new SummaryDelegate(), WatchUi.SLIDE_LEFT);
        }
    }
}
