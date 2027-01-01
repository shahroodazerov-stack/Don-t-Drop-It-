// Streams index.pck in small parts, so a visitor downloads the models they
// meet instead of the whole library. Godot reads the pack through an ordinary
// file. A part that is not here yet is fetched on the spot.
const Pack = {
	parts: new Map(), // part number -> Uint8Array, oldest first
	// Parts held in memory: 96 MB on a phone, 384 MB on a computer.
	keep: matchMedia('(pointer: coarse)').matches ? 192 : 768,
	// Leave room for active scenes. On a phone, never pull another 64 MiB
	// while the player is still reading the title.
	ahead: navigator.connection?.saveData ? 8 : matchMedia('(pointer: coarse)').matches ? 48 : 96,
	active: 0,
	reached: 0,
	asked: 0,
	routeEnd: 0,
	watching: false,
	idle: 0,
	pending: new Set(),

	url: (i) => `pack/${Pack.index.parts[i]}.bin`,

	expected(i) {
		const { bytes, size } = Pack.index;
		return Math.max(0, Math.min(bytes, size - i * bytes));
	},

	async open(preloader) {
		// Compilation is an optimisation. Never make startup depend on a
		// driver or a proxy finishing the optional list of graphics programs.
		const shaders = new Promise((resolve) => {
			const timeout = setTimeout(resolve, 4000);
			Shaders.open(() => { clearTimeout(timeout); resolve(); });
		});
		const manifest = await fetch('pack.json', { cache: 'no-cache' });
		if (!manifest.ok) throw new Error('Could not load the delivery routes.');
		Pack.index = await manifest.json();
		const { first, bytes, size, career, parts } = Pack.index;
		if (![first, bytes, size, career].every(Number.isSafeInteger) || first <= 0 || bytes <= 0 ||
				!Array.isArray(parts) || parts.length !== Math.ceil(size / bytes) || first > career || career > parts.length) {
			throw new Error('Could not read the delivery routes.');
		}
		await Promise.all(Array.from({ length: first }, async (_, i) => {
			const expected = Pack.expected(i);
			// Let Godot track all the bytes. It retries HTTP errors, but a
			// short 200 response still needs one fresh request.
			for (let attempt = 0; attempt < 2; attempt++) {
				const data = new Uint8Array(await preloader.loadPromise(Pack.url(i), expected));
				if (data.length === expected) {
					Pack.parts.set(i, data);
					return;
				}
			}
			throw new Error('The download stopped early.');
		}));
		await shaders;
	},

	mount(FS, name) {
		FS.writeFile(name, new Uint8Array(0));
		const { node } = FS.lookupPath(name);
		node.usedBytes = Pack.index.size;
		Pack.asked = Pack.index.first;
		Shaders.playing = true;
		if (typeof window !== 'undefined') window.DeliveryPack = Pack;
		document.addEventListener('visibilitychange', Pack.follow);
		Pack.follow();
		node.stream_ops = { llseek: node.stream_ops.llseek, read: Pack.read };
	},

	// Start work when play advances or the tab comes back. A menu left in
	// the background needs no timer and starts no new downloads.
	follow() {
		const until = Math.min(Pack.index.career, Math.max(Pack.routeEnd, Math.max(Pack.reached, Pack.index.first) + Pack.ahead));
		while (!document.hidden && Pack.asked < until && Pack.active < 4) {
			const i = Pack.asked++;
			if (Pack.parts.has(i)) continue;
			Pack.pending.add(i);
			Pack.active++;
			Pack.prefetch(i);
		}
	},

	// Called once per packing frame. A later read does not imply that
	// earlier parts have arrived. Leave failed parts to the normal retry
	// path and allow the game to continue if a background request hangs.
	cakeProgress() {
		const { first, cake } = Pack.index;
		if (!Number.isSafeInteger(cake) || cake <= first || cake > Pack.index.career ||
				cake - first > Pack.keep || Pack.asked >= cake + Pack.keep) return 1;
		if (!Pack.routeEnd) {
			Pack.routeEnd = cake;
			Pack.follow();
		}
		let remaining = Math.max(0, cake - Pack.asked);
		for (const i of Pack.pending) if (i < cake) remaining++;
		if (!remaining || Pack.idle >= 120) return 1;
		// WebGL can keep drawing while starving both networking and timer
		// callbacks. Give the browser 120 turns of at least 100 ms each
		// before abandoning the async path. Keep no timer loop on a menu.
		if (!Pack.watching && !document.hidden) {
			Pack.watching = true;
			setTimeout(() => {
				Pack.watching = false;
				if (!document.hidden) Pack.idle++;
			}, 100);
		}
		return 1 - remaining / (cake - first);
	},

	async prefetch(i) {
		try {
			const reply = await fetch(Pack.url(i));
			if (reply.ok) Pack.store(i, new Uint8Array(await reply.arrayBuffer()));
		} catch {
			// A foreground read can try again when the connection recovers.
		} finally {
			if (i < Pack.routeEnd) Pack.idle = 0;
			Pack.pending.delete(i);
			Pack.active--;
			Pack.follow();
		}
	},

	read(stream, buffer, offset, length, position) {
		const { bytes, size } = Pack.index;
		const count = Math.max(0, Math.min(length, size - position));
		for (let done = 0; done < count;) {
			const at = position + done;
			const part = Pack.part(Math.floor(at / bytes));
			const piece = part.subarray(at % bytes, (at % bytes) + count - done);
			if (!piece.length) throw new Error('Incomplete game data.');
			buffer.set(piece, offset + done);
			done += piece.length;
		}
		return count;
	},

	part(i) {
		const data = Pack.parts.get(i) || Pack.fetchNow(i);
		if (i >= Pack.index.first) Pack.store(i, data);
		// Serve the read before starting the next batch. A jump ahead
		// must not enqueue another transfer of this very part.
		// One remote effect or job card is not a request for every file
		// between here and there. Advance only near the current window.
		if (i < Pack.index.career && i > Pack.reached && i <= Pack.asked + 4) {
			Pack.reached = i;
			Pack.follow();
		}
		return data;
	},

	// The part used longest ago makes room. The garage always stays.
	store(i, data) {
		// A partial response is not a usable cache entry. Otherwise a later
		// read past its last byte would keep trying the same offset forever.
		if (!data.length || data.length !== Pack.expected(i)) return;
		Pack.parts.delete(i);
		Pack.parts.set(i, data);
		if (Pack.parts.size <= Pack.index.first + Pack.keep) return;
		for (const old of Pack.parts.keys()) {
			if (old >= Pack.index.first) {
				Pack.parts.delete(old);
				return;
			}
		}
	},

	// Godot reads files synchronously, so this has to as well.
	fetchNow(i) {
		const expected = Pack.expected(i);
		for (let attempt = 0; attempt < 4; attempt++) {
			try {
				const request = new XMLHttpRequest();
				request.open('GET', Pack.url(i), false);
				request.overrideMimeType('text/plain; charset=x-user-defined');
				request.send();
				const text = request.responseText;
				if (request.status === 200 && text.length === expected) {
					const data = new Uint8Array(expected);
					for (let n = 0; n < expected; n++) data[n] = text.charCodeAt(n);
					return data;
				}
			} catch (error) {
				console.warn(error);
			}
		}
		Opening.showError('The connection dropped. Reconnect, then reload the game.');
		throw new Error(`Could not download game part ${i}`);
	},
};
