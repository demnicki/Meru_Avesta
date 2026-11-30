/*

*/
/*

*/
function createUserAccount() {
    apex.message.clearErrors();

    if (!/^\d{4}$/.test(apex.item("P2_PIN_1").getValue()) || apex.item("P2_PIN_1").getValue() !== apex.item("P2_PIN_2").getValue()) {
        apex.message.showErrors([{
            type: "error",
            location: ["page", "inline"],
            pageItem: "P2_PIN_1",
            message: "Kody PIN muszą być identyczne i składać się z 4 cyfr."
        }]);
        return;
    }

    apex.server.process(
        "CREATE_USER_ACCOUNT",
        {
            x01: apex.item("P2_PIN_1").getValue(),
            x02: apex.item("P2_NICK").getValue(),
            x03: apex.item("P2_REGION").getValue(),
            x04: apex.item("P2_CHECK").getValue(),
            x05: apex.item("P2_UNIT").getValue(),
            x06: apex.item("P2_DATE_FROM").getValue(),
            x07: apex.item("P2_DATE_TO").getValue(),
            x08: apex.item("P2_DESC").getValue()
        },
        {
            success: function (pData) {
                if (pData.success) {
                    console.log("Utworzono użytkownika ID:", pData.user_id, "Klucz:", pData.user_key);
                    // apex.navigation.redirect(...);
                } else {
                    apex.message.showErrors([{
                        type: "error",
                        location: "page",
                        message: "Tutaj błąd."
                    }]);
                }
            }
        }
    );
}
