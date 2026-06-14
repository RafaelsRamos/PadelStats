import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Application;

// Holds the live state of a padel match and the scoring logic, and
// persists finished sessions to Application.Storage.
class SessionModel {

    // Current set, "us" vs "them" game counts.
    var usGames as Number;
    var themGames as Number;

    // Winner / unforced-error counts for the CURRENT set (reset each set).
    var setWinners as Number;
    var setErrors as Number;

    // Running totals across the whole session.
    var sessionWinners as Number;
    var sessionErrors as Number;

    // Closed sets so far, each entry is [usGames, themGames].
    var closedSets as Array;

    // Start of the current set, from System.getTimer() (ms since boot).
    var setStartMs as Number;

    function initialize() {
        usGames = 0;
        themGames = 0;
        setWinners = 0;
        setErrors = 0;
        sessionWinners = 0;
        sessionErrors = 0;
        closedSets = [];
        setStartMs = System.getTimer();
    }

    function addWinner() as Void {
        setWinners += 1;
    }

    function addError() as Void {
        setErrors += 1;
    }

    function wonGame() as Void {
        usGames += 1;
        checkSetClose();
    }

    function lostGame() as Void {
        themGames += 1;
        checkSetClose();
    }

    // Tennis/padel set: a team needs 6 games with a >=2 lead (6-0..6-4),
    // or wins 7-5 / 7-6. 6-5 stays open. Game counts never exceed 7.
    function isSetOver(a as Number, b as Number) as Boolean {
        var hi = a > b ? a : b;
        var lo = a > b ? b : a;
        return hi >= 6 && (hi - lo >= 2 || hi == 7);
    }

    function checkSetClose() as Void {
        if (isSetOver(usGames, themGames)) {
            closeSet();
        }
    }

    // Close the current set as-is (used by automatic close and by the
    // manual "End current set" action) and start a fresh set.
    function closeSet() as Void {
        sessionWinners += setWinners;
        sessionErrors += setErrors;
        closedSets.add([usGames, themGames]);

        usGames = 0;
        themGames = 0;
        setWinners = 0;
        setErrors = 0;
        setStartMs = System.getTimer();
    }

    // Seconds elapsed in the current set.
    function elapsedSetSeconds() as Number {
        return (System.getTimer() - setStartMs) / 1000;
    }

    // Build the record stored/shown in the summary. Includes the
    // in-progress set so totals reflect everything actually played.
    function buildRecord() as Dictionary {
        var sets = [];
        for (var i = 0; i < closedSets.size(); i += 1) {
            sets.add(closedSets[i]);
        }
        sets.add([usGames, themGames]);

        return {
            "date" => Time.now().value(),
            "winners" => sessionWinners + setWinners,
            "errors" => sessionErrors + setErrors,
            "sets" => sets
        };
    }

    // Append the finished session to Storage and return the record.
    function save() as Dictionary {
        var record = buildRecord();
        var sessions = Application.Storage.getValue("sessions");
        if (!(sessions instanceof Array)) {
            sessions = [];
        }
        sessions.add(record);
        Application.Storage.setValue("sessions", sessions);
        return record;
    }
}
