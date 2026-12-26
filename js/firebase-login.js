/** Signs in with Firebase and hands the signed token to the server, which checks it. */
function firebaseSignIn(provider, showError) {
  return firebase
    .auth()
    .signInWithPopup(provider)
    .then((result) => result.user.getIdToken())
    .then((idToken) =>
      fetch('firebase_login.php', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ idToken }),
      })
    )
    .then((res) => res.json())
    .then((data) => {
      if (!data.success) throw new Error(data.message);
      window.location.href = 'dashboard.php';
    })
    .catch((error) => {
      if (error.code !== 'auth/popup-closed-by-user') showError(error.message);
    });
}
