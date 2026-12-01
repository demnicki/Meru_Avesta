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

async function createUserAccount() {
    apex.message.clearErrors();
    var avatarBase64 = null;
    var avatarInput = document.getElementById('P21_AVATAR').files[0];
    if (avatarInput) {
        avatarBase64 = await new Promise((resolve, reject) => {
            const readerAvatar = new FileReader();
            readerAvatar.onload = () => resolve(readerAvatar.result.split(",")[1]);
            readerAvatar.onerror = (error) => reject(error);
            readerAvatar.readAsDataURL(avatarInput);
        });
    } else {
        // Tutaj kod gdy nie dodano pliku.
    }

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
