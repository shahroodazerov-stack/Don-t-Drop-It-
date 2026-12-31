// Streams index.pck in small parts, so a visitor downloads the models they
// meet instead of the whole library. Godot reads the pack through an ordinary
// file. A part that is not here yet is fetched on the spot.
const Pack = {
	parts: new Map(), // part number -> Uint8Array, oldest first
	// Parts held in memory: 96 MB on a phone, 384 MB on a computer.
	keep: matchMedia('(pointer: coarse)').matches ? 192 : 768,
	ahead: 128, // parts to download before the player gets to them
	reached: 0,
	asked: 0,

	url: (i) => `pack/${Pack.index.parts[i]}.bin`,

	async open(preloader) {
		const shaders = new Promise((started) => Shaders.open(started));
		Pack.index = await (await fetch('pack.json', { cache: 'no-cache' })).json();
		const { first, bytes, size } = Pack.index;
		await Promise.all(Array.from({ length: first }, async (_, i) => {
			const part = await preloader.loadPromise(Pack.url(i), Math.min(bytes, size - i * bytes), true);
			Pack.parts.set(i, new Uint8Array(await part.arrayBuffer()));
		}));
		await shaders;
	},

	mount(FS, name) {
		FS.writeFile(name, new Uint8Array(0));
		const { node } = FS.lookupPath(name);
		node.usedBytes = Pack.index.size;
		Pack.asked = Pack.index.first;
		Shaders.playing = true;
		for (let lane = 0; lane < 4; lane++) Pack.follow();
		node.stream_ops = { llseek: node.stream_ops.llseek, read: Pack.read };
	},

	// Keep downloading the career a little ahead of the furthest part read so far.
	async follow() {
		for (;;) {
			const i = Pack.asked;
			if (i >= Pack.index.career) return;
			if (i > Math.max(Pack.reached, Pack.index.first) + Pack.ahead) {
				await new Promise((done) => setTimeout(done, 500));
				continue;
			}
			Pack.asked++;
			if (Pack.parts.has(i)) continue;
			try {
				const reply = await fetch(Pack.url(i));
				if (reply.ok) Pack.store(i, new Uint8Array(await reply.arrayBuffer()));
			} catch (error) {
				// The game asks again when it needs this part.
				await new Promise((done) => setTimeout(done, 2000));
			}
		}
	},

	read(stream, buffer, offset, length, position) {
		const { bytes, size } = Pack.index;
		const count = Math.max(0, Math.min(length, size - position));
		for (let done = 0; done < count;) {
			const at = position + done;
			const part = Pack.part(Math.floor(at / bytes));
			const piece = part.subarray(at % bytes, (at % bytes) + count - done);
			buffer.set(piece, offset + done);
			done += piece.length;
		}
		return count;
	},

	part(i) {
		if (i < Pack.index.career) Pack.reached = Math.max(Pack.reached, i);
		const data = Pack.parts.get(i) || Pack.fetchNow(i);
		if (i >= Pack.index.first) Pack.store(i, data);
		return data;
	},

	// The part used longest ago makes room. The garage always stays.
	store(i, data) {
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
		const expected = Math.min(Pack.index.bytes, Pack.index.size - i * Pack.index.bytes);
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
		const note = document.createElement('div');
		note.setAttribute('role', 'alert');
		note.style.cssText = 'position:fixed;inset:0;z-index:9;display:grid;place-items:center;background:#23585c;color:#fff;font:20px sans-serif;text-align:center';
		note.textContent = 'The connection dropped. Reload the page to carry on. Your progress is saved.';
		document.body.append(note);
		throw new Error(`Could not download game part ${i}`);
	},
};
