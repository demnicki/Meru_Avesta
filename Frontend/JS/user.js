/*

*/
function selectDefAvatar(id) {
    apex.item("P21_ID_DEF_AVATAR").setValue(id);
    const allCard = document.getElementsByClassName("avatar_card");
    for (let i = 0; i < allCard.length; i++) {
        allCard[i].classList.remove("select_avatar");
    }

    var selectCard = document.getElementById("avatar_" + id);
    if (selectCard) {
        selectCard.classList.add("select_avatar");
    }
}

function validNewUserAccount() {
    apex.message.clearErrors();
    if (apex.item("P2_NICK").getValue().trim().length < 3) {
        apex.message.showErrors([{
            type: "error",
            location: ["page", "inline"],
            pageItem: "P2_NICK",
            message: "Twój pseudonim publiczny musi mieć minimum 3 znaki"
        }]);
        return false;
    }
    if (!/^\d{4}$/.test(apex.item("P2_PIN_1").getValue()) || apex.item("P2_PIN_1").getValue() !== apex.item("P2_PIN_2").getValue()) {
        apex.message.showErrors([{
            type: "error",
            location: ["page", "inline"],
            pageItem: "P2_PIN_1",
            message: "Kody PIN muszą być identyczne i składać się z 4 cyfr."
        }]);
        return false;
    }
    if (apex.item("P2_REGION").isEmpty()) {
        apex.message.showErrors([{
            type: "error",
            location: ["page", "inline"],
            pageItem: "P2_REGION",
            message: "Musisz wskazać swoje województwo."
        }]);
        return false;
    }
    if (apex.item("P2_CHECK").getValue() === "Y") {
        apex.item("P2_DATE_FROM").hide();
        apex.item("P2_DATE_TO").hide();
    } else {
        var dateFrom = apex.date.parse(apex.item("P2_DATE_FROM").getValue(), "YYYY-MM-DD");
        var dateTo = apex.date.parse(apex.item("P2_DATE_TO").getValue(), "YYYY-MM-DD");
        if (!dateFrom || !dateTo || dateFrom > dateTo) {
            apex.message.showErrors([{
                type: "error",
                location: ["page", "inline"],
                pageItem: "P2_DATE_FROM",
                message: "Podaj daty od kiedy do kiedy, byłeś osadzony w AŚ/ZK."
            }]);
            return false;
        }
    }
    return true;
}
async function createUserAccount() {
    console.log('Funkcja wystartowała');
    var avatarBase64 = null;
    if (validNewUserAccount()) {
        console.log('Walidacja przeszła.');
        var avatarElem = document.getElementById('P21_AVATAR');

        if (avatarElem && avatarElem.files && avatarElem.files.length > 0) {
            var avatarInput = avatarElem.files[0];

            avatarBase64 = await new Promise(function (resolve, reject) {
                const readerAvatar = new FileReader();
                readerAvatar.onload = function () {
                    resolve(readerAvatar.result.split(",")[1]);
                };
                readerAvatar.onerror = function (error) {
                    reject(error);
                };
                readerAvatar.readAsDataURL(avatarInput);
                console.log('Jest plik');
            });
        } else {
            console.log('Nie ma pliku z awatarem.');
        }
        console.log('Łącznie z CALL AJAX.');
        apex.server.process(
            "CREATE_USER_ACCOUNT",
            {
                x01: apex.item("P2_NICK").getValue(),
                x02: apex.item("P2_PIN_1").getValue(),
                x03: apex.item("P2_REGION").getValue(),
                x04: apex.item("P2_CHECK").getValue(),
                x05: apex.item("P2_UNIT").getValue(),
                x06: apex.item("P2_DATE_FROM").getValue(),
                x07: apex.item("P2_DATE_TO").getValue(),
                x08: apex.item("P2_DESC").getValue(),
                p_clob_01: avatarBase64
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

}
