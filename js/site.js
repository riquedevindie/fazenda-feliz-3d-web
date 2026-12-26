(function () {
  var android = document.getElementById("baixar-android");
  if (!android) return;

  var mobile = window.matchMedia("(max-width: 700px)");
  function prioridade() {
    android.setAttribute("aria-label", mobile.matches
      ? "Baixar para Android, opção principal neste aparelho"
      : "Baixar para Android");
  }
  prioridade();
  if (mobile.addEventListener) mobile.addEventListener("change", prioridade);
})();
