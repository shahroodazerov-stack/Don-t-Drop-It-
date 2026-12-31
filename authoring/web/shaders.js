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

	// Calls started once the programs for the usual detail setting are ready, or
	// have had three seconds.
	async open(started) {
		try {
			const { attributes, first, parts, sources, programs } = await (await fetch('shaders.json', { cache: 'no-cache' })).json();
			// Godot later asks the same canvas and receives this very context.
			const gl = document.getElementById('canvas').getContext('webgl2', attributes);
			if (!gl) return started();
			const parallel = gl.getExtension('KHR_parallel_shader_compile');
			const text = sources.map((runs) => runs.map(([from, count]) => parts.slice(from, from + count).join('\n\n')).join('\n\n'));
			const raw = {};
			for (const name of ['createShader', 'shaderSource', 'compileShader', 'createProgram', 'attachShader', 'linkProgram']) raw[name] = gl[name].bind(gl);
			const made = new Map();
			const compile = (i, type) => {
				if (!made.has(i)) {
					const shader = raw.createShader(type);
					raw.shaderSource(shader, text[i]);
					raw.compileShader(shader);
					made.set(i, shader);
				}
				return made.get(i);
			};
			// The first question about a program waits for the graphics process, so ask
			// before the game does, about finished ones only.
			const query = gl.getProgramParameter.bind(gl);
			const ask = gl.getUniformBlockIndex.bind(gl);
			const settle = async (making) => {
				while (making.length) {
					const finished = making.filter((program) => !parallel || query(program, parallel.COMPLETION_STATUS_KHR));
					for (const program of finished) {
						if (query(program, gl.LINK_STATUS)) ask(program, '');
						making.splice(making.indexOf(program), 1);
						await new Promise((done) => setTimeout(done, Shaders.playing ? 60 : 0));
					}
					await new Promise((done) => setTimeout(done, 50));
				}
			};
			const making = [];
			Shaders.lend(gl);
			for (const [n, [vertex, fragment]] of programs.entries()) {
				// Handing over a source takes a few milliseconds. Leave room for the
				// progress bar, and later for the game itself.
				if (n === first) {
					settle(making).then(started);
					setTimeout(started, 3000); // Slow graphics drivers finish during the game.
				}
				if (Shaders.playing) await new Promise((done) => setTimeout(done, 250));
				else if (n % 6 === 5) await new Promise((done) => setTimeout(done));
				const program = raw.createProgram();
				raw.attachShader(program, compile(vertex, gl.VERTEX_SHADER));
				raw.attachShader(program, compile(fragment, gl.FRAGMENT_SHADER));
				raw.linkProgram(program);
				if (!Shaders.ready.has(text[vertex])) Shaders.ready.set(text[vertex], new Map());
				Shaders.ready.get(text[vertex]).set(text[fragment], program);
				Shaders.known.add(text[vertex]).add(text[fragment]);
				if (n < first) making.push(program);
			}
		} catch (error) {
			console.warn(error); // Only slower.
			started();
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
			if (done && ask(done, gl.LINK_STATUS)) {
				row.delete(fragment.text); // It carries state, so it is lent once.
				program.lent = done;
				Shaders.used++;
				return;
			}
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
