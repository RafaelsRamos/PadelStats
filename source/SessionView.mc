import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.Sensor;

// Live match-tracking screen. Custom-drawn so we control the circular
// controls and touch regions; scrolls vertically via drag; runs a 1s
// timer to keep the set clock ticking.
class SessionView extends WatchUi.View {

    var model as SessionModel;

    // Interactive circles, each [centerX, centerY, radius] in CONTENT
    // coordinates (i.e. before the scroll offset is applied).
    private var _bpmCircle as Array;
    private var _winnerCircle as Array;
    private var _errorCircle as Array;
    private var _wonCircle as Array;
    private var _lostCircle as Array;

    // Y positions (content coords) of the non-interactive text lines.
    private var _timeY as Number;
    private var _closedY as Number;

    // Vertical scroll state.
    private var _scrollY as Number;
    private var _maxScroll as Number;
    private var _dragStartY as Number;
    private var _dragStartScroll as Number;

    private var _refresh as Timer.Timer?;

    // Latest heart rate from the optical sensor (null until first reading).
    private var _hr as Number?;

    function initialize(sessionModel as SessionModel) {
        View.initialize();
        model = sessionModel;

        var s = System.getDeviceSettings();
        var w = s.screenWidth;
        var h = s.screenHeight;

        var cxLeft = (w * 0.28).toNumber();
        var cxRight = (w * 0.72).toNumber();
        var rBpm = (w * 0.13).toNumber();
        var rBtn = (w * 0.18).toNumber();
        var pad = (h * 0.06).toNumber();

        _timeY = (h * 0.06).toNumber();
        _closedY = (h * 0.13).toNumber();

        var bpmCy = _closedY + (h * 0.08).toNumber() + rBpm;
        var statCy = bpmCy + rBpm + pad + rBtn;
        var gameCy = statCy + rBtn + pad + rBtn;

        _bpmCircle = [w / 2, bpmCy, rBpm];
        _winnerCircle = [cxLeft, statCy, rBtn];
        _errorCircle = [cxRight, statCy, rBtn];
        _wonCircle = [cxLeft, gameCy, rBtn];
        _lostCircle = [cxRight, gameCy, rBtn];

        var contentHeight = gameCy + rBtn + (h * 0.06).toNumber();
        _maxScroll = contentHeight > h ? contentHeight - h : 0;

        _scrollY = 0;
        _dragStartY = 0;
        _dragStartScroll = 0;
        _hr = null;
    }

