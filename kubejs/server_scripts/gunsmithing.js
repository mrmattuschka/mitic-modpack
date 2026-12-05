// priority: 0

// Visit the wiki for more info - https://kubejs.com/

console.info("Hello, World! (Loaded server scripts)");

ServerEvents.recipes((event) => {
  // event.recipes.createoreexcavation.vein('{"text": "Raw lead"}', 'cgs:raw_lead')
  //     .placement(512, 128, 65825185)
  //     .id("kubejs:raw_lead_vein")

  // event.recipes.createoreexcavation.drilling('cgs:raw_lead', 'kubejs:raw_lead_vein', 1000)
  // .id("cgs:drilling/lead");

  event.recipes.createoreexcavation
    .vein('{"text": "Sulfur"}', "cgs:sulfur")
    .placement(128, 8, 64457512)
    .biomeWhitelist("minecraft:is_nether")
    .id("kubejs:sulfur_vein");

  event.recipes.createoreexcavation
    .drilling("cgs:sulfur", "kubejs:sulfur_vein", 600)
    .id("cgs:drilling/sulfur");

  event.recipes.createoreexcavation
    .vein('{"text": "Niter"}', "cgs:niter")
    .placement(128, 8, 64497513)
    .biomeWhitelist("minecraft:is_nether")
    .id("kubejs:niter_vein");

  event.recipes.createoreexcavation
    .drilling("cgs:niter", "kubejs:niter_vein", 600)
    .id("cgs:drilling/niter");

  event.recipes.create
    .splashing(CreateItem.of("cgs:sulfur", 0.25), "minecraft:coal")
    .id("kubejs:splashing/coal");

  // event.recipes.create.mixing(
  //     Item.of('cgs:sulfur').withChance(0.25),
  //     [Fluid.of('create_things_and_misc:diluted_bonemeal', 100), 'minecraft:coal']
  // ).id("kubejs:mixing/sulfur_extraction")

  event.recipes.create
    .mixing(Fluid.of("kubejs:sulfuric_acid"), [
      Fluid.of("minecraft:water"),
      "cgs:sulfur",
    ])
    .heated()
    .id("kubejs:mixing/sulfuric_acid");

  // Lead extraction requires sulfuric acid
  event.recipes.createoreexcavation
    .vein('{"text": "Raw Lead"}', "cgs:raw_lead")
    .placement(128, 8, 65828185)
    .id("createoreexcavation:ore_vein_type/water")
    .biomeWhitelist("minecraft:is_overworld");

  event.recipes.createoreexcavation
    .drilling("cgs:raw_lead", "createoreexcavation:ore_vein_type/water", 1000)
    .fluid(Fluid.of("kubejs:sulfuric_acid", 100))
    .id("createoreexcavation:extractor/water");

  // stuff and additions crap
  event.remove({
    id: "create_sa:vault_component_recipe",
  });
  event.shapeless(
    "create_sa:vault_component", // arg 1: output
    ["create:item_vault", "create:item_vault"],
  );

  // Remove create Deco's coins
  event.remove({ output: "/^createdeco:.*_coin/" });
});

// PlayerEvents.tick((event) => {
//   const player = event.player;

//   // Optimisation: Only run the logic once every half-second (10 ticks)
//   if (player.age % 10 !== 0) return;

//   // Check if the block inside the player's legs/body is your fluid
//   const fluidBlock = player.block; // Returns the block at the player's feet

//   if (fluidBlock.id === "kubejs:sulfuric_acid") {
//     // Damage the player (Target, Damage Amount)
//     player.damage("magic", 2.0);
//   }
// });

// ServerEvents.tags('fluid', event => {
//   // Make sulfuric acid burn items like lava
//   event.add('lava', 'kubejs:sulfuric_acid')
// })
