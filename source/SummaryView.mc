import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Read-only end-of-session / saved-session summary.
class SummaryView extends WatchUi.View {

    private var _record as Dictionary;

    function initialize(record as Dictionary) {
        View.initialize();
        _record = record;
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        // Date heading.
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 0.10).toNumber(), Graphics.FONT_XTINY,
            dateString(_record["date"]), Graphics.TEXT_JUSTIFY_CENTER);

        // Winners / unforced errors.
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 0.24).toNumber(), Graphics.FONT_SMALL,
            Lang.format("$1$: $2$", [WatchUi.loadResource(Rez.Strings.winners_total),
                _record["winners"]]), Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 0.36).toNumber(), Graphics.FONT_SMALL,
            Lang.format("$1$: $2$", [WatchUi.loadResource(Rez.Strings.errors_total),
                _record["errors"]]), Graphics.TEXT_JUSTIFY_CENTER);

        // Set scores.
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 0.50).toNumber(), Graphics.FONT_XTINY,
            WatchUi.loadResource(Rez.Strings.sets_label), Graphics.TEXT_JUSTIFY_CENTER);

        var sets = _record["sets"] as Array;
        var y = (h * 0.58).toNumber();
        for (var i = 0; i < sets.size(); i += 1) {
            dc.drawText(w / 2, y, Graphics.FONT_TINY,
                Lang.format("$1$ - $2$", [sets[i][0], sets[i][1]]),
                Graphics.TEXT_JUSTIFY_CENTER);
            y += (h * 0.09).toNumber();
        }
    }

    private function dateString(epoch as Number) as String {
        var info = Gregorian.info(new Time.Moment(epoch), Time.FORMAT_SHORT);
        return Lang.format("$1$-$2$-$3$ $4$:$5$", [
            info.year,
            info.month.format("%02d"),
            info.day.format("%02d"),
            info.hour.format("%02d"),
            info.min.format("%02d")
        ]);
    }
}

// Back returns to whatever pushed the summary (main menu or sessions list).
class SummaryDelegate extends WatchUi.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }
}