    function onShow() as Void {
        _refresh = new Timer.Timer();
        _refresh.start(method(:onTick), 1000, true);

        Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE]);
        Sensor.enableSensorEvents(method(:onSensor));
    }

    function onHide() as Void {
        if (_refresh != null) {
            _refresh.stop();
            _refresh = null;
        }
        Sensor.enableSensorEvents(null);
        Sensor.setEnabledSensors([]);
    }

    function onSensor(info as Sensor.Info) as Void {
        _hr = info.heartRate;
    }

    function onTick() as Void {
        WatchUi.requestUpdate();
    }

    // --- Scrolling, driven by the delegate's drag events ---------------

    function beginDrag(y as Number) as Void {
        _dragStartY = y;
        _dragStartScroll = _scrollY;
    }

    function dragTo(y as Number) as Void {
        var ns = _dragStartScroll + (_dragStartY - y);
        if (ns < 0) { ns = 0; }
        if (ns > _maxScroll) { ns = _maxScroll; }
        _scrollY = ns;
        WatchUi.requestUpdate();
    }

    // -------------------------------------------------------------------

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        // Set timer (m:ss).
        var secs = model.elapsedSetSeconds();
        var timeStr = Lang.format("$1$:$2$", [secs / 60, (secs % 60).format("%02d")]);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, _timeY - _scrollY, Graphics.FONT_TINY, timeStr,
            Graphics.TEXT_JUSTIFY_CENTER);

        // Closed-set scores line.
        if (model.closedSets.size() > 0) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, _closedY - _scrollY, Graphics.FONT_XTINY,
                setsToString(model.closedSets), Graphics.TEXT_JUSTIFY_CENTER);
        }

        drawBpmCircle(dc, _bpmCircle);
        drawCircleButton(dc, _winnerCircle, Graphics.COLOR_BLUE, "W", model.setWinners);
        drawCircleButton(dc, _errorCircle, Graphics.COLOR_ORANGE, "U", model.setErrors);
        drawCircleButton(dc, _wonCircle, Graphics.COLOR_GREEN, "W", model.usGames);
        drawCircleButton(dc, _lostCircle, Graphics.COLOR_RED, "L", model.themGames);

        drawScrollbar(dc, w, h);
    }

    private function setsToString(sets as Array) as String {
        var str = "";
        for (var i = 0; i < sets.size(); i += 1) {
            if (i > 0) { str += "  "; }
            str += Lang.format("$1$-$2$", [sets[i][0], sets[i][1]]);
        }
        return str;
    }

    // Transparent-fill circle with a colored border, a letter on top and a
    // counter below the center.
    private function drawCircleButton(dc as Dc, c as Array, borderColor as Number,
            letter as String, count as Number) as Void {
        var cx = c[0];
        var cy = c[1] - _scrollY;
        var r = c[2];

        dc.setColor(borderColor, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        dc.drawCircle(cx, cy, r);
        dc.setPenWidth(1);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - (r * 0.40).toNumber(), Graphics.FONT_TINY, letter,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(cx, cy + (r * 0.18).toNumber(), Graphics.FONT_NUMBER_MILD,
            count.toString(), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // BPM circle: red border, HR number with a small heart below it.
    private function drawBpmCircle(dc as Dc, c as Array) as Void {
        var cx = c[0];
        var cy = c[1] - _scrollY;
        var r = c[2];

        dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        dc.drawCircle(cx, cy, r);
        dc.setPenWidth(1);

        var hrStr = (_hr == null) ? "--" : _hr.toString();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - (r * 0.22).toNumber(), Graphics.FONT_NUMBER_MILD, hrStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        drawHeart(dc, cx, cy + (r * 0.42).toNumber(), (r * 0.42).toNumber(), Graphics.COLOR_RED);
    }

    // A simple heart: two top lobes + a downward triangle. `size` is the
    // total width; `cy` is the vertical center of the lobes.
    private function drawHeart(dc as Dc, cx as Number, cy as Number, size as Number,
            color as Number) as Void {
        var r = size / 4;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - r, cy, r);
        dc.fillCircle(cx + r, cy, r);
        dc.fillPolygon([[cx - 2 * r, cy], [cx + 2 * r, cy], [cx, cy + 2 * r]]);
    }

    private function drawScrollbar(dc as Dc, w as Number, h as Number) as Void {
        if (_maxScroll <= 0) {
            return;
        }
        var contentH = h + _maxScroll;
        var thumbH = (h * h / contentH).toNumber();
        var thumbY = (_scrollY * (h - thumbH) / _maxScroll).toNumber();
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(w - 5, thumbY, 3, thumbH);
    }

    // Returns the action symbol for a tap (screen coords), or null.
    function hitTest(x as Number, y as Number) as Symbol? {
        var cy = y + _scrollY; // map screen -> content
        if (inCircle(x, cy, _winnerCircle)) { return :winner; }
        if (inCircle(x, cy, _errorCircle)) { return :error; }
        if (inCircle(x, cy, _wonCircle)) { return :won; }
        if (inCircle(x, cy, _lostCircle)) { return :lost; }
        return null;
    }

    private function inCircle(x as Number, y as Number, c as Array) as Boolean {
        var dx = x - c[0];
        var dy = y - c[1];
        return dx * dx + dy * dy <= c[2] * c[2];
    }
}
