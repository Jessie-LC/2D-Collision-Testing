var __defProp = Object.defineProperty;
var __defNormalProp = (obj, key, value) => key in obj ? __defProp(obj, key, { enumerable: true, configurable: true, writable: true, value }) : obj[key] = value;
var __publicField = (obj, key, value) => __defNormalProp(obj, typeof key !== "symbol" ? key + "" : key, value);

// typescript/stream-buffer-builder.ts
var StreamBufferBuilder = class {
  constructor(buffer) {
    __publicField(this, "buffer");
    __publicField(this, "offset", 0);
    this.buffer = buffer;
  }
  appendInt(value) {
    this.buffer.setInt(this.offset, value);
    this.offset += 4;
    return this;
  }
  appendFloat(value) {
    this.buffer.setFloat(this.offset, value);
    this.offset += 4;
    return this;
  }
  appendBool(value) {
    this.buffer.setBool(this.offset, value);
    this.offset += 4;
    return this;
  }
};

// pack.ts
function configureRenderer(renderer) {
  renderer.sunPathRotation = 0;
  renderer.ambientOcclusionLevel = 0;
  renderer.mergedHandDepth = false;
  renderer.disableShade = false;
  renderer.render.sun = false;
  renderer.render.horizon = false;
  renderer.render.clouds = false;
  renderer.render.moon = false;
  renderer.render.vignette = false;
  renderer.render.waterOverlay = false;
  renderer.render.entityShadow = false;
  renderer.render.stars = false;
}
var inputBufferSize = 4 * 4;
var InputBuffer;
var numCellsX = 16;
var numCellsY = 16;
var cellCount = numCellsX * numCellsY;
var particleGroupSize = 1;
var particleGroupCount = 4;
var particleCount = particleGroupSize * particleGroupCount;
var particleBufferSize = 84 * particleCount;
var renderBufferWidth = 512;
var renderBufferHeight = 512;
var renderBufferSize = 8 * renderBufferWidth * renderBufferHeight;
function configurePipeline(pipeline) {
  const mainTexture = pipeline.createTexture("mainTexture").format(Format.RGBA16F).width(renderBufferWidth).height(renderBufferHeight).mipmap(false).build();
  const globalDefines = pipeline.createExportList().addInt("PARTICLE_COUNT", particleCount).addInt("PARTICLE_GROUP_SIZE", particleGroupSize).addInt("RENDER_WIDTH", renderBufferWidth).addInt("RENDER_HEIGHT", renderBufferHeight).build();
  pipeline.setGlobalExport(globalDefines);
  InputBuffer = pipeline.createStreamingBuffer("input", 16);
  pipeline.createBuffer("objects", particleBufferSize, false);
  pipeline.createBuffer("pixelbuffer", renderBufferSize, true);
  const preRenderStage = pipeline.forStage(Stage.SCREEN_SETUP);
  preRenderStage.createCompute("initialize-particles").location("programs/initialize.slang", "InitializeParticles").workGroups(particleGroupCount, 1, 1).compile();
  preRenderStage.end();
  const simulationStage = pipeline.forStage(Stage.PRE_RENDER);
  simulationStage.createCompute("calculate-acceleration-1").location("programs/simulation/acceleration.slang", "CalculateAcceleration").workGroups(particleGroupCount, 1, 1).compile();
  simulationStage.createCompute("calculate-velocity-1").location("programs/simulation/integrate-velocity.slang", "IntegrateVelocity").workGroups(particleGroupCount, 1, 1).compile();
  simulationStage.createCompute("calculate-position").location("programs/simulation/integrate-position.slang", "IntegratePosition").workGroups(particleGroupCount, 1, 1).compile();
  simulationStage.createCompute("calculate-acceleration-2").location("programs/simulation/acceleration.slang", "CalculateAcceleration").workGroups(particleGroupCount, 1, 1).compile();
  simulationStage.createCompute("calculate-velocity-2").location("programs/simulation/integrate-velocity.slang", "IntegrateVelocity").workGroups(particleGroupCount, 1, 1).compile();
  simulationStage.end();
  const renderStage = pipeline.forStage(Stage.POST_RENDER);
  renderStage.createCompute("draw-particles").location("programs/rendering/draw-particles.slang", "DrawParticles").workGroups(particleGroupCount, 1, 1).compile();
  renderStage.createComposite("copy-pixelbuffer").location("programs/rendering/copy.slang", "CopyPixelbuffer").target(0, mainTexture).compile();
  renderStage.end();
  pipeline.createCombinationPass("programs/post/combination.slang").compile();
}
function beginFrame(state) {
  let moveLeft = isKeyDown(Keys.A);
  let moveRight = isKeyDown(Keys.D);
  let moveUp = isKeyDown(Keys.W);
  let moveDown = isKeyDown(Keys.S);
  new StreamBufferBuilder(InputBuffer).appendBool(moveLeft).appendBool(moveRight).appendBool(moveUp).appendBool(moveDown);
  InputBuffer.uploadData();
}
export {
  beginFrame,
  configurePipeline,
  configureRenderer
};
//# sourceMappingURL=pack.js.map
