// LockAuth.qml
// Checks the password with PAM, like the login on a console. One for all
// monitors, so they show the same input.

import QtQuick
import Quickshell
import Quickshell.Services.Pam

Scope {
    id: auth
    signal unlocked()

    property string password: ""
    property string message: ""        // why the last attempt failed
    readonly property bool checking: pam.active

    // ---------- Attempt ----------
    // PAM only starts with a password. An attempt without one would count as
    // failed, and three of those lock the account for a while.
    function submit() {
        if (password === "" || checking)
            return;
        message = "";
        if (!pam.start())
            fail("Cannot check the password");
    }

    function fail(text) {
        password = "";
        message = message || text;
    }

    onPasswordChanged: {
        if (password !== "")
            message = "";
    }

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
            }
        }

        onError: auth.fail("Cannot check the password")
    }
}
