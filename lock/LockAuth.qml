// LockAuth.qml
// Checks the password with PAM, like the login on a console. One for all
// monitors, so they show the same input.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Services.Pam
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: auth
    signal unlocked()

    property string password: ""
    property string message: ""        // why the last attempt failed
    property string notice: ""         // good news, such as the end of a lockout
    readonly property bool checking: pam.active || lockout.checking
    // ---------- Properties ----------

    // ---------- Lockout ----------
    readonly property alias lockout: lockout
    property bool rootMode: false      // the field takes the root password

    LockOut {
        id: lockout
        onEnded: {
            auth.rootMode = false;
            auth.password = "";
            auth.message = "";
            auth.notice = "Lockout ended, enter your password";
        }
        onRefused: reason => auth.fail(reason)
        onRootAllowedChanged: {
            if (!rootAllowed) {
                auth.rootMode = false;
                auth.password = "";
                auth.message = "";
            }
        }
        onActiveChanged: {
            auth.message = "";
            if (active)
                auth.notice = "";
        }
    }

    function setRootMode(on) {
        password = "";
        message = "";
        rootMode = on && lockout.rootAllowed;
    }
    // ---------- Lockout ----------

    // ---------- Attempt ----------
    // PAM only starts with a password. An attempt without one would count as
    // failed, and three of those lock the account for a while.
    function submit() {
        if (password === "" || checking)
            return;
        message = "";
        if (rootMode) {
            lockout.submitRoot(password);
            return;
        }
        if (lockout.active)
            return;
        if (!pam.start())
            fail("Cannot check the password");
    }

    function fail(text) {
        password = "";
        message = message || text;
    }

    onPasswordChanged: {
        if (password !== "") {
            message = "";
            notice = "";
        }
    }
    // ---------- Attempt ----------

    // ---------- PAM ----------
    PamContext {
        id: pam
        config: "login"

        onPamMessage: {
            if (responseRequired)
                respond(auth.password);
            else if (message !== "")
                auth.message = message.trim();  // such as "The account is locked"
        }

        onCompleted: result => {
            if (result === PamResult.Success) {
                auth.password = "";
                auth.unlocked();
            } else {
                auth.fail("Wrong password");
                lockout.refresh();
            }
        }

        onError: auth.fail("Cannot check the password")
    }
    // ---------- PAM ----------
}
