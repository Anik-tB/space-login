/** Sends a form in the background and shows the server's answer. */
function postForm(form, output, onSuccess) {
  form.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = form.querySelector('[type=submit]');
    button.disabled = true;
    try {
      const response = await fetch(form.action, { method: 'POST', body: new FormData(form) });
      const data = await response.json();
      output.style.color = data.success ? '#22c55e' : '#f87171';
      output.textContent = data.message;
      if (data.success && onSuccess) onSuccess();
    } catch (e) {
      output.style.color = '#f87171';
      output.textContent = 'Something went wrong. Please try again.';
    }
    button.disabled = false;
  });
}
