// Prepares the graphics programs while the pack downloads. Godot compiles a
// program the first time it draws with it and waits, which freezes the picture.
// shaders.json lists the programs the game asked for on a tour, see shaders.py.
// The browser compiles them side by side in the background, and Godot is handed
// the finished one. A program that is not listed compiles the usual way.
const Shaders = {
	ready: new Map(), // vertex source -> Map(fragment source -> program)
	known: new Set(),
	used: 0,
	missed: 0,

	async open() {
		try {
			const { attributes, lines, sources, programs } = await (await fetch('shaders.json', { cache: 'no-cache' })).json();
			// Godot later asks the same canvas and receives this very context.
			const gl = document.getElementById('canvas').getContext('webgl2', attributes);
			if (!gl) return;
			gl.getExtension('KHR_parallel_shader_compile');
			const text = sources.map((runs) => runs.map(([from, count]) => lines.slice(from, from + count).join('\n')).join('\n'));
			const made = new Map();
			const compile = (i, type) => {
				if (!made.has(i)) {
					const shader = gl.createShader(type);
					gl.shaderSource(shader, text[i]);
					gl.compileShader(shader);
					made.set(i, shader);
				}
				return made.get(i);
			};
			for (const [vertex, fragment] of programs) {
				const program = gl.createProgram();
				gl.attachShader(program, compile(vertex, gl.VERTEX_SHADER));
				gl.attachShader(program, compile(fragment, gl.FRAGMENT_SHADER));
				gl.linkProgram(program);
				if (!Shaders.ready.has(text[vertex])) Shaders.ready.set(text[vertex], new Map());
				Shaders.ready.get(text[vertex]).set(text[fragment], program);
				Shaders.known.add(text[vertex]).add(text[fragment]);
			}
			Shaders.lend(gl);
		} catch (error) {
			console.warn(error); // Only slower.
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
		gl.shaderSource = (shader, text) => {
			shader.text = text;
			shader.waits = Shaders.known.has(text);
			if (!shader.waits) source(shader, text);
		};
		gl.compileShader = (shader) => shader.waits || compile(shader);
		gl.getShaderParameter = (shader, name) => (shader.waits && name === gl.COMPILE_STATUS) || status(shader, name);
		gl.attachShader = (program, shader) => {
			(program.parts ??= []).push(shader);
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
