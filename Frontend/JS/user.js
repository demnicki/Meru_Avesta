/*
    Function to select the default avatar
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