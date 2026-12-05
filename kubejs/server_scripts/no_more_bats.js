// priority: 0

EntityEvents.spawned(event => {
  if (event.level.clientSide) return

  // Check if the spawning entity is a bat
  if (event.entity.type === 'minecraft:bat') {
      event.cancel()
  }
})
