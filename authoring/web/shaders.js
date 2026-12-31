// Prepares the graphics programs while the pack downloads. Godot compiles a
// program the first time it draws with it and waits, which freezes the picture.
// shaders.json lists the programs the game asked for on a tour, see shaders.py.
// The browser compiles them side by side in the background, and Godot is handed
// the finished one. A program that is not listed compiles the usual way.
const Shaders = {
	ready: new Map(), // vertex source -> Map(fragment source -> program)
	known: new Set(),
	playing: false, // pack.js sets this when the game starts
	used: 0,
	missed: 0,

	// Only the shaders visible at the title get to hold up the download.
	// Build the rest a program at a time as the player gets going.
	async open(started) {
		let gl, timer, released = false;
		const made = new Map();
		const release = () => {
			if (released) return;
			released = true;
			clearTimeout(timer);
			started();
		};
		const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
		const next = async () => {
			while (document.hidden) await new Promise((resolve) =>
				document.addEventListener('visibilitychange', resolve, { once: true }));
			await wait(Shaders.playing ? 90 : 12);
			if (Shaders.playing && window.requestIdleCallback) await new Promise((resolve) =>
				window.requestIdleCallback(resolve, { timeout: 160 }));
		};
		try {
			const response = await fetch('shaders.json', { cache: 'no-cache' });
			if (!response.ok) return release();
			const { attributes, first, title = Math.min(first, 48), parts, sources, programs } = await response.json();
			if (!Array.isArray(programs) || !Number.isInteger(first) || !Number.isInteger(title) ||
					title < 1 || title > first || first > programs.length) return release();
			const text = sources.map((runs) => runs.map(([from, count]) => parts.slice(from, from + count).join('\n\n')).join('\n\n'));
			// On touch devices, keep the less common quality settings on demand.
			const count = matchMedia('(pointer: coarse)').matches ? first : programs.length;
			for (const [v, f] of programs.slice(0, count)) {
				if (!text[v] || !text[f]) return release();
				if (!Shaders.ready.has(text[v])) Shaders.ready.set(text[v], new Map());
				Shaders.ready.get(text[v]).set(text[f], null);
			}
			// Godot later asks the same canvas and receives this very context.
			gl = document.getElementById('canvas').getContext('webgl2', attributes);
			if (!gl) return release();
			const parallel = gl.getExtension('KHR_parallel_shader_compile');
			const raw = {};
			for (const name of ['createShader', 'shaderSource', 'compileShader', 'createProgram', 'attachShader', 'linkProgram', 'getProgramParameter']) raw[name] = gl[name].bind(gl);
			const compile = (i, type) => {
				if (!made.has(i)) {
					const shader = raw.createShader(type);
					raw.shaderSource(shader, text[i]);
					raw.compileShader(shader);
					made.set(i, shader);
				}
				return made.get(i);
			};
			Shaders.lend(gl);
			timer = setTimeout(release, 3000);
			const making = [];
			for (let n = 0; n < count; n++) {
				if (n === title) {
					// Never make a blocking query on a driver without the extension.
					while (parallel && !released && !Shaders.playing && !gl.isContextLost() &&
							making.some((p) => !raw.getProgramParameter(p, parallel.COMPLETION_STATUS_KHR))) await wait(40);
					release();
				}
				if (released || Shaders.playing) await next();
				else if (n % 6 === 5) await wait(0);
				if (gl.isContextLost()) return release();
				const [v, f] = programs[n];
				const row = Shaders.ready.get(text[v]);
				// Godot may already have compiled it while we were yielding.
				if (!row.has(text[f])) continue;
				const program = raw.createProgram();
				raw.attachShader(program, compile(v, gl.VERTEX_SHADER));
				raw.attachShader(program, compile(f, gl.FRAGMENT_SHADER));
				raw.linkProgram(program);
				row.set(text[f], program);
				Shaders.known.add(text[v]).add(text[f]);
				if (n < title) making.push(program);
			}
		} catch (error) {
			console.warn(error); // Unknown programs still compile normally.
		} finally {
			release();
			// Attached shaders live until the last borrowing program is gone.
			for (const shader of made.values()) gl.deleteShader(shader);
		}
	},

	// Godot keeps its own handles. Each stands for a finished program or for itself.
	lend(gl) {
		const native = (name) => WebGL2RenderingContext.prototype[name].bind(gl);
		const real = (program) => (program && program.lent) || program;
		for (const name of ['useProgram', 'getUniformLocation', 'getUniformBlockIndex', 'uniformBlockBinding', 'getActiveUniform',
			'getActiveUniforms', 'getActiveUniformBlockParameter', 'getActiveUniformBlockName', 'getAttribLocation', 'getActiveAttrib',
			'getProgramParameter', 'getProgramInfoLog', 'getUniformIndices', 'getUniform', 'validateProgram']) {
			const call = native(name);
			gl[name] = (program, ...rest) => call(real(program), ...rest);
		}
		const create = native('createShader');
		const source = native('shaderSource');
		const compile = native('compileShader');
		const status = native('getShaderParameter');
		const attach = native('attachShader');
		const varyings = native('transformFeedbackVaryings');
		const link = native('linkProgram');
		const ask = native('getProgramParameter');
		const remove = native('deleteProgram');
		const build = (shader) => {
			if (!shader.waits) return;
			shader.waits = false;
			source(shader, shader.text);
			compile(shader);
		};
		gl.createShader = (type) => {
			const shader = create(type);
			shader.place = type === gl.VERTEX_SHADER ? 0 : 1;
			return shader;
		};
		gl.shaderSource = (shader, text) => {
			shader.text = text;
			shader.waits = Shaders.known.has(text);
			if (!shader.waits) source(shader, text);
		};
		gl.compileShader = (shader) => shader.waits || compile(shader);
		gl.getShaderParameter = (shader, name) => (shader.waits && name === gl.COMPILE_STATUS) || status(shader, name);
		gl.attachShader = (program, shader) => {
			(program.parts ??= [])[shader.place] = shader;
			attach(program, shader);
		};
		gl.transformFeedbackVaryings = (program, ...rest) => {
			program.streams = true;
			varyings(program, ...rest);
		};
		gl.linkProgram = (program) => {
			const [vertex, fragment] = program.parts;
			const row = program.streams ? undefined : Shaders.ready.get(vertex.text);
			const done = row && row.get(fragment.text);
			if (row) row.delete(fragment.text); // It carries state, so it is lent once.
			if (done && ask(done, gl.LINK_STATUS)) {
				program.lent = done;
				Shaders.used++;
				return;
			}
			if (done) remove(done);
			Shaders.missed++;
			program.parts.forEach(build);
			link(program);
		};
		gl.deleteProgram = (program) => {
			if (program && program.lent) remove(program.lent);
			remove(program);
		};
	},
};
