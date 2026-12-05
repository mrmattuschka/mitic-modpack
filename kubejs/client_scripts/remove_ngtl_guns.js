// Visit the wiki for more info - https://kubejs.com/
console.info("Hello, World! (Loaded client example script)");

// RecipeViewerEvents.hideIngredients(event => {
//     // Hides every item and fluid belonging to the "thermal" mod
//     event.hide(/^thermal:.*/)
// })

RecipeViewerEvents.removeEntries("item", (event) => {
  event.remove("/^ntgl:.*/");

  event.remove("/^createdeco:.*_coin/");
  event.remove("/^createdeco:.*_coinstack/");
});
