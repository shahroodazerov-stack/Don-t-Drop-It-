// Match the in-game opening. The HTTP download covers four fifths of
// the road, then Godot takes over to build the garage and its truck.
const Opening = {
	card: document.getElementById('status'),
	caption: document.getElementById('caption'),
	progress: document.getElementById('progress'),
	portrait: document.querySelector('#turn span'),
	failed: false,

	showError(message) {
		if (Opening.failed) return;
		Opening.failed = true;
		const error = document.getElementById('error');
		error.firstElementChild.textContent = message;
		Opening.card.classList.add('failed');
		Opening.card.hidden = error.hidden = false;
		const retry = error.lastElementChild;
		retry.onclick = () => location.reload();
		retry.focus();
	},

	async start(config, bytes) {
		function fail(reason) {
			console.error(reason);
			Opening.showError('Couldn’t finish loading. Check your connection.');
		}
		// Godot's WebAssembly streaming errors can occur outside startGame.
		const onReject = (event) => fail(event.reason);
		window.addEventListener('unhandledrejection', onReject);
		try {
			if (Engine.getMissingFeatures({ threads: false }).length) {
				Opening.showError('To drive, open this page in a browser with WebGL 2 enabled.');
				return;
			}
			const engine = new Engine(config);
			let best = 0;
			Opening.caption.textContent = 'Loading the valley';
			await engine.startGame({
				onProgress(loaded) {
					// The engine file may start before the route list arrives.
					// Use the known total so the truck never has to reverse.
					best = Math.min(1, Math.max(best, loaded / bytes));
					const percent = Math.floor(100 * best);
					Opening.progress.value = percent;
					Opening.card.style.setProperty('--distance', (80 * best) + '%');
					const note = best < 1 ? 'Loading the valley  ·  ' + percent + '%' : 'Opening the garage';
					Opening.portrait.textContent = Opening.caption.textContent = note;
				},
			});
			Opening.portrait.textContent = '';
			if (!Opening.failed) Opening.card.hidden = true;
		} catch (error) {
			fail(error);
		} finally {
			window.removeEventListener('unhandledrejection', onReject);
		}
	},
};

// Some mobile browsers require a fresh gesture for the clipboard. Offer
// manual selection if the canvas input reached us after that gesture.
window.CourierMail = {
	pending: false,
	copied: false,
	async copy(link) {
		if (this.pending) return;
		this.pending = true;
		this.copied = false;
		try {
			await navigator.clipboard.writeText(link);
			this.copied = true;
		} catch {
			window.prompt('Copy your race link', link);
		} finally {
			this.pending = false;
		}
	},
};
