// priority: 0

// Visit the wiki for more info - https://kubejs.com/

console.info("Hello, World! (Loaded startup scripts)");

StartupEvents.registry("fluid", (event) => {
  // Basic "thin" (looks like water) fluid with cyan tint, has no bucket and is not placeable
  event
    .create("kubejs:sulfuric_acid")
    // .thinTexture(0xFFFF8888)
    .stillTexture("kubejs:block/sulfuric_acid_still")
    .flowingTexture("kubejs:block/sulfuric_acid_flow")
    .tint(0xffff88)
    .displayName("Sulfuric Acid")
    .renderType("translucent");
});
