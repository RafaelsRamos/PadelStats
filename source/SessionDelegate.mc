import Toybox.Lang;
import Toybox.WatchUi;

// Input handling for the live session screen.
class SessionDelegate extends WatchUi.BehaviorDelegate {

    private var _view as SessionView;
    private var _model as SessionModel;

    function initialize(view as SessionView, model as SessionModel) {
        BehaviorDelegate.initialize();
        _view = view;
        _model = model;
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        var coords = evt.getCoordinates();
        var action = _view.hitTest(coords[0], coords[1]);
        if (action == :winner) {
            _model.addWinner();
        } else if (action == :error) {
            _model.addError();
        } else if (action == :won) {
            _model.wonGame();
        } else if (action == :lost) {
            _model.lostGame();
        } else {
            // Tap outside any button: consume it so it can't fall through
            // to the select behavior and open the End menu.
            return true;
        }
        WatchUi.requestUpdate();
        return true;
    }

    // Vertical scrolling: drag updates the view's scroll offset.
    function onDrag(evt as WatchUi.DragEvent) as Boolean {
        var coords = evt.getCoordinates();
        if (evt.getType() == WatchUi.DRAG_TYPE_START) {
            _view.beginDrag(coords[1]);
        } else if (evt.getType() == WatchUi.DRAG_TYPE_CONTINUE) {
            _view.dragTo(coords[1]);
        }
        return true;
    }

    // The End menu is opened only from the physical buttons, never from a
    // screen tap. On touch devices a tap is delivered as the "select"
    // behavior, so we deliberately do NOT override onSelect() here — that
    // would make every tap prompt to finish.
    function onKey(evt as WatchUi.KeyEvent) as Boolean {
        if (evt.getKey() == WatchUi.KEY_ENTER) {
            openEndMenu();
            return true;
        }
        return false;
    }

    // Back (lower button) also opens the End menu so we never silently
    // discard a match.
    function onBack() as Boolean {
        openEndMenu();
        return true;
    }

    private function openEndMenu() as Void {
        var menu = new WatchUi.Menu2({ :title => WatchUi.loadResource(Rez.Strings.end_title) });
        menu.addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.finish_session), null, :finish, null));
        menu.addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.end_set), null, :endset, null));
        menu.addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.delete_session), null, :discard, null));
        WatchUi.pushView(menu, new EndMenuDelegate(_model), WatchUi.SLIDE_UP);
    }
}

// Handles the End-menu choices.
class EndMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _model as SessionModel;

    function initialize(model as SessionModel) {
        Menu2InputDelegate.initialize();
        _model = model;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        if (item.getId() == :finish) {
            var record = _model.save();
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            WatchUi.switchToView(new SummaryView(record), new SummaryDelegate(), WatchUi.SLIDE_LEFT);
        } else if (item.getId() == :endset) {
            _model.closeSet();
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            WatchUi.requestUpdate();
        } else if (item.getId() == :discard) {
            var dialog = new WatchUi.Confirmation(WatchUi.loadResource(Rez.Strings.delete_confirm));
            WatchUi.pushView(dialog, new DiscardConfirmationDelegate(), WatchUi.SLIDE_UP);
        }
    }
}

// Confirms discarding the in-progress match without saving it.
class DiscardConfirmationDelegate extends WatchUi.ConfirmationDelegate {

    function initialize() {
        ConfirmationDelegate.initialize();
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            // The confirmation auto-dismisses itself; we pop the End menu and
            // the session view to return to the main menu. Nothing was saved,
            // so the match is discarded.
            WatchUi.popView(WatchUi.SLIDE_DOWN);  // End menu
            WatchUi.popView(WatchUi.SLIDE_RIGHT); // session view
        }
        return true;
    }
}
